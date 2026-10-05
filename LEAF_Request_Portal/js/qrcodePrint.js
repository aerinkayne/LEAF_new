(function () {
  window.addEventListener("load", function () {
    window.setTimeout(function () {
      var container = document.getElementById("qrcode-js");
      if (container === null || typeof QRCode === "undefined") {
        return;
      }

      container.replaceChildren();
      new QRCode(container, {
        text: window.location.href,
        width: 256,
        height: 256,
        colorDark: "#000000",
        colorLight: "#ffffff",
        correctLevel: QRCode.CorrectLevel.H
      });
    }, 0);
  });
})();