income <- data.frame(
  step = c("Revenue", "Services", "Cost of sales", "Gross profit", "Taxes", "Net income"),
  amount = c(420, 130, -190, NA, -45, NA),
  subtotal = c(FALSE, FALSE, FALSE, TRUE, FALSE, FALSE),
  total = c(FALSE, FALSE, FALSE, FALSE, FALSE, TRUE)
)

test_that("apex(type = 'waterfall') works", {
  ax <- apex(
    income,
    aes(x = step, y = amount, subtotal = subtotal, total = total),
    type = "waterfall"
  )
  expect_identical(ax$x$ax_opts$chart$type, "waterfall")
  series <- ax$x$ax_opts$series
  expect_length(series, 1)
  expect_identical(series[[1]]$name, "amount")
  data <- series[[1]]$data
  expect_length(data, 6)
  # order of steps is kept
  expect_identical(vapply(data, `[[`, "x", FUN.VALUE = character(1)), income$step)
  expect_identical(data[[1]], list(x = "Revenue", y = 420))
  expect_identical(data[[3]], list(x = "Cost of sales", y = -190))
  expect_identical(data[[4]], list(x = "Gross profit", isSubtotal = TRUE))
  expect_identical(data[[6]], list(x = "Net income", isTotal = TRUE))
})

test_that("apex(type = 'waterfall') works without subtotal/total", {
  ax <- apex(income[1:3, ], aes(step, amount), type = "waterfall", serie_name = "Income")
  series <- ax$x$ax_opts$series
  expect_identical(series[[1]]$name, "Income")
  expect_identical(series[[1]]$data[[2]], list(x = "Services", y = 130))
})

test_that("apex(type = 'waterfall') works with groups", {
  scenarios <- data.frame(
    step = rep(c("Start", "Sales", "Costs", "End"), 2),
    amount = c(100, 50, -30, NA, 100, 20, -40, NA),
    scenario = rep(c("B", "A"), each = 4),
    total = rep(c(FALSE, FALSE, FALSE, TRUE), 2)
  )
  ax <- apex(scenarios, aes(step, amount, fill = scenario, total = total), type = "waterfall")
  series <- ax$x$ax_opts$series
  expect_length(series, 2)
  # groups in order of appearance
  expect_identical(series[[1]]$name, "B")
  expect_identical(series[[2]]$name, "A")
  expect_identical(series[[2]]$data[[2]], list(x = "Sales", y = 20))
  expect_identical(series[[2]]$data[[4]], list(x = "End", isTotal = TRUE))
})

test_that("apex(type = 'waterfall') requires x and y", {
  expect_error(apex(income, aes(step), type = "waterfall"), "must be provided")
})

test_that("parse_waterfall_data handles dates and missing flags", {
  res <- parse_waterfall_data(list(
    x = as.Date(c("2024-01-01", "2024-02-01")),
    y = c(10, NA),
    total = c(FALSE, NA)
  ))
  expect_identical(res[[1]]$data[[1]], list(x = "2024-01-01", y = 10))
  expect_identical(res[[1]]$data[[2]], list(x = "2024-02-01", y = NA_real_))
})

test_that("waterfall_opts works", {
  opts <- waterfall_opts(positive = "green", total = "grey", connectors = list(show = FALSE))
  expect_identical(opts$colors, list(positive = "green", total = "grey"))
  expect_identical(opts$connectors, list(show = FALSE))
  expect_length(waterfall_opts(), 0)
})
