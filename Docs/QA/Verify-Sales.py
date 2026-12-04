"""Kiểm tra và chụp giao diện với đơn hàng, địa chỉ và sản phẩm fixture."""
import os
import sys
from pathlib import Path
from playwright.sync_api import sync_playwright

port, order_id, product_id, checkout_product = map(int, sys.argv[1:])
base = f"http://localhost:{port}/Store"
directory = Path(os.environ["MEDICAL_QA_STORE_SCREENSHOTS"])
directory.mkdir(parents=True, exist_ok=True)
with sync_playwright() as playwright:
    browser = playwright.chromium.launch(channel="msedge")
    page = browser.new_page()
    page.goto(base + "/Login")
    page.locator("[name=Email]").fill(os.environ["MEDICAL_QA_BROWSER_USER"])
    page.locator("[name=Password]").fill(os.environ["MEDICAL_QA_BROWSER_PASSWORD"])
    page.locator("main form button").click()
    page.goto(base + f"/Product/{checkout_product}")
    page.get_by_role("button", name="Thêm vào giỏ hàng").click()
    assert page.locator(".store-cart-row").count() == 1
    for width in (360, 390, 768, 1024, 1280, 1366, 1920):
        page.set_viewport_size({"width": width, "height": 850})
        for name, path, label in [
            ("order", f"/Order/{order_id}", "Hoàn tất"),
            ("product", f"/Product/{product_id}", "Thiết bị QA"),
            ("profile", "/Profile", "Địa chỉ giao hàng"),
            ("updates", "/Orders", "Thông báo mới"),
            ("cart", "/Cart", "Tạm tính"),
            ("checkout", "/Checkout", "Xác nhận đặt hàng"),
            ("quote", "/Quote", "Gửi yêu cầu"),
        ]:
            page.goto(base + path)
            assert label in page.locator("main").inner_text()
            assert page.evaluate("document.documentElement.scrollWidth <= innerWidth"), (path, width)
            if width in (360, 1366) and name in ("order", "product", "checkout"):
                page.screenshot(path=str(directory / f"{name}-{width}.png"))
        print(f"PASS M5 Edge order/product/profile/updates/cart/checkout/quote {width}px")
    page.goto(base + "/Cart")
    page.get_by_role("link", name="Đặt hàng", exact=True).click()
    page.get_by_role("button", name="Xác nhận đặt hàng").click()
    placed = int(page.url.rsplit("/", 1)[-1])
    assert "Chờ xác nhận" in page.locator("main h2").first.inner_text()
    manager = browser.new_page()
    manager.goto(f"http://localhost:{port}/Account/Login")
    manager.locator("input[name=username i]").fill(os.environ["MEDICAL_QA_SALES_MANAGER"])
    manager.locator("input[name=password i]").fill(os.environ["MEDICAL_QA_BROWSER_PASSWORD"])
    manager.locator("button[type=submit]").click()
    for width in (360, 1366):
        manager.set_viewport_size({"width": width, "height": 850})
        manager.goto(base + f"/ManageOrder/{order_id}")
        assert "Hoàn tất" in manager.locator("main").inner_text()
        assert manager.evaluate("document.documentElement.scrollWidth <= innerWidth")
        manager.screenshot(path=str(directory / f"manage-order-{width}.png"))
        print(f"PASS M5 Edge manage-order {width}px")
    manager.goto(base + "/Sales")
    manager.get_by_role("link", name=f"DH{placed}", exact=True).click()
    manager.get_by_role("button", name="Duyệt đơn").click()
    manager.locator("select[name=assignTo]").select_option(label=os.environ["MEDICAL_QA_SALES_STAFF"])
    manager.get_by_role("button", name="Phân công").click()
    staff = browser.new_page()
    staff.goto(f"http://localhost:{port}/Account/Login")
    staff.locator("input[name=username i]").fill(os.environ["MEDICAL_QA_SALES_STAFF"])
    staff.locator("input[name=password i]").fill(os.environ["MEDICAL_QA_BROWSER_PASSWORD"])
    staff.locator("button[type=submit]").click()
    staff.goto(base + "/Sales")
    staff.get_by_role("link", name=f"DH{placed}", exact=True).click()
    for command in ("Bắt đầu chuẩn bị", "Xuất kho giao hàng", "Hoàn tất"):
        staff.get_by_role("button", name=command, exact=True).click()
    page.goto(base + f"/Order/{placed}")
    assert page.locator("main h2").first.inner_text() == "Hoàn tất"
    print("PASS M5 Edge khách đặt đơn, quản lý duyệt và giao STAFF, STAFF xuất kho và hoàn tất, khách nhận trạng thái")
    browser.close()
