test_that("serie_name is used as series name for boxplot", {
  ax <- apex(mtcars, aes(factor(cyl), mpg), type = "boxplot", serie_name = "MPG")
  serie <- ax$x$ax_opts$series[[1]]
  expect_identical(serie$name, "MPG")
  expect_null(serie$serie_name)
  expect_identical(serie$type, "boxPlot")
})

test_that("boxplot without serie_name has no name", {
  box <- apex(mtcars, aes(factor(cyl), mpg), type = "boxplot")
  expect_null(box$x$ax_opts$series[[1]]$name)
})

test_that("types requiring ApexCharts >= 5 are not available", {
  expect_error(apex(mtcars, aes(factor(cyl), mpg), type = "violin"))
  expect_error(apex(mtcars, aes(factor(cyl), mpg), type = "streamgraph"))
  expect_error(apex(mtcars, aes(factor(cyl), mpg), type = "waterfall"))
})
