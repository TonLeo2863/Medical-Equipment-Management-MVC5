"""Đối chiếu giao diện với bản xuất SQL của danh mục đang bán trên StoreDev."""
import json
import os
import sys
from pathlib import Path
from urllib.parse import urlencode

from playwright.sync_api import sync_playwright


def check(condition, label):
    if not condition:
        raise AssertionError(label)
    print("PASS", label, flush=True)


port, sql_file, image_dir = sys.argv[1:]
base = f"http://localhost:{int(port)}"
products = json.loads(Path(sql_file).read_text(encoding="utf-8-sig"))
by_sku = {p["Sku"]: p for p in products}
groups = sorted({p["Category"] for p in products})
directory = Path(image_dir)
directory.mkdir(parents=True, exist_ok=True)


def listing(page, **query):
    page.goto(base + "/Store/Products?" + urlencode(query))
    cards = page.locator("article .med-store-card-meta")
    return [label.split(" · ")[-1] for label in cards.all_text_contents()]


def fits(page):
    return page.evaluate("document.documentElement.scrollWidth <= innerWidth")


with sync_playwright() as playwright:
    browser = playwright.chromium.launch(channel="msedge")
    page = browser.new_page(viewport={"width": 1366, "height": 900})
    page.set_default_navigation_timeout(90000)
    for width in (1366, 360):
        page.set_viewport_size({"width": width, "height": 900})
        page.goto(base + "/Store")
        grid = page.locator("#medHomeCategoryGrid")
        check(sorted(grid.locator("strong").all_text_contents()) == groups and len(groups) == 8, f"Trang chủ đủ tám nhóm {width}px")
        check(page.locator(".med-store-stat-num").all_text_contents() == [str(len(products)), str(len(groups))], "Tổng sản phẩm và danh mục khớp SQL")
        for card in grid.locator("a").all():
            group = card.locator("strong").inner_text()
            assert card.locator("small").inner_text() == f"{sum(p['Category'] == group for p in products)} sản phẩm"
        featured = page.locator(".med-store-section-alt .med-store-card-meta").all_text_contents()
        picks = [by_sku[label.split(" · ")[-1]] for label in featured]
        check(len({p["Category"] for p in picks}) == 4 and all(p["Available"] and not p["IsQuoteOnly"] for p in picks), "Bốn sản phẩm nổi bật còn hàng, thuộc bốn nhóm")
        check(fits(page), f"Trang chủ vừa khung {width}px")
        page.screenshot(path=directory / f"home-{width}.png")
        if width == 360:
            page.locator("#storeToggle").click()
        else:
            check(page.locator("#storeMenu > li").evaluate_all("els => new Set(els.map(el => Math.round(el.getBoundingClientRect().top))).size === 1"), "Navbar desktop trên một hàng")
        page.locator("#storeMenu summary").click()
        links = page.locator("#storeMenu details a")
        check(sorted(links.all_text_contents()) == groups and links.last.is_visible() and fits(page), f"Menu mở được cả tám nhóm {width}px")
        links.last.click()
        check(page.locator("#category").input_value() in groups, "Menu điều hướng sang danh mục")
        for group in groups:
            skus = listing(page, category=group)
            expected = {p["Sku"] for p in products if p["Category"] == group}
            check(set(skus) == expected and fits(page), f"Danh mục {group} {width}px")
            if group == by_sku["DEMO-TD01"]["Category"]:
                if width == 360:
                    page.locator(".med-store-card").first.evaluate("el => el.scrollIntoView({block:'start'})")
                page.screenshot(path=directory / f"category-{width}.png")
            link = page.locator(".med-store-card-title a").first
            name = link.inner_text()
            link.click()
            assert page.locator("h1").inner_text() == name and fits(page)
            assert page.locator(".med-store-gallery-main img").evaluate("img => img.complete && img.naturalWidth > 0")
        listing(page, q="DEMO-TD01")
        page.locator(".med-store-card-title a").click()
        page.screenshot(path=directory / f"detail-{width}.png")
    check(listing(page, q="demo-cd02") == ["DEMO-CD02"], "Tìm SKU không phân biệt chữ hoa")
    check(listing(page, q="ống nghe") == ["DEMO-CD02"], "Tìm tên tiếng Việt")
    for query, predicate in [
        ({"brand": "Hòa An Demo", "stock": "yes"}, lambda p: p["Brand"] == "Hòa An Demo" and p["Available"] > 0),
        ({"stock": "no"}, lambda p: p["Available"] == 0),
        ({"price": "low"}, lambda p: not p["IsQuoteOnly"] and p["Price"] < 2000000),
        ({"price": "mid"}, lambda p: 2000000 <= p["Price"] <= 10000000),
        ({"price": "high"}, lambda p: p["Price"] > 10000000),
        ({"price": "quote"}, lambda p: p["IsQuoteOnly"]),
        ({}, lambda p: True),
    ]:
        skus = listing(page, **query)
        for link in page.get_by_role("navigation", name="Phân trang sản phẩm").locator("a").all()[1:]:
            link.click()
            skus += [s.split(" · ")[-1] for s in page.locator(".med-store-card-meta").all_text_contents()]
        check(sorted(skus) == sorted(p["Sku"] for p in products if predicate(p)), f"Lọc và phân trang {query or 'toàn bộ'}")
    for sort in ("price", "price-desc", "name", "name-desc"):
        skus = listing(page, category=by_sku["DEMO-PB01"]["Category"], sort=sort)
        values = [by_sku[s]["Price" if sort.startswith("price") else "Name"] for s in skus]
        expected = sorted(values) if sort.startswith("price") else page.evaluate("v => v.slice().sort((a,b) => a.localeCompare(b,'vi'))", values)
        check(values == (expected[::-1] if sort.endswith("desc") else expected), f"Sắp xếp {sort}")
    for sku in ("MED-001", "DEMO-PB04", "DEMO-CD05"):
        assert listing(page, q=sku) == [sku]
        page.locator(".med-store-card-title a").click()
        item = by_sku[sku]
        can_add = item["Available"] > 0 and not item["IsQuoteOnly"]
        check(page.locator(".med-store-detail-grid button[value=add]").count() == int(can_add), f"Nút mua đúng trạng thái {sku}")
        label = "Liên hệ báo giá" if item["IsQuoteOnly"] else f"{int(item['Price']):,} ₫".replace(",", ".")
        check(page.locator(".med-store-detail-grid .med-store-card-price").inner_text() == label, f"Giá hiển thị {sku}")
        if item["IsQuoteOnly"]:
            assert page.get_by_role("link", name="Yêu cầu báo giá", exact=True).get_attribute("href").endswith(str(item["ProductId"]))
    page.goto(base + "/Account/Login")
    page.locator("input[name=username i]").fill(os.environ["MEDICAL_CATALOG_QA_USER"])
    page.locator("input[name=password i]").fill(os.environ["MEDICAL_CATALOG_QA_PASSWORD"])
    page.locator("button[type=submit]").click()
    for width in (1366, 360):
        page.set_viewport_size({"width": width, "height": 900})
        page.goto(base + "/Store/Sales")
        heading = page.get_by_role("heading", name=f"Kho bán · {len(products)} sản phẩm", exact=True)
        table = heading.locator("xpath=following-sibling::div[contains(@class,'table-card')][1]")
        check(table.locator("tbody tr").count() == len(products) and fits(page), f"Kho bán hiển thị đủ SKU {width}px")
        heading.evaluate("el => el.scrollIntoView({block:'start'})")
        rect = heading.bounding_box()
        page.screenshot(path=directory / f"sales-{width}.png", clip={"x": rect["x"], "y": max(0, rect["y"]), "width": min(rect["width"], width-rect["x"]), "height": 650})
    browser.close()
