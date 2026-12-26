import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { runInNewContext } from "node:vm";
import test from "node:test";

const source = readFileSync(new URL("../assets/gv-img-fallback.js", import.meta.url), "utf8");

function runFallback(images) {
  const listeners = new Map();
  class MockImage {}
  const document = {
    querySelectorAll: () => images,
    addEventListener: (type, listener) => listeners.set(type, listener),
  };
  runInNewContext(source, { document, HTMLImageElement: MockImage });
  return { listeners, MockImage };
}

function image({ fallback = "/fallback.svg", complete = false, naturalWidth = 0 } = {}) {
  return Object.assign(
    Object.create(null, {
      src: { set(value) { this.currentSrc = value; } },
    }),
    { dataset: { fallbackSrc: fallback }, complete, naturalWidth, currentSrc: "/broken.jpg" },
  );
}

test("repairs images that failed before the deferred script ran", () => {
  const failed = image({ complete: true });
  runFallback([failed]);
  assert.equal(failed.currentSrc, "/fallback.svg");
  assert.equal(failed.dataset.fallbackApplied, "1");
});

test("repairs later image errors once and ignores non-image targets", () => {
  const pending = image();
  const { listeners, MockImage } = runFallback([pending]);
  Object.setPrototypeOf(pending, MockImage.prototype);
  const onError = listeners.get("error");

  onError({ target: {} });
  onError({ target: pending });
  onError({ target: pending });

  assert.equal(pending.currentSrc, "/fallback.svg");
  assert.equal(pending.dataset.fallbackApplied, "1");
});
