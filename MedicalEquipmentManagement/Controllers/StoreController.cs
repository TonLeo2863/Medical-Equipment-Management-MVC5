using System;
using System.Linq;
using System.Web.Mvc;
using MedicalEquipmentManagement.Data;
using MedicalEquipmentManagement.Helpers;
using MedicalEquipmentManagement.ViewModels;

namespace MedicalEquipmentManagement.Controllers
{
    /// <summary>Cửa hàng dùng dữ liệu SQL, xác nhận khách và tải thông tin điều hướng trong phạm vi request.</summary>
    public partial class StoreController : Controller
    {
        private readonly SalesContext db = new SalesContext();
        private StoreCatalog catalog;
        private StoreCatalog Catalog => catalog ?? (catalog = ReadCatalog(false));

        private StoreCatalog ReadCatalog(bool includeInactive)
        {
            var rows = (from p in db.StoreProducts join s in db.SalesInventory on p.ProductId equals s.ProductId
                        where includeInactive || p.IsActive orderby p.Name, p.ProductId
                        select new { Product = p, Available = s.OnHand - s.Reserved }).ToList();
            var products = rows.Select(row => new StoreProduct { Id = row.Product.ProductId.ToString(),
                Sku = row.Product.Sku, Name = row.Product.Name, Brand = row.Product.Brand, CategoryId = row.Product.Category,
                ShortDesc = row.Product.Description, ImageKey = row.Product.ImageKey, Price = row.Product.Price,
                IsQuoteOnly = row.Product.IsQuoteOnly, InStock = row.Product.IsActive && row.Available > 0 }).ToArray();
            return new StoreCatalog { Products = products, Categories = products.Select(p => p.CategoryId).Distinct()
                .OrderBy(c => c).Select(c => new StoreCategory { Id = c, Name = c, ShortName = c }).ToArray() };
        }

        protected override void OnActionExecuting(ActionExecutingContext context)
        {
            base.OnActionExecuting(context);
            customer = ReadCustomer();
            ViewBag.CustomerName = customer?.FullName;
            Response.Cache.SetNoStore();
        }

        protected override void OnResultExecuting(ResultExecutingContext context)
        {
            if (context.Result is ViewResult)
            {
                ViewBag.StoreCategories = catalog?.Categories ?? db.StoreProducts.Where(p => p.IsActive)
                    .Select(p => p.Category).Distinct().OrderBy(c => c)
                    .Select(c => new StoreCategory { Id = c, Name = c, ShortName = c }).ToArray();
                ViewBag.CartCount = customer == null ? 0 : db.CartItems.Where(i => i.CustomerId == customer.CustomerId).Sum(i => (int?)i.Quantity) ?? 0;
            }
            base.OnResultExecuting(context);
        }

        protected override void OnException(ExceptionContext context)
        {
            if (context.Exception is HttpAntiForgeryException)
            {
                context.ExceptionHandled = true;
                Response.TrySkipIisCustomErrors = true;
                context.Result = new HttpStatusCodeResult(400);
                return;
            }
            string message = (context.Exception as SaleConflict)?.Message;
            if (DbErrorHelper.IsUniqueViolation(context.Exception)) message = "Mã đã tồn tại. Vui lòng kiểm tra lại.";
            if (DbErrorHelper.FindSqlException(context.Exception)?.Number == 1205) message = "Dữ liệu vừa thay đổi. Vui lòng thử lại.";
            if (message == null) { base.OnException(context); return; }
            context.ExceptionHandled = true;
            Response.StatusCode = 409;
            Response.TrySkipIisCustomErrors = true;
            ViewBag.StoreCategories = catalog?.Categories ?? new StoreCategory[0];
            context.Result = View("Conflict", (object)message);
        }

        public ActionResult Index() => View(Catalog);

        public ActionResult Photo(int id)
        {
            var photo = (from p in db.StoreProducts join f in db.StoreProductPhotos on p.ProductId equals f.ProductId
                         where p.ProductId == id && p.IsActive && p.ImageKey == "PHOTO" select f.Photo).SingleOrDefault();
            if (photo == null) return HttpNotFound();
            Response.Headers["X-Content-Type-Options"] = "nosniff";
            return File(photo, "image/jpeg");
        }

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
                default: items = items.OrderBy(p => p.Name); break;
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


        public ActionResult About() => View("Info");
        public ActionResult Contact() => View("Info");
        public ActionResult Service() => View("Info");

        protected override void Dispose(bool disposing)
        {
            if (disposing) db.Dispose();
            base.Dispose(disposing);
        }
    }
}
