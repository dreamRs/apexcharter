// From Friss tuto (https://github.com/FrissAnalytics/shinyJsTutorials/blob/master/tutorials/tutorial_03.Rmd)
export function getWidget(id) {
  var htmlWidgetsObj = HTMLWidgets.find("#" + id);
  var widgetObj;
  if (typeof htmlWidgetsObj !== "undefined" && htmlWidgetsObj !== null) {
    widgetObj = htmlWidgetsObj.getChart();
  }
  return widgetObj;
}

// Call callback(chart) once the chart with this id is drawn: charts
// rendered lazily (or not rendered yet) are drawn later, updates are
// then applied after the first rendering instead of being lost.
export function whenChartReady(id, callback) {
  var htmlWidgetsObj = HTMLWidgets.find("#" + id);
  if (typeof htmlWidgetsObj === "undefined" || htmlWidgetsObj === null) {
    return;
  }
  htmlWidgetsObj.whenReady(function(chart) {
    if (typeof chart !== "undefined" && chart !== null) {
      callback(chart);
    }
  });
}

// Add a function to an event without overriding an existing one:
// existing function (defined by user) is called first, then fn.
export function chainEvent(events, name, fn) {
  var existing = events[name];
  if (typeof existing === "function") {
    events[name] = function() {
      var result = existing.apply(this, arguments);
      fn.apply(this, arguments);
      return result;
    };
  } else {
    events[name] = fn;
  }
  return events;
}

export function isSingleSerie(options) {
  var typeLabels = ["pie", "radialBar", "donut"];
  var lab = typeLabels.indexOf(options.w.config.chart.type) > -1;
  var single = options.w.config.series.length === 1;
  return lab || single;
}

export function isDatetimeAxis(chartContext) {
  if (
    chartContext.hasOwnProperty("w") &&
    chartContext.w.hasOwnProperty("config") &&
    chartContext.w.config.hasOwnProperty("xaxis") &&
    chartContext.w.config.xaxis.hasOwnProperty("type")
  ) {
    return chartContext.w.config.xaxis.type == "datetime";
  } else {
    return false;
  }
}

// Get x value of a data point, data can be:
//  - an object: { x: ..., y: ... }
//  - an array: [x, y]
//  - a single value (x is then a category / label)
function getPointX(chartContext, val, index) {
  if (val === null || typeof val === "undefined") {
    return null;
  }
  if (Array.isArray(val)) {
    return val[0];
  }
  if (typeof val === "object") {
    return val.hasOwnProperty("x") ? val.x : null;
  }
  var labels = getLabels(chartContext);
  if (labels !== null && typeof labels[index] !== "undefined") {
    return labels[index];
  }
  return val;
}

// Get x and y values of a data point (scatter and bubble charts)
function getPointXY(val) {
  if (val === null || typeof val === "undefined") {
    return { x: null, y: null };
  }
  if (Array.isArray(val)) {
    return { x: val[0], y: val[1] };
  }
  if (typeof val === "object") {
    return { x: val.x, y: val.y };
  }
  return { x: null, y: val };
}

function getLabels(chartContext) {
  if (
    chartContext.w &&
    chartContext.w.globals &&
    Array.isArray(chartContext.w.globals.labels) &&
    chartContext.w.globals.labels.length > 0
  ) {
    return chartContext.w.globals.labels;
  }
  if (
    chartContext.opts &&
    chartContext.opts.xaxis &&
    Array.isArray(chartContext.opts.xaxis.categories)
  ) {
    return chartContext.opts.xaxis.categories;
  }
  return null;
}

export function getSelection(chartContext, selectedDataPoints, serieIndex) {
  var typeLabels = ["pie", "radialBar", "donut"];
  var typeXY = ["scatter", "bubble"];
  var type = chartContext.opts.chart.type;
  var points = selectedDataPoints[serieIndex];
  if (typeof points === "undefined" || points === null) {
    return null;
  }
  var selected;
  if (typeLabels.indexOf(type) > -1) {
    var labels = chartContext.opts.labels;
    selected = points.map(function(index) {
      return labels[index];
    });
  } else {
    var data = chartContext.opts.series[serieIndex].data;
    if (typeXY.indexOf(type) > -1) {
      var xy = points.map(function(index) {
        return getPointXY(data[index]);
      });
      selected = {
        x: xy.map(function(obj) {
          return obj.x;
        }),
        y: xy.map(function(obj) {
          return obj.y;
        })
      };
    } else {
      selected = points.map(function(index) {
        return getPointX(chartContext, data[index], index);
      });
    }
  }
  if (typeof selected == "undefined") {
    selected = null;
  }
  return selected;
}

export function getYaxis(axis) {
  var yzoom = { min: null, max: null };
  if (typeof axis.yaxis !== "undefined" && axis.yaxis !== null) {
    var y_axis;
    if (axis.yaxis.hasOwnProperty("min")) {
      y_axis = axis.yaxis;
    } else {
      y_axis = axis.yaxis[0];
    }
    if (typeof y_axis === "undefined" || y_axis === null) {
      return yzoom;
    }
    if (y_axis.hasOwnProperty("min") && typeof y_axis.min !== "undefined") {
      yzoom.min = y_axis.min;
    }
    if (y_axis.hasOwnProperty("max") && typeof y_axis.max !== "undefined") {
      yzoom.max = y_axis.max;
    }
  }
  return yzoom;
}

export function getXaxis(axis) {
  var xzoom = { min: null, max: null };
  if (typeof axis.xaxis !== "undefined" && axis.xaxis !== null) {
    var x_axis = axis.xaxis;
    if (x_axis.hasOwnProperty("min") && typeof x_axis.min !== "undefined") {
      xzoom.min = x_axis.min;
    }
    if (x_axis.hasOwnProperty("max") && typeof x_axis.max !== "undefined") {
      xzoom.max = x_axis.max;
    }
  }
  return xzoom;
}

// Delay before exporting chart: wait for animations to end
function exportDelay(chart) {
  try {
    var animations = chart.w.config.chart.animations;
    if (animations && animations.enabled === false) {
      return 0;
    }
    var speed = animations && typeof animations.speed === "number" ? animations.speed : 800;
    return speed + 200;
  } catch (e) {
    return 1000;
  }
}

export function exportChart(x, chart) {
  if (x.hasOwnProperty("shinyEvents") && HTMLWidgets.shinyMode) {
    if (x.shinyEvents.hasOwnProperty("export")) {
      setTimeout(function() {
        chart.dataURI().then(function(imgURI) {
          Shiny.setInputValue(x.shinyEvents.export.inputId, imgURI);
        });
      }, exportDelay(chart));
    }
  }
}
