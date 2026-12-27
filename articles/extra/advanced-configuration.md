# Advanced configuration

This vignette reviews the options available to customize every part of a
chart: global appearance, titles, colors, grid, axes, series, plot
options, legend, tooltip, annotations and responsiveness. The last part
shows how to combine these options into reusable themes, with charts
inspired by well-known data visualizations: Edward Tufte’s minimalist
charts, slopegraph and sparklines, FiveThirtyEight and The Economist
styles, and a dark financial chart.

``` r

library(apexcharter)
library(htmltools)
data("economics", package = "ggplot2")
data("economics_long", package = "ggplot2")
data("mpg", package = "ggplot2")
data("unhcr_ts", package = "apexcharter")
data("life_expec_long", package = "apexcharter")
data("candles", package = "apexcharter")
```

## How options work

Each `ax_*()` function edits one section of the [ApexCharts
options](https://apexcharts.com/docs/options/):
[`ax_chart()`](https://dreamrs.github.io/apexcharter/reference/ax_chart.md)
edits `chart`,
[`ax_xaxis()`](https://dreamrs.github.io/apexcharter/reference/ax_xaxis.md)
edits `xaxis`,
[`ax_tooltip()`](https://dreamrs.github.io/apexcharter/reference/ax_tooltip.md)
edits `tooltip`, and so on. Functions only document the most common
parameters, but any option can be passed through `...`. Successive calls
are merged, so you can split the configuration in several steps:

``` r

apex(economics, aes(date, psavert), type = "line") %>%
  ax_xaxis(labels = list(style = list(fontSize = "13px"))) %>%
  ax_xaxis(tickAmount = 8) # labels style is kept
```

| Function | ApexCharts option | Used for |
|----|----|----|
| [`ax_chart()`](https://dreamrs.github.io/apexcharter/reference/ax_chart.md) | `chart` | fonts, background, toolbar, zoom, animations, stacking… |
| [`ax_theme()`](https://dreamrs.github.io/apexcharter/reference/ax_theme.md) | `theme` | dark mode, palettes |
| [`ax_title()`](https://dreamrs.github.io/apexcharter/reference/ax_title.md), [`ax_subtitle()`](https://dreamrs.github.io/apexcharter/reference/ax_subtitle.md), [`ax_labs()`](https://dreamrs.github.io/apexcharter/reference/ax_labs.md) | `title`, `subtitle`, axis titles | texts |
| [`ax_colors()`](https://dreamrs.github.io/apexcharter/reference/ax_colors.md), [`ax_colors_manual()`](https://dreamrs.github.io/apexcharter/reference/ax_colors_manual.md), [`ax_fill()`](https://dreamrs.github.io/apexcharter/reference/ax_fill.md) | `colors`, `fill` | colors, gradients, patterns |
| [`ax_grid()`](https://dreamrs.github.io/apexcharter/reference/ax_grid.md) | `grid` | grid lines and background |
| [`ax_xaxis()`](https://dreamrs.github.io/apexcharter/reference/ax_xaxis.md), [`ax_yaxis()`](https://dreamrs.github.io/apexcharter/reference/ax_yaxis.md), [`ax_yaxis2()`](https://dreamrs.github.io/apexcharter/reference/ax_yaxis2.md) | `xaxis`, `yaxis` | axes |
| [`ax_stroke()`](https://dreamrs.github.io/apexcharter/reference/ax_stroke.md), [`ax_markers()`](https://dreamrs.github.io/apexcharter/reference/ax_markers.md), [`ax_dataLabels()`](https://dreamrs.github.io/apexcharter/reference/ax_dataLabels.md) | `stroke`, `markers`, `dataLabels` | series appearance |
| [`ax_plotOptions()`](https://dreamrs.github.io/apexcharter/reference/ax_plotOptions.md) | `plotOptions` | options specific to a chart type |
| [`ax_legend()`](https://dreamrs.github.io/apexcharter/reference/ax_legend.md) | `legend` | legend |
| [`ax_tooltip()`](https://dreamrs.github.io/apexcharter/reference/ax_tooltip.md) | `tooltip` | tooltip |
| [`ax_states()`](https://dreamrs.github.io/apexcharter/reference/ax_states.md) | `states` | hover and selection effects |
| [`ax_annotations()`](https://dreamrs.github.io/apexcharter/reference/ax_annotations.md), `add_*()` | `annotations` | reference lines, areas, points |
| [`ax_responsive()`](https://dreamrs.github.io/apexcharter/reference/ax_responsive.md) | `responsive` | options depending on the width of the chart |
| [`ax_nodata()`](https://dreamrs.github.io/apexcharter/reference/ax_nodata.md) | `noData` | message displayed without data |

Options that expect a JavaScript function (formatters, events, custom
tooltip…) are written with
[`JS()`](https://dreamrs.github.io/apexcharter/reference/apexcharter-exports.md),
and numbers can be formatted with
[`format_num()`](https://dreamrs.github.io/apexcharter/reference/format_num.md)
(based on [d3-format](https://github.com/d3/d3-format)).

## Global appearance

[`ax_chart()`](https://dreamrs.github.io/apexcharter/reference/ax_chart.md)
sets the font used for every text, the default text color (`foreColor`),
the background, and controls the toolbar and animations:

``` r

apex(economics, aes(date, unemploy), type = "area") %>%
  ax_chart(
    fontFamily = "Georgia, serif",
    foreColor = "#5A5A5A",
    background = "#FBF8F1",
    toolbar = list(
      show = TRUE,
      tools = list(download = TRUE, selection = FALSE, zoom = TRUE, zoomin = FALSE, zoomout = FALSE, pan = FALSE, reset = TRUE)
    ),
    animations = list(enabled = TRUE, easing = "easeinout", speed = 600)
  ) %>%
  ax_colors("#8C6D46")
```

A shadow can be added under series with `dropShadow`:

``` r

apex(tail(economics, 60), aes(date, psavert), type = "spline") %>%
  ax_chart(
    dropShadow = list(enabled = TRUE, top = 6, left = 0, blur = 6, opacity = 0.25)
  ) %>%
  ax_stroke(width = 4)
```

[`ax_theme()`](https://dreamrs.github.io/apexcharter/reference/ax_theme.md)
switches to dark mode, and provides 10 predefined palettes (`"palette1"`
to `"palette10"`) or a monochrome palette generated from a single color:

``` r

apex(mpg, aes(manufacturer, fill = class), type = "column") %>%
  ax_chart(stacked = TRUE) %>%
  ax_theme(palette = "palette7")
```

``` r

apex(mpg, aes(class), type = "donut") %>%
  ax_theme(
    monochrome = list(enabled = TRUE, color = "#0B6121", shadeTo = "light", shadeIntensity = 0.8)
  )
```

By default,
[`apex()`](https://dreamrs.github.io/apexcharter/reference/apex.md)
displays axis labels in light grey: use
`options("apex.axis.light" = FALSE)` to keep ApexCharts default colors.

## Titles

[`ax_labs()`](https://dreamrs.github.io/apexcharter/reference/ax_labs.md)
is a shortcut to set title, subtitle and axis titles. For more control,
use
[`ax_title()`](https://dreamrs.github.io/apexcharter/reference/ax_title.md)
and
[`ax_subtitle()`](https://dreamrs.github.io/apexcharter/reference/ax_subtitle.md):

``` r

apex(economics, aes(date, psavert), type = "line") %>%
  ax_title(
    text = "Personal savings rate",
    align = "left",
    margin = 5,
    style = list(fontSize = "20px", fontWeight = 700, color = "#112446")
  ) %>%
  ax_subtitle(
    text = "In percent of disposable income, United States, 1967-2015",
    align = "left",
    style = list(fontSize = "13px", color = "#6C757D")
  ) %>%
  ax_yaxis(title = list(text = "%", rotate = 0, offsetX = 5, style = list(fontWeight = 400)))
```

## Colors and fill

[`ax_colors()`](https://dreamrs.github.io/apexcharter/reference/ax_colors.md)
sets colors in the order of the series,
[`ax_colors_manual()`](https://dreamrs.github.io/apexcharter/reference/ax_colors_manual.md)
associates a color to each serie name:

``` r

eco <- subset(economics_long, variable %in% c("psavert", "uempmed"))

apex(eco, aes(date, value, group = variable), type = "line") %>%
  ax_colors_manual(list(psavert = "#D1495B", uempmed = "#00798C"))
```

[`ax_fill()`](https://dreamrs.github.io/apexcharter/reference/ax_fill.md)
controls the inside of shapes: opacity, gradient, pattern or image:

``` r

apex(economics, aes(date, unemploy), type = "area") %>%
  ax_fill(
    type = "gradient",
    gradient = list(
      shade = "light",
      type = "vertical",
      shadeIntensity = 1,
      gradientToColors = list("#FFFFFF"),
      opacityFrom = 0.9,
      opacityTo = 0.2,
      stops = c(0, 100)
    )
  ) %>%
  ax_colors("#2A9D8F")
```

``` r

apex(mpg, aes(manufacturer, fill = drv), type = "column") %>%
  ax_chart(stacked = TRUE) %>%
  ax_fill(
    type = "pattern",
    opacity = 1,
    pattern = list(
      style = c("verticalLines", "slantedLines", "squares"),
      width = 6,
      height = 6,
      strokeWidth = 2
    )
  ) %>%
  ax_colors(c("#264653", "#2A9D8F", "#E76F51"))
```

## Grid

[`ax_grid()`](https://dreamrs.github.io/apexcharter/reference/ax_grid.md)
shows or hides horizontal and vertical lines, sets their color and dash,
and can color alternate rows or columns:

``` r

apex(tail(economics, 36), aes(date, uempmed), type = "line") %>%
  ax_grid(
    borderColor = "#E0E0E0",
    strokeDashArray = 4,
    xaxis = list(lines = list(show = TRUE)),
    yaxis = list(lines = list(show = TRUE)),
    row = list(colors = c("#F5F5F5", "transparent"), opacity = 0.8),
    padding = list(left = 20, right = 20)
  )
```

## Axes

Labels, axis border, ticks, crosshairs and the small tooltip on the axis
can all be customized:

``` r

apex(mpg, aes(manufacturer), type = "column") %>%
  ax_xaxis(
    labels = list(
      rotate = -45,
      rotateAlways = TRUE,
      style = list(fontSize = "12px", colors = "#333333")
    ),
    axisBorder = list(show = TRUE, color = "#333333", height = 2),
    axisTicks = list(show = TRUE, color = "#333333", height = 6),
    crosshairs = list(fill = list(type = "solid", color = "#FCE4EC"))
  ) %>%
  ax_yaxis(
    title = list(text = "Number of models"),
    labels = list(formatter = format_num(".0f")),
    tooltip = list(enabled = TRUE),
    axisBorder = list(show = TRUE, color = "#333333")
  )
```

The y-axis can be moved on the right (`opposite = TRUE`), reversed
(`reversed = TRUE`), use a logarithmic scale (`logarithmic = TRUE`) and
a second y-axis can be added with
[`ax_yaxis2()`](https://dreamrs.github.io/apexcharter/reference/ax_yaxis2.md):

``` r

apex(eco, aes(date, value, group = variable), type = "line") %>%
  ax_yaxis(
    title = list(text = "Savings rate (%)", style = list(color = "#D1495B")),
    labels = list(style = list(colors = "#D1495B"))
  ) %>%
  ax_yaxis2(
    opposite = TRUE,
    title = list(text = "Unemployment duration (weeks)", style = list(color = "#00798C")),
    labels = list(style = list(colors = "#00798C"))
  ) %>%
  ax_colors(c("#D1495B", "#00798C"))
```

## Series: stroke, markers and data labels

[`ax_stroke()`](https://dreamrs.github.io/apexcharter/reference/ax_stroke.md)
sets the width, curve, dashes and line caps of lines (or borders of bars
and areas), a vector can be used to set a value for each serie:

``` r

apex(eco, aes(date, value, group = variable), type = "line") %>%
  ax_stroke(width = c(3, 1.5), curve = c("smooth", "stepline"), dashArray = c(0, 3), lineCap = "round")
```

[`ax_markers()`](https://dreamrs.github.io/apexcharter/reference/ax_markers.md)
controls the points; with `discrete` you can highlight only some points,
here the maximum:

``` r

recent <- tail(economics, 48)
i_max <- which.max(recent$psavert)

apex(recent, aes(date, psavert), type = "line") %>%
  ax_markers(
    size = 0,
    hover = list(size = 6),
    discrete = list(
      list(seriesIndex = 0, dataPointIndex = i_max - 1, size = 7, fillColor = "#D1495B", strokeColor = "#FFFFFF")
    )
  ) %>%
  ax_colors("#555555")
```

[`ax_dataLabels()`](https://dreamrs.github.io/apexcharter/reference/ax_dataLabels.md)
displays values directly on the chart, with a style, a background and a
formatter:

``` r

apex(tail(economics, 12), aes(date, psavert), type = "column") %>%
  ax_dataLabels(
    enabled = TRUE,
    formatter = format_num(".1f", suffix = "%"),
    offsetY = -20,
    style = list(fontSize = "11px", colors = list("#304758")),
    background = list(enabled = TRUE, foreColor = "#304758", backgroundColor = "#FFFFFF", borderRadius = 3, borderWidth = 1, borderColor = "#CCCCCC")
  ) %>%
  ax_plotOptions(bar = bar_opts(dataLabels = list(position = "top"))) %>%
  ax_colors("#304758")
```

## Plot options

[`ax_plotOptions()`](https://dreamrs.github.io/apexcharter/reference/ax_plotOptions.md)
sets the options specific to a type of chart, helpers like
[`bar_opts()`](https://dreamrs.github.io/apexcharter/reference/bar_opts.md),
[`pie_opts()`](https://dreamrs.github.io/apexcharter/reference/pie_opts.md),
[`radialBar_opts()`](https://dreamrs.github.io/apexcharter/reference/radialBar_opts.md),
[`heatmap_opts()`](https://dreamrs.github.io/apexcharter/reference/heatmap_opts.md),
[`bubble_opts()`](https://dreamrs.github.io/apexcharter/reference/bubble_opts.md)
and
[`boxplot_opts()`](https://dreamrs.github.io/apexcharter/reference/boxplot_opts.md)
list the main ones.

Rounded bars, width of columns and totals of stacked bars:

``` r

apex(mpg, aes(manufacturer, fill = drv), type = "column") %>%
  ax_chart(stacked = TRUE) %>%
  ax_plotOptions(
    bar = bar_opts(
      columnWidth = "60%",
      borderRadius = 4,
      borderRadiusApplication = "end",
      borderRadiusWhenStacked = "last",
      dataLabels = list(
        total = list(enabled = TRUE, style = list(fontSize = "12px", fontWeight = 700))
      )
    )
  )
```

One color per bar with `distributed = TRUE`:

``` r

apex(mpg, aes(class), type = "bar") %>%
  ax_plotOptions(bar = bar_opts(distributed = TRUE, barHeight = "70%", borderRadius = 2)) %>%
  ax_legend(show = FALSE)
```

A donut with a total in the middle:

``` r

apex(mpg, aes(drv), type = "donut") %>%
  ax_plotOptions(
    pie = pie_opts(
      donut = list(
        size = "65%",
        labels = list(
          show = TRUE,
          total = list(show = TRUE, label = "Models", color = "#333333")
        )
      )
    )
  )
```

A gauge built with a radial bar:

``` r

apex(data = NULL, aes(x = "Progress", y = 72), type = "radialBar") %>%
  ax_plotOptions(
    radialBar = radialBar_opts(
      startAngle = -135,
      endAngle = 135,
      hollow = list(size = "65%"),
      track = list(background = "#EEEEEE", strokeWidth = "100%"),
      dataLabels = list(
        name = list(fontSize = "16px", color = "#888888", offsetY = 100),
        value = list(fontSize = "36px", offsetY = -10, formatter = JS("function(val) {return val + '%';}"))
      )
    )
  ) %>%
  ax_fill(type = "gradient", gradient = list(shade = "dark", type = "horizontal", gradientToColors = list("#ABE5A1"), stops = c(0, 100))) %>%
  ax_stroke(lineCap = "round")
```

A heatmap with a color scale defined by ranges:

``` r

set.seed(2024)
activity <- expand.grid(day = c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"), week = paste("Week", 1:8))
activity$value <- sample(0:40, nrow(activity), replace = TRUE)

apex(activity, aes(x = week, y = day, fill = value), type = "heatmap") %>%
  ax_plotOptions(
    heatmap = heatmap_opts(
      radius = 4,
      enableShades = FALSE,
      colorScale = list(
        ranges = list(
          list(from = 0, to = 10, color = "#EBEDF0", name = "low"),
          list(from = 11, to = 20, color = "#9BE9A8", name = "medium"),
          list(from = 21, to = 30, color = "#40C463", name = "high"),
          list(from = 31, to = 40, color = "#216E39", name = "very high")
        )
      )
    )
  ) %>%
  ax_dataLabels(enabled = FALSE) %>%
  ax_stroke(width = 3, colors = list("#FFFFFF"))
```

## Legend

``` r

apex(eco, aes(date, value, group = variable), type = "line") %>%
  ax_legend(
    position = "top",
    horizontalAlign = "right",
    floating = TRUE,
    offsetY = -10,
    fontSize = "13px",
    markers = list(shape = "square", size = 6),
    itemMargin = list(horizontal = 10),
    formatter = JS("function(seriesName) {return seriesName.toUpperCase();}"),
    onItemHover = list(highlightDataSeries = TRUE)
  )
```

Use `show = FALSE` to hide the legend, `showForSingleSeries = TRUE` to
display it for a single serie, and
`onItemClick = list(toggleDataSeries = FALSE)` to prevent hiding series
by clicking the legend.

## Tooltip

The tooltip can be themed, its parts formatted, or completely replaced
by your own HTML with `custom`:

``` r

apex(eco, aes(date, value, group = variable), type = "line") %>%
  ax_tooltip(
    theme = "dark",
    shared = TRUE,
    x = list(format = "MMMM yyyy"),
    y = list(formatter = format_num(".1f")),
    marker = list(show = FALSE)
  )
```

``` r

apex(tail(economics, 60), aes(date, psavert), type = "area") %>%
  ax_tooltip(
    custom = JS(
      "function(opts) {",
      "  var value = opts.series[opts.seriesIndex][opts.dataPointIndex];",
      "  var date = new Date(opts.w.globals.seriesX[opts.seriesIndex][opts.dataPointIndex]);",
      "  var month = date.toLocaleDateString('en-US', {year: 'numeric', month: 'long', timeZone: 'UTC'});",
      "  return '<div style=\"padding: 8px 12px; font-size: 13px;\">' +",
      "    '<div style=\"color: #888;\">' + month + '</div>' +",
      "    '<div style=\"font-size: 20px; font-weight: bold;\">' + value.toFixed(1) + ' %</div>' +",
      "    '</div>';",
      "}"
    )
  ) %>%
  ax_colors("#E76F51")
```

A tooltip fixed in a corner can be set with
[`set_tooltip_fixed()`](https://dreamrs.github.io/apexcharter/reference/set_tooltip_fixed.md).

## States

[`ax_states()`](https://dreamrs.github.io/apexcharter/reference/ax_states.md)
sets the effect applied to a serie or a bar when it is hovered or
selected:

``` r

apex(mpg, aes(class), type = "column") %>%
  ax_states(
    normal = list(filter = list(type = "none")),
    hover = list(filter = list(type = "darken", value = 0.3)),
    active = list(filter = list(type = "none"))
  ) %>%
  ax_colors("#457B9D")
```

## Annotations

Reference lines, areas and points can be added with
[`add_hline()`](https://dreamrs.github.io/apexcharter/reference/add-vh-lines.md),
[`add_vline()`](https://dreamrs.github.io/apexcharter/reference/add-vh-lines.md),
[`add_shade()`](https://dreamrs.github.io/apexcharter/reference/add-shade.md),
[`add_event()`](https://dreamrs.github.io/apexcharter/reference/add_event.md)
and
[`add_point()`](https://dreamrs.github.io/apexcharter/reference/add_point.md).
Their label can be customized with
[`label()`](https://dreamrs.github.io/apexcharter/reference/label.md):

``` r

apex(economics, aes(date, psavert), type = "line") %>%
  add_hline(
    value = mean(economics$psavert),
    color = "#999999",
    dash = 4,
    label = label(text = "Average", position = "left", textAnchor = "start", background = "#999999", color = "#FFFFFF")
  ) %>%
  add_shade(
    from = "1980-01-01", to = "1990-01-01",
    color = "#FCE4EC",
    opacity = 0.6,
    label = label(text = "1980s", borderWidth = 0, background = "transparent", color = "#C2185B")
  ) %>%
  add_point(
    x = economics$date[which.max(economics$psavert)],
    y = max(economics$psavert),
    color = "#C2185B",
    label = label(text = "Maximum", offsetY = -5, background = "#C2185B", color = "#FFFFFF")
  )
```

## Responsive

[`ax_responsive()`](https://dreamrs.github.io/apexcharter/reference/ax_responsive.md)
defines options applied when the chart is narrower than a breakpoint
(resize your browser window to see the result):

``` r

apex(mpg, aes(manufacturer, fill = drv), type = "column") %>%
  ax_chart(stacked = TRUE) %>%
  ax_responsive(
    list(
      breakpoint = 600,
      options = list(
        plotOptions = list(bar = list(horizontal = TRUE)),
        legend = list(position = "bottom")
      )
    )
  )
```

## Raw options

All options can also be written directly as a list with
[`apexchart()`](https://dreamrs.github.io/apexcharter/reference/apexchart.md),
which is useful to adapt an example from the [ApexCharts
documentation](https://apexcharts.com/javascript-chart-demos/):

``` r

apexchart(ax_opts = list(
  chart = list(type = "bar"),
  series = list(list(name = "Sales", data = c(44, 55, 41, 67, 22))),
  xaxis = list(categories = c("North", "South", "East", "West", "Center")),
  plotOptions = list(bar = list(borderRadius = 6, columnWidth = "50%"))
))
```

## Themes inspired by famous data visualizations

A theme is simply a function that applies several `ax_*()` functions, so
that the same style can be reused on any chart. Apply it last, so that
it overrides the default options set by
[`apex()`](https://dreamrs.github.io/apexcharter/reference/apex.md).

### Edward Tufte: maximize the data-ink ratio

In *The Visual Display of Quantitative Information*, Edward Tufte
advocates removing everything that does not represent data
(“chartjunk”): no grid, no background, no borders, a serif font,
discreet labels. A *range-frame* limits the axis to the range of the
data.

``` r

theme_tufte <- function(ax, font = "'ETBembo', Palatino, 'Palatino Linotype', 'Book Antiqua', Georgia, serif") {
  ax %>%
    ax_chart(
      fontFamily = font,
      foreColor = "#111111",
      background = "#FFFFF8",
      toolbar = list(show = FALSE),
      zoom = list(enabled = FALSE),
      animations = list(enabled = FALSE)
    ) %>%
    ax_grid(show = FALSE, padding = list(left = 10, right = 30)) %>%
    ax_xaxis(
      axisBorder = list(show = FALSE),
      axisTicks = list(show = TRUE, color = "#111111", height = 4),
      crosshairs = list(show = FALSE),
      tooltip = list(enabled = FALSE),
      labels = list(style = list(colors = "#111111", fontSize = "12px"))
    ) %>%
    ax_yaxis(
      axisBorder = list(show = FALSE),
      axisTicks = list(show = TRUE, color = "#111111", width = 4),
      labels = list(style = list(colors = "#111111", fontSize = "12px"))
    ) %>%
    ax_title(style = list(fontSize = "20px", fontWeight = 400, color = "#111111")) %>%
    ax_subtitle(style = list(fontSize = "14px", color = "#555555")) %>%
    ax_stroke(width = 1.25, curve = "straight") %>%
    ax_markers(size = 0, hover = list(size = 0)) %>%
    ax_colors("#111111") %>%
    ax_legend(show = FALSE) %>%
    ax_tooltip(theme = "light", marker = list(show = FALSE)) %>%
    ax_states(hover = list(filter = list(type = "none")))
}
```

A time series with a range-frame (the y-axis starts at the minimum and
ends at the maximum of the data) and the last value written next to the
line instead of a legend:

``` r

last <- economics[nrow(economics), ]

apex(economics, aes(date, psavert), type = "line") %>%
  ax_yaxis(
    min = min(economics$psavert),
    max = max(economics$psavert),
    tickAmount = 4,
    forceNiceScale = FALSE,
    labels = list(formatter = format_num(".1f"))
  ) %>%
  add_point(
    x = last$date, y = last$psavert,
    size = 3, color = "#111111", fill = "#111111",
    label = label(
      text = paste0(last$psavert, "%"),
      borderWidth = 0,
      background = "transparent",
      color = "#111111",
      fontSize = "12px",
      offsetX = 25,
      offsetY = 15
    )
  ) %>%
  ax_labs(
    title = "Personal savings rate in the United States",
    subtitle = "Percent of disposable income, 1967-2015"
  ) %>%
  theme_tufte()
```

Tufte also introduced the **slopegraph**, which compares values between
two points in time, with labels directly on the chart:

``` r

apex(life_expec_long, aes(x = year, y = lifeExp, group = country), type = "slope", height = "600px") %>%
  ax_dataLabels(
    enabled = TRUE,
    formatter = JS("function(val, opts) {return opts.w.config.series[opts.seriesIndex].name + '  ' + val.toFixed(1);}"),
    background = list(enabled = FALSE),
    style = list(fontSize = "12px", fontWeight = 400, colors = list("#111111"))
  ) %>%
  ax_labs(title = "Life expectancy at birth, 1972 vs. 2007") %>%
  theme_tufte() %>%
  ax_colors(
    ifelse(unique(life_expec_long[, c("country", "type")])$type == "decreased", "#A50F15", "#BBBBBB")
  ) %>%
  ax_yaxis(show = FALSE) %>%
  ax_xaxis(position = "top", axisTicks = list(show = FALSE), labels = list(style = list(fontSize = "14px")))
```

And **sparklines**, “data-intense, design-simple, word-sized graphics”,
that can be put in a table or a text:

``` r

sparkline <- function(data) {
  apex(data, aes(date, value), type = "line", width = "160px", height = "30px") %>%
    ax_chart(sparkline = list(enabled = TRUE), animations = list(enabled = FALSE)) %>%
    ax_stroke(width = 1) %>%
    ax_colors("#111111") %>%
    ax_tooltip(enabled = FALSE)
}

indicators <- c(
  psavert = "Personal savings rate (%)",
  uempmed = "Median duration of unemployment (weeks)",
  unemploy = "Number of unemployed (thousands)"
)
recent_long <- subset(economics_long, date >= as.Date("2005-01-01"))

tags$table(
  style = "font-family: Palatino, Georgia, serif; border-collapse: collapse;",
  lapply(names(indicators), function(var) {
    data <- subset(recent_long, variable == var)
    tags$tr(
      tags$td(indicators[[var]], style = "padding: 4px 12px 4px 0;"),
      tags$td(sparkline(data)),
      tags$td(format(round(tail(data$value, 1), 1), big.mark = ","), style = "padding-left: 8px; text-align: right;")
    )
  })
)
```

[TABLE]

### FiveThirtyEight

The style of the FiveThirtyEight website: light grey background, thick
lines, strong grid lines, big bold title and a legend at the top:

``` r

theme_fivethirtyeight <- function(ax) {
  ax %>%
    ax_chart(
      fontFamily = "'Helvetica Neue', Helvetica, Arial, sans-serif",
      foreColor = "#3C3C3C",
      background = "#F0F0F0",
      toolbar = list(show = FALSE)
    ) %>%
    ax_grid(
      borderColor = "#CBCBCB",
      strokeDashArray = 0,
      xaxis = list(lines = list(show = TRUE)),
      yaxis = list(lines = list(show = TRUE)),
      padding = list(left = 15, right = 15)
    ) %>%
    ax_xaxis(
      axisBorder = list(show = FALSE),
      axisTicks = list(show = FALSE),
      labels = list(style = list(colors = "#3C3C3C", fontSize = "13px"))
    ) %>%
    ax_yaxis(labels = list(style = list(colors = "#3C3C3C", fontSize = "13px"))) %>%
    ax_title(style = list(fontSize = "22px", fontWeight = 700, color = "#222222")) %>%
    ax_subtitle(style = list(fontSize = "15px", color = "#3C3C3C")) %>%
    ax_stroke(width = 3) %>%
    ax_colors(c("#008FD5", "#FF2700", "#77AB43", "#810F7C", "#E5AE38", "#6D904F")) %>%
    ax_legend(position = "top", horizontalAlign = "left", fontSize = "14px", markers = list(shape = "square"))
}
```

``` r

refugees <- subset(unhcr_ts, population_type == "Refugees (incl. refugee-like situations)")
refugees <- aggregate(n ~ year + continent_origin, data = refugees, FUN = sum)
refugees$date <- as.Date(paste0(refugees$year, "-01-01"))

apex(refugees, aes(date, n, group = continent_origin), type = "line") %>%
  ax_yaxis(labels = list(formatter = format_num("~s"))) %>%
  ax_xaxis(labels = list(format = "yyyy")) %>%
  ax_tooltip(x = list(format = "yyyy")) %>%
  ax_labs(
    title = "Refugees by continent of origin",
    subtitle = "Number of refugees, including refugee-like situations"
  ) %>%
  theme_fivethirtyeight()
#> Warning in make_series(mapdata, mapping, type, serie_name): apex: all groups
#> must have same length! You can use `tidyr::complete` for this.
```

### The Economist

The Economist uses horizontal bars sorted by value, a single blue,
vertical grid lines only and titles aligned on the left:

``` r

last_year <- subset(refugees, year == max(year))
last_year <- last_year[order(last_year$n, decreasing = TRUE), ]

apex(last_year, aes(continent_origin, n), type = "bar") %>%
  ax_chart(
    fontFamily = "'Helvetica Neue', Helvetica, Arial, sans-serif",
    foreColor = "#0C0C0C",
    toolbar = list(show = FALSE)
  ) %>%
  ax_plotOptions(bar = bar_opts(barHeight = "60%")) %>%
  ax_grid(
    borderColor = "#B7C6CF",
    xaxis = list(lines = list(show = TRUE)),
    yaxis = list(lines = list(show = FALSE))
  ) %>%
  ax_xaxis(
    position = "top",
    axisBorder = list(show = FALSE),
    axisTicks = list(show = FALSE),
    labels = list(formatter = format_num("~s"), style = list(fontSize = "13px"))
  ) %>%
  ax_yaxis(
    axisBorder = list(show = TRUE, color = "#0C0C0C"),
    labels = list(style = list(fontSize = "13px", colors = "#0C0C0C"))
  ) %>%
  ax_colors("#006BA2") %>%
  ax_title(
    text = "Where refugees come from",
    align = "left",
    style = list(fontSize = "20px", fontWeight = 700)
  ) %>%
  ax_subtitle(
    text = paste("Number of refugees by continent of origin,", max(last_year$year), "- Source: UNHCR"),
    align = "left",
    style = list(fontSize = "14px", color = "#3F5661")
  ) %>%
  ax_tooltip(y = list(formatter = format_num(",.0f")))
```

### Financial chart in dark mode

A candlestick chart inspired by trading platforms, using
`ax_theme(mode = "dark")` with custom background and colors:

``` r

apex(candles, aes(x = datetime, open = open, close = close, low = low, high = high), type = "candlestick") %>%
  ax_theme(mode = "dark") %>%
  ax_chart(
    background = "#131722",
    foreColor = "#B2B5BE",
    toolbar = list(show = FALSE)
  ) %>%
  ax_plotOptions(
    candlestick = list(
      colors = list(upward = "#26A69A", downward = "#EF5350"),
      wick = list(useFillColor = TRUE)
    )
  ) %>%
  ax_grid(borderColor = "#2A2E39", xaxis = list(lines = list(show = TRUE))) %>%
  ax_xaxis(axisBorder = list(color = "#2A2E39"), axisTicks = list(color = "#2A2E39")) %>%
  ax_yaxis(
    opposite = TRUE,
    tooltip = list(enabled = TRUE),
    labels = list(formatter = format_num(",.2f"))
  ) %>%
  ax_title(text = "Daily prices", style = list(color = "#D1D4DC"))
```
