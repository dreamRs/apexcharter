candle_data <- function(x) {
  data.frame(
    x = x,
    open = c(10, 12),
    high = c(15, 16),
    low = c(8, 11),
    close = c(12, 14)
  )
}

test_that("candlestick works with Date", {
  df <- candle_data(as.Date(c("2024-01-01", "2024-01-02")))
  ax <- apex(df, aes(x = x, open = open, close = close, low = low, high = high), type = "candlestick")
  data <- ax$x$ax_opts$series[[1]]$data
  expect_identical(data[[1]]$x, 1704067200000)
  expect_identical(data[[2]]$x, 1704153600000)
  expect_identical(data[[1]]$y, c(10, 15, 8, 12))
})

test_that("candlestick works with POSIXct", {
  df <- candle_data(as.POSIXct(c("2024-01-01 10:00:00", "2024-01-01 11:00:00"), tz = "UTC"))
  ax <- apex(df, aes(x = x, open = open, close = close, low = low, high = high), type = "candlestick")
  data <- ax$x$ax_opts$series[[1]]$data
  expect_identical(data[[1]]$x, 1704103200000)
  expect_identical(data[[2]]$x, 1704106800000)
})

test_that("candlestick_x converts to milliseconds", {
  expect_identical(candlestick_x(as.Date("1970-01-02")), 86400000)
  expect_identical(candlestick_x(as.POSIXct("1970-01-01 00:00:01", tz = "UTC")), 1000)
})
