# to_js_time / format_date ----

test_that("to_js_time works with Date", {
  expect_identical(
    to_js_time(as.Date(c("1970-01-02", "2024-01-01"))),
    c(86400000, 1704067200000)
  )
})

test_that("to_js_time works with POSIXct whatever the time zone", {
  expect_identical(
    to_js_time(as.POSIXct("2024-01-01 10:00:00", tz = "UTC")),
    1704103200000
  )
  expect_identical(
    to_js_time(as.POSIXct("2024-01-01 11:00:00", tz = "Europe/Paris")),
    1704103200000
  )
  expect_identical(
    to_js_time(as.POSIXlt("2024-01-01 11:00:00", tz = "Europe/Paris")),
    1704103200000
  )
})

test_that("to_js_time parses character in UTC", {
  expect_identical(to_js_time("2024-01-01"), 1704067200000)
  expect_identical(to_js_time("2024/01/01"), 1704067200000)
  expect_identical(to_js_time("2024-01-01 10:00"), 1704103200000)
  expect_identical(to_js_time("2024-01-01 10:00:00"), 1704103200000)
  expect_identical(to_js_time("2024-01-01T10:00:00"), 1704103200000)
  expect_identical(to_js_time(factor("2024-01-01")), 1704067200000)
  # mixed formats are parsed element-wise
  expect_identical(
    to_js_time(c("2024-01-01", "2024-01-01 10:00:00")),
    c(1704067200000, 1704103200000)
  )
})

test_that("to_js_time handles numeric, NA, NULL and errors", {
  expect_identical(to_js_time(1704067200000), 1704067200000)
  expect_identical(to_js_time(c("2024-01-01", NA)), c(1704067200000, NA_real_))
  expect_null(to_js_time(NULL))
  expect_error(to_js_time("not a date"), "Failed to parse")
  expect_error(to_js_time(TRUE), "Dates must be")
})

test_that("format_date returns numeric timestamps", {
  expect_identical(format_date("2024-01-01"), 1704067200000)
  expect_identical(
    format_date(c("2024-01-01", "2024-01-02")),
    c(1704067200000, 1704153600000)
  )
  expect_false(inherits(format_date("2024-01-01"), "JS_EVAL"))
})


# Annotations ----

df_date <- data.frame(
  date = as.Date("2024-01-01") + 0:13,
  value = 1:14
)
df_time <- data.frame(
  date = seq(
    from = as.POSIXct("2024-01-01 00:00:00", tz = "Europe/Paris"),
    by = "day",
    length.out = 14
  ),
  value = 1:14
)

test_that("add_event works with character, Date and POSIXct", {
  ax <- apex(df_date, aes(date, value), "line") %>%
    add_event(when = "2024-01-02") %>%
    add_event(when = as.Date("2024-01-02")) %>%
    add_event(when = as.POSIXct("2024-01-02 01:00:00", tz = "Europe/Paris"))
  x <- vapply(ax$x$ax_opts$annotations$xaxis, `[[`, "x", FUN.VALUE = numeric(1))
  expect_identical(x, rep(1704153600000, 3))
})

test_that("add_event works with several dates", {
  ax <- apex(df_date, aes(date, value), "line") %>%
    add_event(when = as.Date(c("2024-01-01", "2024-01-02")))
  x <- vapply(ax$x$ax_opts$annotations$xaxis, `[[`, "x", FUN.VALUE = numeric(1))
  expect_identical(x, c(1704067200000, 1704153600000))
})

test_that("add_shade converts from and to", {
  ax <- apex(df_time, aes(date, value), "line") %>%
    add_shade(
      from = as.POSIXct("2024-01-01 11:00:00", tz = "Europe/Paris"),
      to = "2024-01-02"
    )
  annot <- ax$x$ax_opts$annotations$xaxis[[1]]
  expect_identical(annot$x, 1704103200000)
  expect_identical(annot$x2, 1704153600000)
})

test_that("add_event_marker converts dates", {
  ax <- apex(df_date, aes(date, value), "line") %>%
    add_event_marker(when = as.Date("2024-01-02"), y = 2)
  expect_identical(ax$x$ax_opts$annotations$points[[1]]$x, 1704153600000)
})

test_that("add_shade_weekend works with Date (friday noon to sunday noon, UTC)", {
  ax <- apex(df_date, aes(date, value), "line") %>%
    add_shade_weekend()
  annot <- ax$x$ax_opts$annotations$xaxis[[1]]
  expect_identical(annot$x, 1704456000000)  # 2024-01-05 12:00 UTC
  expect_identical(annot$x2, 1704628800000) # 2024-01-07 12:00 UTC
})

test_that("add_shade_weekend uses time zone of POSIXct data", {
  ax <- apex(df_time, aes(date, value), "line") %>%
    add_shade_weekend()
  annot <- ax$x$ax_opts$annotations$xaxis[[1]]
  expect_identical(annot$x, 1703890800000)  # 2023-12-30 00:00 Europe/Paris
  expect_identical(annot$x2, 1704063600000) # 2024-01-01 00:00 Europe/Paris
})


# Timeline ----

test_that("parse_timeline_data returns numeric timestamps", {
  tl <- parse_timeline_data(list(
    x = "A",
    start = as.POSIXct("2024-01-01 11:00:00", tz = "Europe/Paris"),
    end = as.POSIXct("2024-01-02 01:00:00", tz = "Europe/Paris")
  ))
  expect_identical(tl[[1]]$y, c(1704103200000, 1704153600000))

  tl <- parse_timeline_data(list(
    x = "A",
    start = as.Date("2024-01-01"),
    end = as.Date("2024-01-02")
  ))
  expect_identical(tl[[1]]$y, c(1704067200000, 1704153600000))
})
