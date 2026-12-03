using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Mvc;
using MedicalEquipmentManagement.Filters;
using MedicalEquipmentManagement.ViewModels;

namespace MedicalEquipmentManagement.Controllers
{
    /// <summary>Cổng trải nghiệm cửa hàng. Mọi giá và thông số đến từ danh mục mẫu, chỉ số lượng giỏ được giữ trong phiên.</summary>
    public class StoreController : Controller
    {
        private const string CartKey = "StorePreview.Cart";
        private static readonly StoreCatalog Catalog = StoreCatalog.Load();

        protected override void OnActionExecuting(ActionExecutingContext context)
        {
            base.OnActionExecuting(context);
            ViewBag.StoreCategories = Catalog.Categories;
            ViewBag.CartCount = ReadCart().Values.Sum();
        }

        public ActionResult Index() => View(Catalog);

        public ActionResult Products(string q, string category, string brand, string price, string stock, string sort, int page = 1)
        {
            var items = Catalog.Products.AsEnumerable();
            if (!string.IsNullOrWhiteSpace(q))
                items = items.Where(p => (p.Name + " " + p.Sku + " " + p.Brand).IndexOf(q.Trim(), StringComparison.OrdinalIgnoreCase) >= 0);
            if (!string.IsNullOrEmpty(category)) items = items.Where(p => p.CategoryId == category);
            if (!string.IsNullOrEmpty(brand)) items = items.Where(p => p.Brand == brand);
            switch (price)
            {
                case "low": items = items.Where(p => !p.IsQuoteOnly && p.Price < 2000000); break;
                case "mid": items = items.Where(p => !p.IsQuoteOnly && p.Price >= 2000000 && p.Price <= 10000000); break;
                case "high": items = items.Where(p => !p.IsQuoteOnly && p.Price > 10000000); break;
                case "quote": items = items.Where(p => p.IsQuoteOnly); break;
            }
            if (stock == "yes" || stock == "no") items = items.Where(p => p.InStock == (stock == "yes"));
            switch (sort)
            {
                case "price": items = items.OrderBy(p => p.IsQuoteOnly).ThenBy(p => p.Price); break;
                case "price-desc": items = items.OrderBy(p => p.IsQuoteOnly).ThenByDescending(p => p.Price); break;
                case "name": items = items.OrderBy(p => p.Name); break;
                case "name-desc": items = items.OrderByDescending(p => p.Name); break;
                default: items = items.OrderByDescending(p => p.Featured); break;
            }
            var result = items.ToList();
            int pages = Math.Max(1, (result.Count + 5) / 6);
            page = Math.Max(1, Math.Min(page, pages));
            ViewBag.Brands = Catalog.Products.Select(p => p.Brand).Distinct().OrderBy(b => b).ToArray();
            return View(new StoreListing { Count = result.Count, Page = page, Pages = pages, Items = result.Skip((page - 1) * 6).Take(6).ToList() });
        }

        public ActionResult Product(string id)
        {
            var product = Catalog.Products.FirstOrDefault(p => p.Id == id);
            if (product == null) return HttpNotFound();
            ViewBag.Related = Catalog.Products.Where(p => p.Id != id && p.CategoryId == product.CategoryId).ToArray();
            return View(product);
        }

        private Dictionary<string, int> ReadCart() =>
            Session[CartKey] as Dictionary<string, int> ?? new Dictionary<string, int>();

        private List<StoreCartLine> CartLines()
        {
            var cart = ReadCart();
            return Catalog.Products.Where(p => cart.ContainsKey(p.Id))
                .Select(p => new StoreCartLine { Product = p, Quantity = cart[p.Id] }).ToList();
        }

        public ActionResult Cart() => View(CartLines());

        /// <summary>Thay đổi số lượng trong giỏ của phiên hiện tại. Chỉ nhận mã thuộc danh mục mẫu và số lượng hợp lệ.</summary>
        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult UpdateCart(string id, int quantity, string command)
        {
            var product = Catalog.Products.FirstOrDefault(p => p.Id == id && p.InStock && !p.IsQuoteOnly);
            if (product == null || !ModelState.IsValid || quantity < 0 || quantity > 99)
                return new HttpStatusCodeResult(400);
            var cart = ReadCart();
            if (command == "add" && quantity > 0)
            {
                int previous;
                cart.TryGetValue(id, out previous);
                cart[id] = Math.Min(99, previous + quantity);
            }
            else if (command == "set" && quantity > 0) cart[id] = quantity;
            else if (command == "remove") cart.Remove(id);
            else return new HttpStatusCodeResult(400);
            Session[CartKey] = cart;
            return RedirectToAction("Cart");
        }

        public ActionResult Checkout() => View(CartLines());

        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult ConfirmPreview()
        {
            if (!ReadCart().Any()) return RedirectToAction("Cart");
            Session.Remove(CartKey);
            TempData["StoreNotice"] = "Đã hoàn tất đặt hàng thử. Không phát sinh thanh toán hoặc giao hàng.";
            return RedirectToAction("Orders");
        }

        public ActionResult Quote(string id)
        {
            ViewBag.SelectedProduct = id;
            return View(Catalog.Products);
        }

        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult PreviewQuote(string id, int quantity)
        {
            if (!ModelState.IsValid || quantity < 1 || quantity > 99 || !Catalog.Products.Any(p => p.Id == id))
                return new HttpStatusCodeResult(400);
            TempData["StoreNotice"] = "Đã xem thử yêu cầu báo giá cho " + quantity + " thiết bị. Yêu cầu chỉ hiển thị trong bản demo.";
            return RedirectToAction("Quote", new { id });
        }

        // Trang tài khoản khách là mẫu chỉ đọc, không nhận thông tin cá nhân hay thông tin xác thực.
        public ActionResult Login() => View("Account");
        public ActionResult Register() => View("Account");
        [ActionName("Profile")]
        public ActionResult CustomerProfile() => View("Account");
        public ActionResult Orders() => View("Account");
        public ActionResult About() => View("Info");
        public ActionResult Contact() => View("Info");
        public ActionResult Service() => View("Info");

        [CustomAuthorize(Roles = "ADMIN")]
        public ActionResult Sales() => View(Catalog.Products);
    }
}
