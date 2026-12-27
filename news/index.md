# Changelog

## apexcharter 0.5.2

- ApexCharts.js is now pinned to version 4.7.0, the last version
  released under the MIT license: versions \>= 5.0.0 are distributed
  under a dual license, requiring a paid license for organizations with
  \$2M or more in annual revenue, budget or funding (see
  <https://apexcharts.com/license>). As a consequence,
  `apex(type = "violin")` and `apex(type = "streamgraph")` (added in
  versions 0.5.0 and 0.5.1) are no longer available. Locales available
  with `ax_chart(defaultLocale = )` are those of ApexCharts.js 4.7.0 (10
  new locales).
- [`ax_yaxis()`](https://dreamrs.github.io/apexcharter/reference/ax_yaxis.md)/[`ax_yaxis2()`](https://dreamrs.github.io/apexcharter/reference/ax_yaxis2.md):
  fixed options being ignored once a secondary y-axis was defined
  (e.g. [`ax_yaxis()`](https://dreamrs.github.io/apexcharter/reference/ax_yaxis.md)
  or `ax_labs(y = )` after
  [`ax_yaxis2()`](https://dreamrs.github.io/apexcharter/reference/ax_yaxis2.md)).
  [`ax_yaxis2()`](https://dreamrs.github.io/apexcharter/reference/ax_yaxis2.md)
  now also works when no primary y-axis is defined.
- [`apex()`](https://dreamrs.github.io/apexcharter/reference/apex.md):
  argument `serie_name` was ignored for `type = "boxplot"`.
- `apex(type = "candlestick")`: fixed wrong dates (January 1970) when
  `x` is a `Date`.
- Dates in annotations
  ([`add_event()`](https://dreamrs.github.io/apexcharter/reference/add_event.md),
  [`add_event_marker()`](https://dreamrs.github.io/apexcharter/reference/add_event_marker.md),
  [`add_shade()`](https://dreamrs.github.io/apexcharter/reference/add-shade.md),
  [`add_shade_weekend()`](https://dreamrs.github.io/apexcharter/reference/add-shade.md),
  [`add_point()`](https://dreamrs.github.io/apexcharter/reference/add_point.md)),
  timelines and facets scales are now converted to timestamps in R
  instead of using `new Date()` in the browser: this fixes a shift by
  the browser time zone with `POSIXct` or datetime strings. Character
  strings are interpreted in UTC. `Date` and `POSIXct` objects can now
  also be used in
  [`add_event()`](https://dreamrs.github.io/apexcharter/reference/add_event.md)/[`add_shade()`](https://dreamrs.github.io/apexcharter/reference/add-shade.md).
- [`format_date()`](https://dreamrs.github.io/apexcharter/reference/format_date.md)
  now returns a numeric timestamp (milliseconds since epoch) instead of
  a JavaScript expression, and is vectorized.
- [`format_num()`](https://dreamrs.github.io/apexcharter/reference/format_num.md):
  `prefix`, `suffix`, `format` and `na_label` are now escaped, so they
  can contain quotes (e.g. `suffix = " d'habitants"`) (`NULL` is still
  accepted for `prefix` and `suffix`). Fixed `locale = "de-CH"`
  (thousands separator is an apostrophe), and `na_label` is now also
  used for `undefined` values.
- `apex(type = "heatmap")`: missing `x` aesthetic is now correctly
  detected.
- [`apex()`](https://dreamrs.github.io/apexcharter/reference/apex.md):
  when counting observations (no `y` aesthetic), `x` keeps its
  `Date`/`POSIXct` class, so the x-axis stays a datetime axis. Counts
  are no longer computed when `ymin`/`ymax` aesthetics are used.
- [`apex()`](https://dreamrs.github.io/apexcharter/reference/apex.md):
  fixed error when counting observations by group
  (e.g. `aes(x, fill = group)` without `y`) if some combinations of `x`
  and `group` don’t exist in data, and with unused factor levels.
- [`renderSparkBox()`](https://dreamrs.github.io/apexcharter/reference/apexcharter-shiny.md)
  now uses
  [`sparkBoxOutput()`](https://dreamrs.github.io/apexcharter/reference/apexcharter-shiny.md)
  (default height of 160px when rendered dynamically).
- [`ax_forecast_data_points()`](https://dreamrs.github.io/apexcharter/reference/ax_forecast_data_points.md)
  and
  [`ax_nodata()`](https://dreamrs.github.io/apexcharter/reference/ax_nodata.md):
  additional arguments in `...` are now passed to ApexCharts.
- [`bubble_opts()`](https://dreamrs.github.io/apexcharter/reference/bubble_opts.md)
  and
  [`boxplot_opts()`](https://dreamrs.github.io/apexcharter/reference/boxplot_opts.md):
  all arguments are now optional.
- Annotations markers: fixed `offsetX`/`offsetY` options names.
- [`ax_proxy_series()`](https://dreamrs.github.io/apexcharter/reference/ax_proxy_series.md)
  can now update several series at once: use a list of series (each one
  being a list with a `data` element, and optionally `name`, `type`, …).
  Passing data for a single serie still works as before.
- [`apex()`](https://dreamrs.github.io/apexcharter/reference/apex.md):
  documentation of argument `type` now lists all available types and the
  aesthetics they use.
- [`apexchart()`](https://dreamrs.github.io/apexcharter/reference/apexchart.md)
  and
  [`apex()`](https://dreamrs.github.io/apexcharter/reference/apex.md):
  new argument `lazy` to draw the chart only when it gets close to the
  visible part of the page, useful when a page contains many charts (the
  page is displayed faster, charts are drawn while scrolling). Default
  value can be set for all charts with `options("apex.lazy" = TRUE)`.
  Updates from proxies
  ([`ax_proxy_series()`](https://dreamrs.github.io/apexcharter/reference/ax_proxy_series.md),
  [`ax_proxy_options()`](https://dreamrs.github.io/apexcharter/reference/ax_proxy_options.md),
  `ax_proxy_toggle_series()`) sent before a chart is drawn are now
  applied once the chart is drawn, instead of being ignored.

## apexcharter 0.5.1

CRAN release: 2026-09-23

- Updated ApexCharts.js to 7.4.0 (see
  <https://github.com/apexcharts/apexcharts.js/releases>).

## apexcharter 0.5.0

CRAN release: 2026-06-23

- Updated ApexCharts.js to 5.15.2 (see
  <https://github.com/apexcharts/apexcharts.js/releases>).
- [`apex()`](https://dreamrs.github.io/apexcharter/reference/apex.md) :
  added support for `type = "violin"`, see vignette for an example.
- [`apexchart()`](https://dreamrs.github.io/apexcharter/reference/apexchart.md)
  changed default size in rmarkdown document to “400px”.

## apexcharter 0.4.6

- Updated ApexCharts.js to 5.10.1 (see
  <https://github.com/apexcharts/apexcharts.js/releases>).

## apexcharter 0.4.5

CRAN release: 2026-01-07

- Updated ApexCharts.js to 5.3.6 (see
  <https://github.com/apexcharts/apexcharts.js/releases>).
- [`format_num()`](https://dreamrs.github.io/apexcharter/reference/format_num.md):
  added `na_label` argument to specify how to represent missing values.

## apexcharter 0.4.4

CRAN release: 2024-09-06

- Updated ApexCharts.js to 3.53.0 (see
  <https://github.com/apexcharts/apexcharts.js/releases>).
- `ax_facet_wrap`: fixed a bug generating CSS grid when using an xaxis
  title.

## apexcharter 0.4.3

CRAN release: 2024-05-15

- Updated ApexCharts.js to 3.49.1 (see
  <https://github.com/apexcharts/apexcharts.js/releases>).
- New chart type : slope charts.

## apexcharter 0.4.2

CRAN release: 2024-02-28

- Updated ApexCharts.js to 3.46.0 (see
  <https://github.com/apexcharts/apexcharts.js/releases>).

## apexcharter 0.4.1

CRAN release: 2023-06-14

- Updated ApexCharts.js to 3.41.0 (new charts type: dumbbell chart and
  funnel chart).
- [`apex()`](https://dreamrs.github.io/apexcharter/reference/apex.md) :
  added support for boxplot.
- New function
  [`ax_forecast_data_points()`](https://dreamrs.github.io/apexcharter/reference/ax_forecast_data_points.md)
  to mark points as forecasted values.

## apexcharter 0.4.0

CRAN release: 2023-01-08

- Updated ApexCharts.js to 3.36.3.
- New chart type : range area charts.
- Facets: correctly manage secondary y axis.

## apexcharter 0.3.1

CRAN release: 2022-02-27

- Updated ApexCharts.js to 3.33.1
- Minimal {htmlwidgets} version required \>= 1.5.3

## apexcharter 0.3.0

CRAN release: 2021-10-21

- Updated ApexCharts.js to 3.29.0
- Internal: use [{packer}](https://github.com/JohnCoene/packer) to
  manage JavaScript assets.
- `d3.format` JavaScript functions are now available in browser under
  [`format()`](https://rdrr.io/r/base/format.html) and `formatLocale()`.

## apexcharter 0.2.0

CRAN release: 2021-05-11

- Updated ApexCharts.js to 3.26.2
- New functions
  [`ax_facet_wrap()`](https://dreamrs.github.io/apexcharter/reference/apex-facets.md)
  and
  [`ax_facet_grid()`](https://dreamrs.github.io/apexcharter/reference/apex-facets.md)
  to create faceting charts.
- New function
  [`apex_grid()`](https://dreamrs.github.io/apexcharter/reference/apex_grid.md)
  to combine several charts in a grid.

## apexcharter 0.1.8

CRAN release: 2020-11-18

- Updated ApexCharts.js to 3.22.2

### Bugfixes

- Fixed bad JavaScript namespace
- Fixed bug in groups with scatter chart

## apexcharter 0.1.7

CRAN release: 2020-10-16

- Updated ApexCharts.js to 3.22.0
- New chart type: treemap, see vignette for example.
- New function
  [`ax_colors_manual()`](https://dreamrs.github.io/apexcharter/reference/ax_colors_manual.md)
  to set color mapping manually.
- [`apex()`](https://dreamrs.github.io/apexcharter/reference/apex.md)
  now accept `polarArea` as type of chart.

## apexcharter 0.1.6

CRAN release: 2020-09-09

- Updated ApexCharts.js to 3.20.1
- New functions
  [`add_line()`](https://dreamrs.github.io/apexcharter/reference/add-line.md)
  and
  [`add_smooth_line()`](https://dreamrs.github.io/apexcharter/reference/add-line.md)
  to add simple or trend line on charts (scatter & bars).
- New Shiny input: export, to retrieve chart’s base64 dataURI.

## apexcharter 0.1.5

CRAN release: 2020-06-23

- Updated ApexCharts.js to 3.18.1
- Support for candlestick charts in
  [`apex()`](https://dreamrs.github.io/apexcharter/reference/apex.md).
- [`apex()`](https://dreamrs.github.io/apexcharter/reference/apex.md)
  has a new argument `synchronize` to easily synchronize charts
  together.
- [`apex()`](https://dreamrs.github.io/apexcharter/reference/apex.md)
  has new charts type: area-spline, area-step and step.

### New functions

- `spark_box` to create boxes with sparkline, see corresponding vignette
  for more details.
- [`add_shade()`](https://dreamrs.github.io/apexcharter/reference/add-shade.md),
  [`add_shade_weekend()`](https://dreamrs.github.io/apexcharter/reference/add-shade.md),
  [`add_event()`](https://dreamrs.github.io/apexcharter/reference/add_event.md)
  to add annotations on time-series charts.
- [`add_hline()`](https://dreamrs.github.io/apexcharter/reference/add-vh-lines.md),
  [`add_vline()`](https://dreamrs.github.io/apexcharter/reference/add-vh-lines.md),
  [`add_point()`](https://dreamrs.github.io/apexcharter/reference/add_point.md)
  to add annotations on charts.
- [`set_tooltip_fixed()`](https://dreamrs.github.io/apexcharter/reference/set_tooltip_fixed.md)
  to fix tooltip in specific position.

### Bugfixes

- Xaxis datetime now display properly with columns and bars.
- Dark mode wasn’t activated properly in
  [`ax_theme()`](https://dreamrs.github.io/apexcharter/reference/ax_theme.md).

## apexcharter 0.1.4

CRAN release: 2020-03-31

- Upgraded ApexCharts.js to 3.17.1
- Fixed a bug in grouped bar charts with different levels in groups.
- New vignette to explain how to sync charts.
- New vignette to show shiny usage.
- Added functions
  [`set_input_click()`](https://dreamrs.github.io/apexcharter/reference/set_input_click.md),
  [`set_input_zoom()`](https://dreamrs.github.io/apexcharter/reference/set_input_zoom.md)
  and
  [`set_input_selection()`](https://dreamrs.github.io/apexcharter/reference/set_input_selection.md)
  to add interaction in Shiny applications.

## apexcharter 0.1.3

CRAN release: 2019-11-27

- Upgraded ApexCharts.js to 3.10.1
- New function
  [`format_num()`](https://dreamrs.github.io/apexcharter/reference/format_num.md)
  to format labels on y-axis or tooltip for example.
- Added localization configs file, see
  [`?ax_chart`](https://dreamrs.github.io/apexcharter/reference/ax_chart.md)
  for examples.

## apexcharter 0.1.2

CRAN release: 2019-08-22

- Upgraded ApexCharts.js to 3.8.2
- Set parent container height to 0 by default (fix
  [\#2](https://github.com/dreamRs/apexcharter/issues/2)).

## apexcharter 0.1.1

CRAN release: 2019-07-28

- First CRAN release: create interactive chart with the JavaScript
  ‘ApexCharts’ library. Types of graphics available : bars, columns,
  splines, lines, scatter, pie, donuts, heatmap, gauge.
