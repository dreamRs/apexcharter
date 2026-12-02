
#' @title Convert a \code{data.frame} to a \code{list}
#'
#' @description Convert data to a format suitable for ApexCharts.js
#'
#' @param data A \code{data.frame} or an object coercible to \code{data.frame}.
#' @param add_names Use names of columns in output. Can be logical to
#'  reuse \code{data} names or a character vector of new names.
#'
#' @return A \code{list} that can be used to specify data in \code{\link{ax_series}} for example.
#'
#' @export
#' @importFrom stats setNames
#'
#' @examples
#'
#' # All iris dataset
#' parse_df(iris)
#'
#' # Keep variables names
#' parse_df(iris[, 1:2], add_names = TRUE)
#'
#' # Use custom names
#'
#' parse_df(iris[, 1:2], add_names = c("x", "y"))
#'
parse_df <- function(data, add_names = FALSE) {
  data <- as.data.frame(data)
  names_ <- names(data)
  l <- lapply(
    X = data[],
    FUN = function(x) {
      if (inherits(x, "Date")) {
        as.numeric(x) * 1000 * 60*60*24
      } else if (inherits(x, "POSIXt")) {
        as.numeric(x) * 1000
      } else if (inherits(x, "factor")) {
        as.character(x)
      } else {
        # if (!identical(add_names, FALSE)) {
        #   formatNoSci(x)
        # } else {
        #   x
        # }
        x
      }
    }
  )
  ll <- lapply(
    X = seq_len(nrow(data)),
    FUN = function(i) {
      res <- lapply(l, `[[`, i)
      if (identical(add_names, FALSE)) {
        res <- unname(res)
      }
      if (is.character(add_names) & length(add_names) == length(names_)) {
        res <- setNames(res, nm = add_names)
      }
      return(res)
    }
  )
  return(ll)
}



parse_timeline_data <- function(.list) {
  if (is.null(.list$group)) {
    lapply(
      X = seq_len(length(.list[[1]])),
      FUN = function(i) {
        val <- lapply(.list, `[[`, i)
        l <- list(
          x = as.character(val$x),
          y = to_js_time(c(val$start, val$end))
        )
        if (!is.null(val$fill)) {
          l$fillColor <- val$fill
        }
        l
      }
    )
  } else {
    grouped <- as.data.frame(.list, stringsAsFactors = FALSE)
    grouped$group <- NULL
    grouped <- split(
      x = grouped,
      f = .list$group
    )
    grouped <- lapply(grouped, as.list)
    lapply(
      X = names(grouped),
      FUN = function(name) {
        list(
          name = name,
          data = parse_timeline_data(grouped[[name]])
        )
      }
    )
  }
}


parse_dumbbell_data <- function(.list) {
  if (is.null(.list$group)) {
    lapply(
      X = seq_len(length(.list[[1]])),
      FUN = function(i) {
        val <- lapply(.list, `[[`, i)
        l <- list(
          x = as.character(val$y),
          y = list(val$x, val$xend)
        )
        if (!is.null(val$fill)) {
          l$fillColor <- val$fill
        }
        l
      }
    )
  } else {
    grouped <- as.data.frame(.list, stringsAsFactors = FALSE)
    grouped$group <- NULL
    grouped <- split(
      x = grouped,
      f = .list$group
    )
    grouped <- lapply(grouped, as.list)
    lapply(
      X = names(grouped),
      FUN = function(name) {
        list(
          name = name,
          data = parse_dumbbell_data(grouped[[name]])
        )
      }
    )
  }
}



parse_candlestick_data <- function(.list) {
  .list$x <- candlestick_x(.list$x)
  list(list(
    type = "candlestick",
    data = lapply(
      X = seq_len(length(.list[[1]])),
      FUN = function(i) {
        val <- lapply(.list, `[[`, i)
        list(
          x = val$x,
          y = c(val$open, val$high, val$low, val$close)
        )
      }
    )
  ))
}

# Convert candlestick x values to JavaScript timestamps (milliseconds)
candlestick_x <- function(x) {
  if (inherits(x, "Date")) {
    as.numeric(x) * 1000 * 60 * 60 * 24
  } else {
    # POSIXt (seconds), or numeric considered as seconds since epoch
    as.numeric(x) * 1000
  }
}


#' @importFrom graphics boxplot
parse_boxplot_data <- function(.list, serie_name = NULL) {
  if (!is.numeric(.list$y) & is.numeric(.list$x)) {
    .list[c("x", "y")] <- .list[c("y", "x")]
  }
  boxed <- boxplot(y ~ x, data = .list, plot = FALSE)
  list(dropNulls(list(
    name = serie_name,
    type = "boxPlot",
    data = lapply(
      X = seq_along(boxed$names),
      FUN = function(i) {
        list(
          x = boxed$names[i],
          y = c(
            boxed$stats[1, i],
            boxed$stats[2, i],
            boxed$stats[3, i],
            boxed$stats[4, i],
            boxed$stats[5, i]
          )
        )
      }
    )
  )))
}

#' @importFrom stats density
parse_violin_data <- function(.list, serie_name = NULL) {
  if (!is.numeric(.list$y) & is.numeric(.list$x)) {
    .list[c("x", "y")] <- .list[c("y", "x")]
  }
  .list_split <- split(.list$y, f = .list$x)
  list(dropNulls(list(
    name = serie_name,
    type = "violin",
    data = lapply(
      X = names(.list_split),
      FUN = function(cat) {
        d <- density(.list_split[[cat]])[c("x", "y")]
        list(
          x = as.character(cat),
          y = list(
            density = jsonlite::toJSON(unname(as.data.frame(d)), dataframe = "rows"),
            points = .list_split[[cat]]
          )
        )
      }
    )
  )))
}



parse_waterfall_data <- function(.list, serie_name = NULL) {
  x <- .list$x
  n <- length(x)
  if (inherits(x, c("Date", "POSIXt"))) {
    x <- format(x)
  } else {
    x <- as.character(x)
  }
  y <- rep_len(.list$y %||% NA_real_, n)
  subtotal <- as_flag(.list$subtotal, n)
  total <- as_flag(.list$total, n)
  make_data <- function(idx) {
    lapply(
      X = idx,
      FUN = function(i) {
        if (total[i]) {
          list(x = x[i], isTotal = TRUE)
        } else if (subtotal[i]) {
          list(x = x[i], isSubtotal = TRUE)
        } else {
          list(x = x[i], y = y[i])
        }
      }
    )
  }
  if (is.null(.list$group)) {
    list(dropNulls(list(
      name = serie_name,
      data = make_data(seq_len(n))
    )))
  } else {
    # groups in order of appearance, steps keep their order in data
    group <- as.character(rep_len(.list$group, n))
    lapply(
      X = unique(group),
      FUN = function(g) {
        list(
          name = g,
          data = make_data(which(group == g))
        )
      }
    )
  }
}

as_flag <- function(x, n) {
  if (is.null(x))
    return(rep(FALSE, n))
  x <- as.logical(x)
  x[is.na(x)] <- FALSE
  rep_len(x, n)
}
