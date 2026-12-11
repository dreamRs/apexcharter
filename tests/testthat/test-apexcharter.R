context("apexcharter")

test_that("apexchart works", {
  
  ax <- apexchart(list())
  expect_is(ax, "apexcharter")
})


test_that("add_locale_apex works", {
  
  ax <- apexchart(list(chart = list(defaultLocale = "fr"))) %>% 
    add_locale_apex
  expect_is(ax, "apexcharter")
  expect_is(ax$x$ax_opts$chart$locales, "list")
})



test_that("lazy rendering option works", {

  ax <- apexchart(list())
  expect_false(ax$x$lazy)

  ax <- apexchart(list(), lazy = TRUE)
  expect_true(ax$x$lazy)

  # default value for all charts
  op <- options("apex.lazy" = TRUE)
  on.exit(options(op))
  ax <- apexchart(list())
  expect_true(ax$x$lazy)
  options(op)

  # with apex(), and for each chart of facets
  ax <- apex(mtcars, aes(wt, mpg), type = "scatter", lazy = TRUE)
  expect_true(ax$x$lazy)
  facets <- build_facets(ax_facet_wrap(ax, vars(cyl)))
  expect_true(all(vapply(facets$facets, function(x) isTRUE(x$x$lazy), logical(1))))
})
