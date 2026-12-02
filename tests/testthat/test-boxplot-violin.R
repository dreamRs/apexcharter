test_that("serie_name is used as series name for boxplot", {
  ax <- apex(mtcars, aes(factor(cyl), mpg), type = "boxplot", serie_name = "MPG")
  serie <- ax$x$ax_opts$series[[1]]
  expect_identical(serie$name, "MPG")
  expect_null(serie$serie_name)
  expect_identical(serie$type, "boxPlot")
})

test_that("serie_name is used as series name for violin", {
  ax <- apex(mtcars, aes(factor(cyl), mpg), type = "violin", serie_name = "MPG")
  serie <- ax$x$ax_opts$series[[1]]
  expect_identical(serie$name, "MPG")
  expect_null(serie$serie_name)
  expect_identical(serie$type, "violin")
})

test_that("boxplot and violin without serie_name have no name", {
  box <- apex(mtcars, aes(factor(cyl), mpg), type = "boxplot")
  expect_null(box$x$ax_opts$series[[1]]$name)
  vio <- apex(mtcars, aes(factor(cyl), mpg), type = "violin")
  expect_null(vio$x$ax_opts$series[[1]]$name)
})
