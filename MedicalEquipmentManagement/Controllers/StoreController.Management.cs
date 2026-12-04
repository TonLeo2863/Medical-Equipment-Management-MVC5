using System;
using System.Data;
using System.Data.Entity;
using System.Linq;
using System.Web.Mvc;
using MedicalEquipmentManagement.Data;
using MedicalEquipmentManagement.Filters;
using MedicalEquipmentManagement.Models.Sales;

namespace MedicalEquipmentManagement.Controllers
{
    public partial class StoreController
    {
        private const string Operators = "ADMIN,MANAGER,STAFF";
        private const string Managers = "ADMIN,MANAGER";
        private int OperatorId => (int)Session["UserId"];
        private string OperatorRole => (string)Session["RoleCode"];
        private bool IsManager => OperatorRole == "ADMIN" || OperatorRole == "MANAGER";

        private IQueryable<SalesOrder> OperatorOrders()
        {
            return IsManager ? db.SalesOrders : db.SalesOrders.Where(o => o.AssignedTo == OperatorId);
        }

        [CustomAuthorize(Roles = Operators)]
        public ActionResult Sales()
        {
            if (!IsManager && !Workflow.CanHandle(OperatorId)) return new HttpStatusCodeResult(403);
            ViewBag.ManageSales = IsManager;
            var orders = OperatorOrders();
            ViewBag.Pending = orders.Count(o => o.Status == "Pending");
            if (IsManager)
            {
                ViewBag.Revenue = orders.Where(o => o.Status == "Completed").Sum(o => (decimal?)o.Total) ?? 0;
                ViewBag.Products = db.StoreProducts.OrderBy(p => p.Sku).ToList();
                ViewBag.Stocks = db.SalesInventory.ToDictionary(s => s.ProductId);
                ViewBag.Quotes = db.QuoteRequests.OrderByDescending(q => q.QuoteId).ToList();
                using (var users = new MedicalEquipmentContext())
                    ViewBag.Staff = users.Users.Where(u => u.IsActive && u.Role.RoleCode == "STAFF")
                        .OrderBy(u => u.Username).Select(u => new SelectListItem { Value = u.UserId.ToString(), Text = u.Username }).ToList();
                ViewBag.Permitted = db.SalesStaff.Select(s => s.UserId).ToList();
            }
            return View(orders.OrderByDescending(o => o.OrderId).ToList());
        }

        [CustomAuthorize(Roles = Operators)]
        public ActionResult ManageOrder(int id)
        {
            if (!IsManager && !Workflow.CanHandle(OperatorId)) return new HttpStatusCodeResult(403);
            ViewBag.InternalOrder = true;
            ViewBag.ManageSales = IsManager;
            if (IsManager)
                ViewBag.Assignees = db.Database.SqlQuery<StaffOption>(@"SELECT u.UserId,u.Username FROM dbo.Users u JOIN dbo.Roles r ON r.RoleId=u.RoleId
                    JOIN dbo.SalesStaff s ON s.UserId=u.UserId WHERE u.IsActive=1 AND r.RoleCode='STAFF' ORDER BY u.Username").ToList();
            return OrderDetails(OperatorOrders().FirstOrDefault(o => o.OrderId == id));
        }

        public sealed class StaffOption
        {
            public int UserId { get; set; }
            public string Username { get; set; }
        }

        [HttpPost, ValidateAntiForgeryToken, CustomAuthorize(Roles = Operators)]
        public ActionResult ProcessOrder(int id, string next, int? assignTo)
        {
            if (!IsManager && !Workflow.CanHandle(OperatorId)) return new HttpStatusCodeResult(403);
            if (!OperatorOrders().Any(o => o.OrderId == id)) return HttpNotFound();
            Workflow.Transition(id, next, null, OperatorId, OperatorRole, assignTo);
            return RedirectToAction("ManageOrder", new { id });
        }

        [HttpPost, ValidateAntiForgeryToken, CustomAuthorize(Roles = Managers)]
        public ActionResult StaffPermission(int userId, bool enabled)
        {
            if (!ModelState.IsValid) return new HttpStatusCodeResult(400);
            using (var tx = db.Database.BeginTransaction(IsolationLevel.Serializable))
            {
                using (var users = new MedicalEquipmentContext())
                    if (!users.Users.Any(u => u.UserId == userId && u.Role.RoleCode == "STAFF" && u.IsActive)) return HttpNotFound();
                var entry = db.SalesStaff.Find(userId);
                if (enabled && entry == null) db.SalesStaff.Add(new SalesStaffMember { UserId = userId });
                if (!enabled && entry != null) db.SalesStaff.Remove(entry);
                db.SaveChanges();
                tx.Commit();
            }
            return RedirectToAction("Sales");
        }

        [CustomAuthorize(Roles = Managers)]
        public ActionResult EditProduct(int? id)
        {
            var item = id.HasValue ? db.StoreProducts.Find(id.Value) : new SaleProduct { IsActive = true, ImageKey = "PRD-01" };
            if (item == null) return HttpNotFound();
            return View(item);
        }

        /// <summary>Lưu thông tin SKU và điều chỉnh tồn vật lý theo chênh lệch, giữ đủ số đã đặt.</summary>
        [HttpPost, ValidateAntiForgeryToken, CustomAuthorize(Roles = Managers)]
        public ActionResult EditProduct(int? id, [Bind(Include = "Sku,Name,Category,Brand,Description,ImageKey,Price,IsQuoteOnly,IsActive")] SaleProduct input, System.Web.HttpPostedFileBase photo, int adjustment = 0)
        {
            var picture = Helpers.ProductPhoto.Read(photo);
            bool keepPhoto = input.ImageKey == "PHOTO" && id.HasValue;
            if (picture == null && !keepPhoto && (input.ImageKey == null || !System.Text.RegularExpressions.Regex.IsMatch(input.ImageKey, @"\APRD-(0[1-9]|10)\z")))
                ModelState.AddModelError("ImageKey", "Chọn hình sản phẩm trong thư viện.");
            if (input.Price < 0 || input.Price > 999999999999m || decimal.Round(input.Price,2) != input.Price || (!input.IsQuoteOnly && input.Price == 0))
                ModelState.AddModelError("Price", "Giá bán không hợp lệ.");
            if (!ModelState.IsValid) return View(input);
            using (var tx = db.Database.BeginTransaction())
            {
                var product = id.HasValue ? db.StoreProducts.SqlQuery(
                    "SELECT * FROM dbo.StoreProducts WITH (UPDLOCK,HOLDLOCK) WHERE ProductId=@p0", id.Value).SingleOrDefault()
                    : db.StoreProducts.Add(new SaleProduct());
                if (product == null) return HttpNotFound();
                product.Sku = input.Sku.Trim().ToUpperInvariant();
                product.Name = input.Name.Trim();
                product.Category = input.Category.Trim();
                product.Brand = input.Brand.Trim();
                product.Description = input.Description;
                product.Price = input.Price;
                if (picture == null && keepPhoto && product.ImageKey != "PHOTO")
                    throw new Helpers.SaleConflict("Ảnh đã thay đổi. Vui lòng tải lại trang sửa.");
                product.ImageKey = picture == null ? input.ImageKey : "PHOTO";
                product.IsActive = input.IsActive;
                product.IsQuoteOnly = input.IsQuoteOnly;
                db.SaveChanges();
                if (picture != null)
                {
                    var saved = db.StoreProductPhotos.Find(product.ProductId)
                        ?? db.StoreProductPhotos.Add(new StoreProductPhoto { ProductId = product.ProductId });
                    saved.Photo = picture;
                    db.SaveChanges();
                }
                else if (product.ImageKey != "PHOTO" && id.HasValue)
                    db.Database.ExecuteSqlCommand("DELETE dbo.StoreProductPhotos WHERE ProductId=@p0", product.ProductId);
                if (!id.HasValue)
                {
                    db.SalesInventory.Add(new SaleStock { ProductId = product.ProductId });
                    db.SaveChanges();
                }
                if (db.Database.ExecuteSqlCommand(@"UPDATE dbo.SalesInventory SET OnHand=OnHand+@p1 WHERE ProductId=@p0
                    AND CONVERT(bigint,OnHand)+@p1 BETWEEN Reserved AND 2147483647", product.ProductId, adjustment) != 1)
                    throw new Helpers.SaleConflict("Tồn sau điều chỉnh phải đủ cho số đã giữ chỗ.");
                tx.Commit();
            }
            return RedirectToAction("Sales");
        }

        [HttpPost, ValidateAntiForgeryToken, CustomAuthorize(Roles = Managers)]
        public ActionResult DeleteProduct(int id)
        {
            using (var tx = db.Database.BeginTransaction(IsolationLevel.Serializable))
            {
                var product = db.StoreProducts.Find(id);
                if (product == null) return HttpNotFound();
                if (db.CartItems.Any(i => i.ProductId == id) || db.SalesOrderItems.Any(i => i.ProductId == id)
                    || db.QuoteRequests.Any(q => q.ProductId == id))
                    throw new Helpers.SaleConflict("Sản phẩm còn trong giỏ hoặc có lịch sử. Có thể ngừng kinh doanh trong trang sửa.");
                var stock = db.SalesInventory.Find(id);
                if (stock == null || stock.OnHand != 0) throw new Helpers.SaleConflict("Chỉ xóa SKU khi tồn thực bằng 0.");
                db.Database.ExecuteSqlCommand("DELETE dbo.StoreProductPhotos WHERE ProductId=@p0", id);
                db.SalesInventory.Remove(stock);
                db.SaveChanges();
                db.StoreProducts.Remove(product);
                db.SaveChanges();
                tx.Commit();
            }
            return RedirectToAction("Sales");
        }

        [HttpPost, ValidateAntiForgeryToken, CustomAuthorize(Roles = Managers)]
        public ActionResult ApproveQuote(int id, decimal price, int days)
        {
            if (!ModelState.IsValid || days < 1 || days > 90 || price <= 0 || price > 999999999999m || decimal.Round(price,2) != price)
                return new HttpStatusCodeResult(400);
            if (db.Database.ExecuteSqlCommand(@"UPDATE dbo.QuoteRequests SET Status='Approved', UnitPrice=@p1,
                ExpiresUtc=DATEADD(day,@p2,SYSUTCDATETIME()),ApprovedBy=@p3 WHERE QuoteId=@p0 AND Status='Requested'",
                id, price, days, OperatorId) != 1) throw new Helpers.SaleConflict("Yêu cầu báo giá đã thay đổi.");
            return RedirectToAction("Sales");
        }
    }
}
