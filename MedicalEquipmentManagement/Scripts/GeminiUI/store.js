// Chỉ điều khiển menu cửa hàng. Form giỏ và bộ lọc được xử lý bởi MVC5.
(function () {
    const toggle = document.getElementById("storeToggle");
    const menu = document.getElementById("storeMenu");
    const nav = menu.closest("nav");
    const categories = menu.querySelector("details");
    nav.classList.add("has-toggle");

    function setMenu(open) {
        menu.classList.toggle("is-open", open);
        toggle.setAttribute("aria-expanded", String(open));
    }
    toggle.addEventListener("click", function () {
        setMenu(toggle.getAttribute("aria-expanded") !== "true");
    });
    nav.addEventListener("keydown", function (event) {
        if (event.key === "Escape" && categories && categories.open) {
            categories.open = false;
            categories.querySelector("summary").focus();
        } else if (event.key === "Escape" && toggle.getAttribute("aria-expanded") === "true") {
            setMenu(false);
            toggle.focus();
        }
    });
    document.addEventListener("click", function (event) {
        if (categories && !categories.contains(event.target)) categories.open = false;
        if (!nav.contains(event.target)) setMenu(false);
    });
}());
