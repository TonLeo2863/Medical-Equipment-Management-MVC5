using System;
using System.Data.Entity.Infrastructure;
using System.Linq;
using System.Threading;
using System.Web;
using System.Web.Caching;
using System.Web.Mvc;
using MedicalEquipmentManagement.Helpers;
using MedicalEquipmentManagement.Models.Sales;
using MedicalEquipmentManagement.ViewModels;

namespace MedicalEquipmentManagement.Controllers
{
    public partial class StoreController
    {
        private const string BindingCookie = "StoreCustomerLogin";
        private Customer customer;
        private sealed class AttemptCount { public int Count; }

        /// <summary>Đối chiếu khóa phiên và phiên bản xác thực để thu hồi mọi phiên cũ khi đổi mật khẩu.</summary>
        private Customer ReadCustomer()
        {
            var binding = Session[BindingCookie] as string;
            if (binding == null || Request.Cookies[BindingCookie]?.Value != binding || !(Session["StoreCustomerId"] is int id))
                return null;
            var stamp = Session["StoreSecurityStamp"] as string;
            var account = db.Customers.Find(id);
            return account != null && account.IsActive && account.SecurityStamp.ToString() == stamp ? account : null;
        }

        private void SignIn(Customer account)
        {
            string binding = Guid.NewGuid().ToString("N");
            Session[BindingCookie] = binding;
            Session["StoreCustomerId"] = account.CustomerId;
            Session["StoreSecurityStamp"] = account.SecurityStamp.ToString();
            Response.Cookies.Set(new HttpCookie(BindingCookie, binding) { HttpOnly = true, SameSite = SameSiteMode.Lax, Secure = Request.IsSecureConnection });
        }

        private ActionResult NeedLogin() => RedirectToAction("Login");
        public ActionResult Login() => View("Account");
        public ActionResult Register() => View("Account");

        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult Register(CustomerRegistration input)
        {
            if (!ModelState.IsValid) return View("Account");
            var email = input.Email.Trim().ToLowerInvariant();
            if (!db.Customers.Any(c => c.Email == email))
            {
                db.Customers.Add(new Customer { Email = email, FullName = input.FullName.Trim(), IsActive = true,
                    SecurityStamp = Guid.NewGuid(), PasswordHash = PasswordHasher.Hash(input.NewPassword) });
                try { db.SaveChanges(); }
                catch (DbUpdateException ex) when (DbErrorHelper.IsUniqueViolation(ex)) { /* Đăng ký đồng thời cùng email. */ }
            }
            TempData["StoreNotice"] = "Bạn có thể đăng nhập bằng thông tin tài khoản của mình.";
            return RedirectToAction("Login");
        }

        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult Login(CustomerLogin input)
        {
            if (!ModelState.IsValid) return View("Account");
            var count = new AttemptCount();
            string key = "StoreLogin:" + Request.UserHostAddress;
            var existing = HttpRuntime.Cache.Add(key, count, null, DateTime.UtcNow.AddMinutes(5), Cache.NoSlidingExpiration, CacheItemPriority.Normal, null);
            var attempts = (AttemptCount)(existing ?? count);
            if (Interlocked.Increment(ref attempts.Count) > 30)
                return new HttpStatusCodeResult(429);
            var email = input.Email.Trim().ToLowerInvariant();
            var account = db.Customers.SingleOrDefault(c => c.Email == email && c.IsActive);
            if (account == null || !PasswordHasher.Verify(input.Password, account.PasswordHash))
            {
                ModelState.AddModelError("", "Email hoặc mật khẩu không hợp lệ.");
                return View("Account");
            }
            Interlocked.Decrement(ref attempts.Count);
            SignIn(account);
            return RedirectToAction("Profile");
        }

        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult Logout()
        {
            Session.Remove(BindingCookie);
            Session.Remove("StoreCustomerId");
            Session.Remove("StoreSecurityStamp");
            Response.Cookies.Set(new HttpCookie(BindingCookie, "") { HttpOnly = true, Secure = Request.IsSecureConnection,
                SameSite = SameSiteMode.Lax, Expires = DateTime.UtcNow.AddDays(-1) });
            return RedirectToAction("Index");
        }

        [ActionName("Profile")]
        public ActionResult CustomerProfile()
        {
            if (customer == null) return NeedLogin();
            ViewBag.Addresses = Addresses();
            return View("Account");
        }

        private CustomerAddress[] Addresses() => db.CustomerAddresses.Where(a => a.CustomerId == customer.CustomerId)
            .OrderByDescending(a => a.AddressId).ToArray();

        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult SaveProfile(string fullName)
        {
            if (customer == null) return NeedLogin();
            if (string.IsNullOrWhiteSpace(fullName) || fullName.Trim().Length > 120) return new HttpStatusCodeResult(400);
            customer.FullName = fullName.Trim();
            db.SaveChanges();
            return RedirectToAction("Profile");
        }

        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult SaveAddress(ShippingInput input, int? addressId)
        {
            if (customer == null) return NeedLogin();
            if (!ModelState.IsValid) return new HttpStatusCodeResult(400);
            var address = addressId.HasValue ? db.CustomerAddresses.SingleOrDefault(a => a.AddressId == addressId && a.CustomerId == customer.CustomerId)
                : db.CustomerAddresses.Add(new CustomerAddress { CustomerId = customer.CustomerId });
            if (address == null) return HttpNotFound();
            address.Recipient = input.Recipient.Trim();
            address.Phone = input.Phone.Trim();
            address.Street = input.Street.Trim();
            db.SaveChanges();
            return RedirectToAction("Profile");
        }

        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult ChangePassword(ChangePasswordInput input)
        {
            if (customer == null) return NeedLogin();
            if (!ModelState.IsValid || !PasswordHasher.Verify(input.CurrentPassword, customer.PasswordHash))
            {
                TempData["StoreNotice"] = "Kiểm tra mật khẩu hiện tại, độ dài và phần xác nhận.";
                return RedirectToAction("Profile");
            }
            var stamp = Guid.NewGuid();
            int changed = db.Database.ExecuteSqlCommand("UPDATE dbo.Customers SET PasswordHash=@p0,SecurityStamp=@p1 WHERE CustomerId=@p2 AND SecurityStamp=@p3",
                PasswordHasher.Hash(input.NewPassword), stamp, customer.CustomerId, customer.SecurityStamp);
            if (changed != 1) return NeedLogin();
            return Logout();
        }
    }
}
