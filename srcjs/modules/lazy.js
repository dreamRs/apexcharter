// Lazy rendering: charts are drawn only when they get close to the viewport.
// A single IntersectionObserver is shared by all charts of the page, and
// charts entering the viewport at the same time are drawn one per task,
// to keep scrolling smooth.

// Distance from the viewport at which a chart starts to be drawn
var ROOT_MARGIN = "400px 0px";

var pending = new Map(); // element -> function drawing the chart
var queue = [];
var scheduled = false;
var observer = null;

function run(el) {
  var draw = pending.get(el);
  if (typeof draw === "undefined") {
    return;
  }
  pending.delete(el);
  if (observer !== null) {
    observer.unobserve(el);
  }
  draw();
}

function flush() {
  scheduled = false;
  var el = queue.shift();
  if (typeof el !== "undefined") {
    run(el);
  }
  if (queue.length > 0) {
    schedule();
  }
}

function schedule() {
  if (!scheduled) {
    scheduled = true;
    setTimeout(flush, 0);
  }
}

function getObserver() {
  if (observer === null) {
    observer = new IntersectionObserver(
      function(entries) {
        entries.forEach(function(entry) {
          if (entry.isIntersecting && queue.indexOf(entry.target) < 0) {
            queue.push(entry.target);
          }
        });
        schedule();
      },
      { rootMargin: ROOT_MARGIN }
    );
    // Draw all remaining charts before printing the page
    window.addEventListener("beforeprint", function() {
      Array.from(pending.keys()).forEach(run);
    });
  }
  return observer;
}

// Is lazy rendering available in this browser?
export function isSupported() {
  return typeof window !== "undefined" && "IntersectionObserver" in window;
}

// Call draw() when el gets close to the viewport. If el is already
// waiting, draw() replaces the previous function (e.g. new data in Shiny).
export function whenVisible(el, draw) {
  pending.set(el, draw);
  getObserver().observe(el);
}

// Stop waiting for el (if it was waiting)
export function cancel(el) {
  if (pending.delete(el) && observer !== null) {
    observer.unobserve(el);
  }
}
