(() => {
  const desiredTitle = "Betopia Limited • Images";

  const applyTitle = () => {
    if (document.title !== desiredTitle) {
      document.title = desiredTitle;
    }

    const titleNode = document.querySelector("title");
    if (titleNode && titleNode.textContent !== desiredTitle) {
      titleNode.textContent = desiredTitle;
    }
  };

  const observer = new MutationObserver(applyTitle);

  const start = () => {
    applyTitle();
    observer.observe(document.head, {
      childList: true,
      subtree: true,
      characterData: true,
    });
    window.setInterval(applyTitle, 1000);
  };

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", start, { once: true });
  } else {
    start();
  }
})();

