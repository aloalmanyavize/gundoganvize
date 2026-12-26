(() => {
  'use strict';
  const applyFallback = (img) => {
    const fallback = img.dataset.fallbackSrc;
    if (!fallback || img.dataset.fallbackApplied === '1') return;
    img.dataset.fallbackApplied = '1';
    img.src = fallback;
  };

  document.querySelectorAll('img[data-fallback-src]').forEach((img) => {
    if (img.complete && img.naturalWidth === 0) applyFallback(img);
  });

  document.addEventListener('error', (event) => {
    const img = event.target;
    if (!(img instanceof HTMLImageElement)) return;
    applyFallback(img);
  }, true);
})();
