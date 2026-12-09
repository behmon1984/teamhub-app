// Removes the brand splash (index.html #splash) once Flutter paints its first frame.
// Kept as an external file so a strict Content-Security-Policy (no inline scripts) still allows it.
window.addEventListener('flutter-first-frame', function () {
  var el = document.getElementById('splash');
  if (!el) return;
  el.style.opacity = '0';
  setTimeout(function () { el.remove(); }, 300);
});
