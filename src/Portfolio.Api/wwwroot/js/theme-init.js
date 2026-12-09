// <head> içinde senkron çalışır: sayfa bir an yanlış temada görünmesin diye
// kaydedilmiş seçimi ya da sistem temasını ilk boyamadan önce uygular.
(function () {
  var theme = null;
  try {
    theme = localStorage.getItem('theme');
  } catch (e) {
    // depolama kapalıysa sistem temasına düş
  }

  if (theme !== 'light' && theme !== 'dark') {
    theme = window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
  }

  document.documentElement.setAttribute('data-theme', theme);
})();
