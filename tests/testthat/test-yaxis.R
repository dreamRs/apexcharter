test_that("ax_yaxis2() works without an existing y-axis", {
  ax <- apexchart() %>% ax_yaxis2(opposite = TRUE)
  yaxis <- ax$x$ax_opts$yaxis
  expect_true(inherits(yaxis, "yaxis2"))
  expect_length(yaxis, 2)
  expect_identical(yaxis[[2]]$opposite, TRUE)
  expect_identical(
    as.character(jsonlite::toJSON(unclass(yaxis), auto_unbox = TRUE)),
    '[{},{"opposite":true}]'
  )
})

test_that("ax_yaxis() after ax_yaxis2() updates the first axis", {
  ax <- apexchart() %>%
    ax_yaxis(min = 0) %>%
    ax_yaxis2(opposite = TRUE) %>%
    ax_yaxis(max = 10)
  yaxis <- ax$x$ax_opts$yaxis
  expect_identical(yaxis[[1]]$min, 0)
  expect_identical(yaxis[[1]]$max, 10)
  expect_identical(yaxis[[2]]$opposite, TRUE)
})

test_that("ax_yaxis2() called twice merges options", {
  ax <- apexchart() %>%
    ax_yaxis2(opposite = TRUE) %>%
    ax_yaxis2(title = list(text = "Y2"))
  yaxis <- ax$x$ax_opts$yaxis
  expect_identical(yaxis[[2]]$opposite, TRUE)
  expect_identical(yaxis[[2]]$title$text, "Y2")
})

test_that("ax_labs(y = ) works after ax_yaxis2()", {
  ax <- apexchart() %>%
    ax_yaxis2(opposite = TRUE) %>%
    ax_labs(y = "Y1")
  expect_identical(ax$x$ax_opts$yaxis[[1]]$title$text, "Y1")
})
