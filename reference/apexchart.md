# Create an ApexCharts widget

Create an ApexCharts widget

## Usage

``` r
apexchart(
  ax_opts = list(),
  auto_update = TRUE,
  width = NULL,
  height = NULL,
  elementId = NULL,
  lazy = getOption("apex.lazy", default = FALSE)
)
```

## Arguments

- ax_opts:

  A `list` in JSON format with chart parameters.

- auto_update:

  In Shiny application, update existing chart rather than generating new
  one. Can be `TRUE`/`FALSE` or use
  [`config_update()`](https://dreamrs.github.io/apexcharter/reference/config_update.md)
  for more control.

- width, height:

  A numeric input in pixels.

- elementId:

  Use an explicit element ID for the widget.

- lazy:

  Draw the chart only when it gets close to the visible part of the
  page, instead of when the page is loaded. Useful when a page contains
  many charts (long report, Shiny tab with lots of charts): the page is
  displayed faster, and charts are drawn while scrolling. Default value
  can be changed for all charts with `options("apex.lazy" = TRUE)`.
  Updates made with a proxy (see
  [`ax_proxy_series()`](https://dreamrs.github.io/apexcharter/reference/ax_proxy_series.md))
  on a chart not drawn yet are applied once the chart is drawn.

## Value

An `apexchart()` `htmlwidget` object.

## See also

For quickly create a chart, see
[`apex()`](https://dreamrs.github.io/apexcharter/reference/apex.md).

## Examples

``` r
library(apexcharter)

# Use raw API by passing a list of
# parameters to the function

apexchart(ax_opts = list(
  chart = list(
    type = "bar"
  ),
  series = list(list(
    name = "Example",
    data = sample(1:100, 5)
  )),
  xaxis = list(
    categories = LETTERS[1:5]
  )
))

{"x":{"ax_opts":{"chart":{"type":"bar"},"series":[{"name":"Example","data":[47,31,68,73,69]}],"xaxis":{"categories":["A","B","C","D","E"]}},"auto_update":{"series_animate":true,"update_options":false,"options_animate":true,"options_redrawPaths":true,"update_synced_charts":false},"sparkbox":false,"lazy":false},"evals":[],"jsHooks":[]}

# Or use apexchart() to initialize the chart
# before passing parameters

apexchart() %>%
  ax_chart(type = "bar") %>%
  ax_series(
    list(
      name = "Example",
      data = sample(1:100, 5)
    )
  ) %>%
  ax_xaxis(
    categories = LETTERS[1:5]
  )

{"x":{"ax_opts":{"chart":{"type":"bar"},"series":[{"name":"Example","data":[5,24,79,77,2]}],"xaxis":{"categories":["A","B","C","D","E"]}},"auto_update":{"series_animate":true,"update_options":false,"options_animate":true,"options_redrawPaths":true,"update_synced_charts":false},"sparkbox":false,"lazy":false},"evals":[],"jsHooks":[]}
```
