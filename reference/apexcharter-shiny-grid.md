# Shiny bindings for grid with apexcharter

Output and render functions for using apexcharter grid within Shiny
applications and interactive Rmd documents.

## Usage

``` r
apexgridOutput(outputId)

renderApexgrid(expr, env = parent.frame(), quoted = FALSE)
```

## Arguments

- outputId:

  output variable to read from

- expr:

  An expression that generates a apexcharter grid.

- env:

  The environment in which to evaluate `expr`.

- quoted:

  Is `expr` a quoted expression (with
  [`quote()`](https://rdrr.io/r/base/substitute.html))? This is useful
  if you want to save an expression in a variable.

## Value

An Apexcharts output that can be included in the application UI.

## Examples

``` r

library(shiny)
library(apexcharter)
data("mpg", package = "ggplot2")

ui <- fluidPage(

  tags$h2("Apexcharts Grid Example"),

  apexgridOutput("myfacet")

)

server <- function(input, output, session) {

  output$myfacet <- renderApexgrid({
    a1 <- apex(mpg, aes(manufacturer), type = "bar")
    a2 <- apex(mpg, aes(trans), type = "column")
    a3 <- apex(mpg, aes(drv), type = "pie")

    apex_grid(
      a1, a2, a3,
      grid_area = c("1 / 1 / 3 / 2", "1 / 2 / 2 / 4", "2 / 2 / 3 / 4"),
      ncol = 3,
      nrow = 2,
      height = "600px"
    )
  })

}

if (interactive())
  shinyApp(ui, server)
```
