"""Đo vùng cuộn của ba màn hình khi fixture chỉ còn tài sản lịch sử."""
import os
import sys
from playwright.sync_api import sync_playwright

port, model_id, code = sys.argv[1:]
base = f"http://localhost:{int(port)}"
with sync_playwright() as playwright:
    browser = playwright.chromium.launch(channel="msedge")
    page = browser.new_page()
    page.goto(base + "/Account/Login")
    page.locator("input[name=username i]").fill(os.environ["MEDICAL_QA_BROWSER_USER"])
    page.locator("input[name=password i]").fill(os.environ["MEDICAL_QA_BROWSER_PASSWORD"])
    page.locator("button[type=submit]").click()
    for width in (360, 1366):
        page.set_viewport_size({"width": width, "height": 850})
        for path, label in [(f"?keyword={code}", "0 thiết bị"),
                            (f"/Details/{model_id}", "(0 thiết bị)"),
                            (f"/Delete/{model_id}", "3 tài sản tham chiếu")]:
            page.goto(base + "/EquipmentModel" + path)
            assert label in page.locator("body").inner_text()
            assert page.evaluate("document.documentElement.scrollWidth <= innerWidth"), (path, width)
        print(f"PASS M2-SD-07 Index/Details/Delete {width}px")
    browser.close()
