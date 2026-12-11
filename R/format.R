
#' Format numbers (with D3)
#'
#' @param format Format for numbers, currency, percentage, e.g. \code{".0\%"} for rounded percentage.
#'  See online documentation : \url{https://github.com/d3/d3-format}.
#' @param prefix Character string to append before formatted value.
#' @param suffix Character string to append after formatted value.
#' @param locale Localization to use, for example \code{"fr-FR"} for french,
#'  see possible values here: \url{https://github.com/d3/d3-format/tree/master/locale}.
#' @param na_label The label to use when value is `NA`.
#'
#' @return a \code{JS} function
#' @export
#'
#' @importFrom htmlwidgets JS
#'
#' @example examples/format.R
format_num <- function(format,
                       prefix = "",
                       suffix = "",
                       locale = "en-US",
                       na_label = "-") {
  check_locale_d3(locale)
  if (is.null(prefix)) prefix <- ""
  if (is.null(suffix)) suffix <- ""
  path <- system.file(file.path("d3-format-locale", paste0(locale, ".json")), package = "apexcharter")
  # JSON is valid JavaScript: locale definition is used as an object literal
  locale <- paste(readLines(con = path, encoding = "UTF-8", warn = FALSE), collapse = "")
  if (is.character(na_label) && length(na_label) == 1) {
    na_label <- sprintf(
      "if (value === null || typeof value === 'undefined') return %s;",
      js_string(na_label)
    )
  } else {
    na_label <- ""
  }
  JS(sprintf(
    "function(value) {%s var locale = formatLocale(%s); return %s + locale.format(%s)(value) + %s;}",
    na_label, locale, js_string(prefix), js_string(format), js_string(suffix)
  ))
}

# Make a valid (escaped & quoted) JavaScript string literal
js_string <- function(x) {
  x <- as.character(x)
  if (length(x) != 1 || is.na(x))
    stop("Expected a single non-missing character string.", call. = FALSE)
  as.character(jsonlite::toJSON(x, auto_unbox = TRUE))
}


check_locale_d3 <- function(x) {
  json <- list.files(system.file("d3-format-locale", package = "apexcharter"))
  njson <- gsub("\\.json", "", json)
  if (!x %in% njson) {
    stop(paste(
      "Invalid D3 locale, must be one of:",
      paste(njson, collapse = ", ")
    ), call. = FALSE)
  }
}





#' Convert dates to JavaScript timestamps
#'
#' @param x Date(s) to use in JavaScript: a \code{Date}, a \code{POSIXct}
#'  or a \code{character} (e.g. \code{"2020-01-06"} or \code{"2020-01-06 12:00:00"}).
#'  Character strings are interpreted in UTC, which is the time zone used
#'  by default by ApexCharts to display datetime axes.
#'
#' @return A \code{numeric} vector: number of milliseconds since epoch (UTC).
#' @export
#'
#' @examples
#' format_date("2020-01-06")
#' format_date(as.Date("2020-01-06"))
#' format_date(as.POSIXct("2020-01-06 12:00:00", tz = "Europe/Paris"))
format_date <- function(x) {
  to_js_time(x)
}


# Convert dates to milliseconds since epoch (UTC), as expected by ApexCharts.
# Numeric values are considered already converted and returned as is.
to_js_time <- function(x) {
  if (is.null(x))
    return(NULL)
  if (inherits(x, "Date")) {
    return(as.numeric(x) * 1000 * 60 * 60 * 24)
  }
  if (inherits(x, "POSIXt")) {
    return(as.numeric(as.POSIXct(x)) * 1000)
  }
  if (is.numeric(x)) {
    return(as.numeric(x))
  }
  if (is.factor(x))
    x <- as.character(x)
  if (is.character(x)) {
    return(parse_js_time(x))
  }
  stop(
    "Dates must be Date, POSIXct, character or numeric, not ",
    class(x)[1], ".",
    call. = FALSE
  )
}

# Parse character dates in UTC, element-wise so that
# a vector can mix dates and datetimes
parse_js_time <- function(x) {
  formats <- c(
    "%Y-%m-%d %H:%M:%OS", "%Y-%m-%dT%H:%M:%OS",
    "%Y/%m/%d %H:%M:%OS", "%Y-%m-%d %H:%M",
    "%Y-%m-%dT%H:%M", "%Y/%m/%d %H:%M",
    "%Y-%m-%d", "%Y/%m/%d"
  )
  res <- vapply(
    X = x,
    FUN = function(value) {
      if (is.na(value))
        return(NA_real_)
      parsed <- tryCatch(
        as.POSIXct(value, tz = "UTC", tryFormats = formats),
        error = function(e) NA
      )
      as.numeric(parsed) * 1000
    },
    FUN.VALUE = numeric(1),
    USE.NAMES = FALSE
  )
  invalid <- is.na(res) & !is.na(x)
  if (any(invalid)) {
    stop(
      "Failed to parse date(s): ",
      paste(x[invalid][seq_len(min(5L, sum(invalid)))], collapse = ", "),
      ". Use format 'YYYY-MM-DD' or 'YYYY-MM-DD HH:MM:SS'.",
      call. = FALSE
    )
  }
  res
}









