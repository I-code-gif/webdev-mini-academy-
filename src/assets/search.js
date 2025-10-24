// Simple client-side search + tag filter
document.addEventListener("DOMContentLoaded", function() {
  const input = document.getElementById("search");
  const tag = document.getElementById("tagFilter");
  const list = document.getElementById("courses");

  if (!input || !list) return;

  function filter() {
    const q = (input.value || "").trim().toLowerCase();
    const t = (tag.value || "").toLowerCase();

    const items = document.querySelectorAll(".course-item");
    items.forEach(item => {
      const title = item.getAttribute("data-title") || "";
      const tags = (item.getAttribute("data-tags") || "").toLowerCase();

      const matchesQuery = q === "" || title.includes(q) || tags.includes(q);
      const matchesTag = t === "" || tags.split(" ").includes(t);

      if (matchesQuery && matchesTag) {
        item.style.display = "";
      } else {
        item.style.display = "none";
      }
    });
  }

  input.addEventListener("input", filter);
  tag.addEventListener("change", filter);
});