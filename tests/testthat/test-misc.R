test_that("apex(type = 'heatmap') requires an x aesthetic", {
  df <- data.frame(a = c("a", "b"), b = c("c", "d"), v = 1:2)
  expect_error(
    apex(df, aes(y = b, fill = v), "heatmap"),
    "must have an 'x' aesthetic"
  )
})

test_that("apex keeps Date class of x when counting", {
  df <- data.frame(d = as.Date("2024-01-01") + c(0, 0, 1))
  ax <- apex(df, aes(d), "column")
  expect_identical(ax$x$ax_opts$xaxis$type, "datetime")
  data <- ax$x$ax_opts$series[[1]]$data
  expect_length(data, 2)
  expect_identical(data[[1]][[1]], 1704067200000)
  expect_identical(data[[1]][[2]], 2)

  df2 <- data.frame(
    d = as.Date("2024-01-01") + c(0, 0, 1, 1),
    g = c("a", "b", "a", "b")
  )
  ax2 <- apex(df2, aes(d, fill = g), "column")
  expect_identical(ax2$x$ax_opts$xaxis$type, "datetime")
  expect_length(ax2$x$ax_opts$series, 2)
  expect_identical(ax2$x$ax_opts$series[[1]]$data[[1]][[1]], 1704067200000)
})

test_that("restore_x_class only affects dates", {
  x <- as.Date(c("2024-01-02", "2024-01-01"))
  expect_identical(restore_x_class(c("2024-01-01", "2024-01-02"), x), rev(x))
  expect_identical(restore_x_class(c("a", "b"), c("b", "a")), c("a", "b"))
  expect_identical(restore_x_class(c("1", "2"), c(2, 1)), c("1", "2"))
})

test_that("apex does not count observations with ymin/ymax", {
  df <- data.frame(d = as.Date("2024-01-01") + 0:1, lo = 1:2, hi = 3:4)
  ax <- apex(df, aes(x = d, ymin = lo, ymax = hi), "column")
  data <- ax$x$ax_opts$series[[1]]$data
  expect_length(data, 2)
  expect_identical(data[[1]][[1]], 1704067200000)
  expect_identical(data[[1]][[2]], list(1L, 3L))
})

test_that("renderSparkBox uses sparkBoxOutput", {
  expect_identical(attr(renderSparkBox(NULL), "outputFunc"), sparkBoxOutput)
})

test_that("ax_forecast_data_points and ax_nodata pass ... to ApexCharts", {
  ax <- apexchart() %>% ax_forecast_data_points(count = 2, foo = "bar")
  expect_identical(ax$x$ax_opts$forecastDataPoints$count, 2)
  expect_identical(ax$x$ax_opts$forecastDataPoints$foo, "bar")
  ax <- apexchart() %>% ax_nodata(text = "Nothing", foo = "bar")
  expect_identical(ax$x$ax_opts$noData$text, "Nothing")
  expect_identical(ax$x$ax_opts$noData$foo, "bar")
})

test_that("bubble_opts and boxplot_opts arguments are optional", {
  expect_identical(bubble_opts(maxBubbleRadius = 20)$maxBubbleRadius, 20)
  expect_null(bubble_opts(maxBubbleRadius = 20)$minBubbleRadius)
  expect_identical(boxplot_opts(color.upper = "red")$colors, list(upper = "red"))
  expect_null(boxplot_opts()$colors)
})

test_that("marker uses offsetX/offsetY", {
  m <- marker(offsetX = 2, offsetY = 3)
  expect_identical(m$offsetX, 2)
  expect_identical(m$offsetY, 3)
  expect_false(any(c("OffsetX", "OffsetY") %in% names(m)))
})


test_that("compute_count fills missing combinations with 0", {
  res <- compute_count(list(x = c("a", "a", "b"), group = c("u", "v", "u")))
  expect_identical(res$x, c("a", "b", "a", "b"))
  expect_identical(res$group, c("u", "u", "v", "v"))
  expect_identical(res$y, c(1, 1, 1, 0))

  mpg <- ggplot2::mpg
  ax <- apex(mpg, aes(manufacturer, fill = class), type = "column")
  expect_length(ax$x$ax_opts$series, length(unique(mpg$class)))
  n <- vapply(ax$x$ax_opts$series, function(s) length(s$data), integer(1))
  expect_true(all(n == length(unique(mpg$manufacturer))))
})

test_that("compute_count works with unused factor levels", {
  res <- compute_count(list(x = factor("a", levels = c("a", "b"))))
  expect_identical(res$x, c("a", "b"))
  expect_identical(res$y, c(1, 0))
})
