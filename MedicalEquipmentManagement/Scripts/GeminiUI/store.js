// Chỉ điều khiển menu cửa hàng. Form giỏ và bộ lọc được xử lý bởi MVC5.
(function () {
    const toggle = document.getElementById("storeToggle");
    const menu = document.getElementById("storeMenu");
    const nav = menu.closest("nav");
    nav.classList.add("has-toggle");

    function setMenu(open) {
        menu.classList.toggle("is-open", open);
        toggle.setAttribute("aria-expanded", String(open));
    }
    toggle.addEventListener("click", function () {
        setMenu(toggle.getAttribute("aria-expanded") !== "true");
    });
    nav.addEventListener("keydown", function (event) {
        if (event.key === "Escape" && toggle.getAttribute("aria-expanded") === "true") {
            setMenu(false);
            toggle.focus();
        }
    });
    document.addEventListener("click", function (event) {
        if (!nav.contains(event.target)) setMenu(false);
    });
}());
