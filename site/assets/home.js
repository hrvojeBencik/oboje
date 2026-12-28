// Homepage and feature pages: highlight the store for this phone, and the "send to your partner" button.
(function () {
  var ua = navigator.userAgent || "";
  var os = /iPhone|iPad|iPod/.test(ua) || (/Macintosh/.test(ua) && navigator.maxTouchPoints > 1)
    ? "ios" : /Android/.test(ua) ? "android" : "";

  document.querySelectorAll("[data-stores]").forEach(function (box) {
    var mine = os && box.querySelector('[data-os="' + os + '"]');
    var first = mine || box.querySelector('[data-os="ios"]');
    first.classList.add("primary");
    if (mine) box.insertBefore(mine, box.firstChild);
  });

  document.querySelectorAll("[data-share]").forEach(function (btn) {
    var label = btn.textContent;
    btn.addEventListener("click", function () {
      var url = btn.dataset.shareUrl;
      var data = { title: btn.dataset.shareTitle, text: btn.dataset.shareText, url: url };
      if (navigator.share) {
        navigator.share(data).catch(function () {});
        return;
      }
      var done = function () {
        btn.textContent = btn.dataset.shareDone;
        setTimeout(function () { btn.textContent = label; }, 2200);
      };
      if (navigator.clipboard) navigator.clipboard.writeText(data.text + " " + url).then(done, function () {});
    });
  });
})();
