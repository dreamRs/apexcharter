import "widgets";
import ApexCharts from "apexcharts/full";
//import ApexCharts from "apexcharts";
import "apexcharts/features/renderer-canvas";
//import "apexcharts/features/streamgraph";
import {format, formatLocale} from "d3-format";
import * as utils from "../modules/utils";
import * as lazy from "../modules/lazy";
import "../css/apexcharter.css";

//window['d3.format'] = format;
//window['d3.formatLocale'] = formatLocale;
// add in webpackconfig: output.libraryTarget: 'window'
export { ApexCharts, format , formatLocale };


HTMLWidgets.widget({
  name: "apexcharter",

  type: "output",

  factory: function(el, width, height) {
    var axOpts;
    var apexchart = null;
    // functions waiting for the chart to be drawn (e.g. updates from a proxy)
    var onReady = [];

    var widget = {
      renderValue: function(x) {
        // Lazy rendering: draw the chart only when it gets close to the viewport
        if (apexchart === null && x.lazy === true && lazy.isSupported()) {
          lazy.whenVisible(el, function() {
            widget.draw(x);
          });
          return;
        }
        lazy.cancel(el);
        widget.draw(x);
      },

      // Draw the chart, or update it if it already exists
      draw: function(x) {
        // Global options
        axOpts = x.ax_opts;

        if (x.sparkbox) {
          el.style.background = x.sparkbox.background;
          el.classList.add("apexcharter-spark-box");
        }

        // Sizing
        if (typeof axOpts.chart === "undefined") {
          axOpts.chart = {};
        }
        axOpts.chart.width = el.clientWidth;
        axOpts.chart.height = el.clientHeight;
        if (!axOpts.chart.hasOwnProperty("id")) {
          axOpts.chart.id = el.id;
        }
        if (!axOpts.chart.hasOwnProperty("parentHeightOffset")) {
          axOpts.chart.parentHeightOffset = 0;
        }

        // Events: functions defined by the package are chained with
        // the ones defined by the user (called first), not replacing them
        if (!axOpts.chart.hasOwnProperty("events")) {
          axOpts.chart.events = {};
        }
        var events = axOpts.chart.events;

        // remove min-height of container once chart is drawn
        var resetMinHeight = function(chartContext, config) {
          el.style.minHeight = 0;
        };
        utils.chainEvent(events, "mounted", resetMinHeight);
        utils.chainEvent(events, "updated", resetMinHeight);

        if (x.hasOwnProperty("shinyEvents") && HTMLWidgets.shinyMode) {
          if (x.shinyEvents.hasOwnProperty("click")) {
            utils.chainEvent(events, "dataPointSelection", function(
              event,
              chartContext,
              opts
            ) {
              var inputId = x.shinyEvents.click.inputId + ":apex_click";
              var nonEmpty = opts.selectedDataPoints.filter(function(el) {
                return el !== null && typeof el !== "undefined" && el.length > 0;
              });
              if (nonEmpty.length > 0) {
                var select = {};
                for (var i = 0; i < opts.selectedDataPoints.length; i++) {
                  if (
                    typeof opts.selectedDataPoints[i] === "undefined" ||
                    opts.selectedDataPoints[i] === null
                  ) {
                    continue;
                  }
                  var selection = utils.getSelection(
                    chartContext,
                    opts.selectedDataPoints,
                    i
                  );
                  if (selection !== null) {
                    if (opts.w.config.series[i].hasOwnProperty("name")) {
                      var name = opts.w.config.series[i].name;
                      select[name] = selection;
                    } else {
                      select[i] = selection;
                    }
                  }
                }
                if (utils.isSingleSerie(opts)) {
                  select = select[Object.keys(select)[0]];
                }
                Shiny.setInputValue(inputId, {
                  value: select,
                  datetime: utils.isDatetimeAxis(chartContext)
                });
              } else {
                Shiny.setInputValue(inputId, null);
              }
            });
          }
          if (x.shinyEvents.hasOwnProperty("zoomed")) {
            // second argument is an object: { xaxis, yaxis }
            utils.chainEvent(events, "zoomed", function(chartContext, axes) {
              var id = x.shinyEvents.zoomed.inputId;
              if (utils.isDatetimeAxis(chartContext)) {
                id = id + ":apex_datetime";
              }
              Shiny.setInputValue(id, {
                x: utils.getXaxis(axes),
                y: utils.getYaxis(axes)
              });
            });
          }
          if (x.shinyEvents.hasOwnProperty("selection")) {
            // second argument is an object: { xaxis, yaxis }
            utils.chainEvent(events, "selection", function(chartContext, axes) {
              var id = x.shinyEvents.selection.inputId;
              if (utils.isDatetimeAxis(chartContext)) {
                id = id + ":apex_datetime";
              }
              var selectionValue;
              if (x.shinyEvents.selection.type === "x") {
                selectionValue = { x: axes.xaxis };
              } else if (x.shinyEvents.selection.type === "xy") {
                selectionValue = { x: axes.xaxis, y: utils.getYaxis(axes) };
              } else if (x.shinyEvents.selection.type === "y") {
                selectionValue = { y: utils.getYaxis(axes) };
              }
              Shiny.setInputValue(id, selectionValue);
            });
          }
        }

        // Generate or update chart
        if (apexchart === null) {
          apexchart = new ApexCharts(el, axOpts);
          apexchart.render().then(function() {
            utils.exportChart(x, apexchart);
            var callbacks = onReady;
            onReady = [];
            callbacks.forEach(function(fn) {
              fn(apexchart);
            });
          });
        } else {
          if (x.auto_update) {
            var chart = apexchart;
            var updated;
            if (x.auto_update.update_options) {
              // shallow copies: don't modify axOpts
              var options = Object.assign({}, axOpts);
              options.chart = Object.assign({}, axOpts.chart);
              delete options.series;
              delete options.chart.width;
              delete options.chart.height;
              updated = chart.updateOptions(
                options,
                x.auto_update.options_redrawPaths,
                x.auto_update.options_animate,
                x.auto_update.update_synced_charts
              );
            } else {
              updated = Promise.resolve();
            }
            // update series once options have been updated
            Promise.resolve(updated)
              .then(function() {
                return chart.updateSeries(
                  axOpts.series,
                  x.auto_update.series_animate
                );
              })
              .then(function() {
                utils.exportChart(x, chart);
              });
          } else {
            apexchart.destroy();
            apexchart = new ApexCharts(el, axOpts);
            apexchart.render().then(function() {
              utils.exportChart(x, apexchart);
            });
          }
        }
      },

      getChart: function() {
        return apexchart;
      },

      // Call fn(chart) once the chart is drawn (now if it already is)
      whenReady: function(fn) {
        if (apexchart !== null) {
          fn(apexchart);
        } else {
          onReady.push(fn);
        }
      },

      resize: function(width, height) {
        if (apexchart === null) {
          return;
        }
        apexchart.updateOptions({
          chart: {
            width: width,
            height: height
          }
        });
      }
    };
    return widget;
  }
});


if (HTMLWidgets.shinyMode) {
  // update serie
  Shiny.addCustomMessageHandler("update-apexchart-series", function(obj) {
    utils.whenChartReady(obj.id, function(chart) {
      var series = obj.data.series;
      if (typeof series === "undefined") {
        // previous message format: data for a single serie
        series = [{ data: obj.data.newSeries }];
      }
      chart.updateSeries(series, obj.data.animate);
    });
  });

  // update options
  Shiny.addCustomMessageHandler("update-apexchart-options", function(obj) {
    utils.whenChartReady(obj.id, function(chart) {
      var options = obj.data.options;
      var evals = obj.data.evals;
      if (!(evals instanceof Array)) evals = [evals];
      for (var k = 0; evals && k < evals.length; k++) {
          window.HTMLWidgets.evaluateStringMember(options, evals[k]);
      }
      chart.updateOptions(options);
    });
  });

  // toggle series
  Shiny.addCustomMessageHandler("update-apexchart-toggle-series", function(obj) {
    utils.whenChartReady(obj.id, function(chart) {
      var seriesName = obj.data.seriesName;
      for(var i = 0; i < seriesName.length; i++) {
        chart.toggleSeries(seriesName[i]);
      }
    });
  });
}
