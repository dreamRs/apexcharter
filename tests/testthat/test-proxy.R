test_that("apexchartProxy works", {
  proxy <- apexchartProxy("chart", session = list(ns = identity))
  
  expect_is(proxy, "apexchart_Proxy")
  
  expect_error(apexchartProxy("chart", NULL))
})


test_that(".ax_proxy & .ax_proxy2  works", {
  
  session <- as.environment(list(
    ns = identity,
    sendCustomMessage = function(type, message) {
      session$lastCustomMessage = list(type = type, message = message)
    }
  ))
  
  proxy <- apexchartProxy("chart", session = session) %>% 
    .ax_proxy(name = "TEST", a = 1)
  
  expect_is(session$lastCustomMessage, "list")
  expect_identical(session$lastCustomMessage$type, "update-apexchart-TEST")
  expect_identical(session$lastCustomMessage$message$id, "chart")
  
  expect_error(.ax_proxy(apexchart(), name = "TEST", a = 1))
  
  proxy <- apexchartProxy("chart", session = session) %>% 
    .ax_proxy2(name = "TEST", list(a = 1))
  
  expect_is(session$lastCustomMessage, "list")
  expect_identical(session$lastCustomMessage$type, "update-apexchart-TEST")
  expect_identical(session$lastCustomMessage$message$id, "chart")
  
  expect_error(.ax_proxy2(apexchart(), name = "TEST", a = 1))
})


test_that("ax_proxy_series works", {
  
  session <- as.environment(list(
    ns = identity,
    sendCustomMessage = function(type, message) {
      session$lastCustomMessage = list(type = type, message = message)
    }
  ))
  
  proxy <- apexchartProxy("chart", session = session) %>% 
    ax_proxy_series(1:10)
  
  expect_is(session$lastCustomMessage, "list")
  expect_identical(session$lastCustomMessage$type, "update-apexchart-series")
  expect_identical(session$lastCustomMessage$message$id, "chart")
  expect_identical(
    session$lastCustomMessage$message$data$series,
    list(list(data = 1:10))
  )
})


test_that("ax_proxy_series works with several series", {
  series <- list(
    list(name = "a", data = 1:3),
    list(name = "b", data = 4:6, type = "line")
  )
  expect_identical(as_series_list(series), series)
})

test_that("ax_proxy_series works with a single serie", {
  serie <- list(name = "a", data = 1:3)
  expect_identical(as_series_list(serie), list(serie))
})

test_that("ax_proxy_series works with data from parse_df()", {
  data <- parse_df(data.frame(x = c("a", "b"), y = 1:2))
  expect_identical(as_series_list(data), list(list(data = data)))
  data <- parse_df(data.frame(x = c("a", "b"), y = 1:2), add_names = TRUE)
  expect_identical(as_series_list(data), list(list(data = data)))
})

test_that("ax_proxy_series keeps data of length one as an array", {
  res <- as_series_list(5)
  expect_true(inherits(res[[1]]$data, "AsIs"))
  expect_identical(
    as.character(jsonlite::toJSON(res, auto_unbox = TRUE)),
    '[{"data":[5]}]'
  )
  res <- as_series_list(list(list(name = "a", data = 5)))
  expect_true(inherits(res[[1]]$data, "AsIs"))
})


test_that("ax_proxy_options works", {
  
  session <- as.environment(list(
    ns = identity,
    sendCustomMessage = function(type, message) {
      session$lastCustomMessage = list(type = type, message = message)
    }
  ))
  
  proxy <- apexchartProxy("chart", session = session) %>% 
    ax_proxy_options(list(
      xaxis = list(
        labels = list(show = TRUE)
      ),
      yaxis = list(
        title = list(text = FALSE)
      )
    ))
  
  expect_is(session$lastCustomMessage, "list")
  expect_identical(session$lastCustomMessage$type, "update-apexchart-options")
  expect_identical(session$lastCustomMessage$message$id, "chart")
})


test_that("ax_proxy_toggle_series works", {
  
  session <- as.environment(list(
    ns = identity,
    sendCustomMessage = function(type, message) {
      session$lastCustomMessage = list(type = type, message = message)
    }
  ))
  
  proxy <- apexchartProxy("chart", session = session) %>% 
    ax_proxy_toggle_series("serie1")
  
  expect_is(session$lastCustomMessage, "list")
  expect_identical(session$lastCustomMessage$type, "update-apexchart-toggle-series")
  expect_identical(session$lastCustomMessage$message$id, "chart")
})
