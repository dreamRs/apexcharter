test_that("format_num works", {
  fmt <- format_num("~s")
  expect_is(fmt, "JS_EVAL")
  expect_error(format_num(".0f", locale = "DONT_EXIST"))
})

test_that("format_num escapes prefix, suffix, format and na_label", {
  fmt <- format_num(
    format = ",.2f",
    prefix = "l'",
    suffix = " d'habitants \"x\"",
    na_label = "n'a"
  )
  expect_true(grepl('"l\'"', fmt, fixed = TRUE))
  expect_true(grepl('" d\'habitants \\"x\\""', fmt, fixed = TRUE))
  expect_true(grepl('locale.format(",.2f")', fmt, fixed = TRUE))
  expect_true(grepl('return "n\'a";', fmt, fixed = TRUE))
  # no more single-quoted strings built from user input
  expect_false(grepl("'l''", fmt, fixed = TRUE))
})

test_that("format_num embeds locale as an object literal", {
  fmt <- format_num(",.2f", locale = "de-CH")
  expect_false(grepl("JSON.parse", fmt, fixed = TRUE))
  expect_true(grepl('"thousands": "\'"', fmt, fixed = TRUE))
})

test_that("format_num na_label can be disabled", {
  fmt <- format_num(",.2f", na_label = NULL)
  expect_false(grepl("typeof value", fmt, fixed = TRUE))
})

test_that("js_string returns a quoted JavaScript string", {
  expect_identical(js_string("a'b"), '"a\'b"')
  expect_identical(js_string('a"b'), '"a\\"b"')
  expect_identical(js_string(""), '""')
  expect_error(js_string(c("a", "b")))
  expect_error(js_string(NA))
})


test_that("format_num accepts NULL for prefix and suffix", {
  expect_identical(
    format_num(",", prefix = NULL, suffix = NULL),
    format_num(",", prefix = "", suffix = "")
  )
})
