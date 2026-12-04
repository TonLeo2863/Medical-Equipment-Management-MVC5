using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using MedicalEquipmentManagement.Data;
using MedicalEquipmentManagement.Models.Sales;

namespace MedicalEquipmentManagement.Helpers
{
    public sealed class SaleConflict : Exception
    {
        public SaleConflict(string message) : base(message) { }
    }

    /// <summary>Tạo đơn và thay đổi tồn kho cùng giao dịch. Tác nhân đến từ phiên đã xác thực.</summary>
    public sealed class SalesWorkflow
    {
        private readonly SalesContext db;
        public SalesWorkflow(SalesContext context) { db = context; }

        private void LockCustomer(int customerId)
        {
            if (!db.Database.SqlQuery<int>("SELECT CustomerId FROM dbo.Customers WITH (UPDLOCK,HOLDLOCK) WHERE CustomerId=@p0 AND IsActive=1", customerId).Any())
                throw new SaleConflict("Tài khoản đã ngừng hoạt động.");
        }

        /// <summary>Khóa giỏ theo chủ sở hữu, kiểm tra số lượng và khả dụng tại lúc cập nhật.</summary>
        public void UpdateCart(int customerId, int productId, int quantity, string command)
        {
            using (var tx = db.Database.BeginTransaction(IsolationLevel.Serializable))
            {
                LockCustomer(customerId);
                var line = db.CartItems.Find(customerId, productId);
                if (command == "remove")
                {
                    if (line != null) db.CartItems.Remove(line);
                }
                else
                {
                    if (command != "add" && command != "set" || quantity < 1 || quantity > 99)
                        throw new SaleConflict("Số lượng không hợp lệ.");
                    if (command == "add" && line != null) quantity += line.Quantity;
                    var available = from p in db.StoreProducts join s in db.SalesInventory on p.ProductId equals s.ProductId
                                    where p.ProductId == productId && p.IsActive && !p.IsQuoteOnly select s.OnHand - s.Reserved;
                    if (quantity > 99 || quantity > available.SingleOrDefault())
                        throw new SaleConflict("Số lượng vượt tồn khả dụng.");
                    if (line == null) line = db.CartItems.Add(new CartEntry { CustomerId = customerId, ProductId = productId });
                    line.Quantity = quantity;
                }
                db.SaveChanges();
                tx.Commit();
            }
        }

        /// <summary>Tái sử dụng mã đơn khi gửi lại cùng khóa. Chốt giá SQL, địa chỉ và giữ hàng trước khi xóa giỏ.</summary>
        public int Checkout(int customerId, int addressId, Guid key, int? quoteId)
        {
            if (key == Guid.Empty) throw new SaleConflict("Thiếu mã xác nhận.");
            using (var tx = db.Database.BeginTransaction(IsolationLevel.Serializable))
            {
                LockCustomer(customerId);
                var previous = db.SalesOrders.FirstOrDefault(o => o.CustomerId == customerId && o.RequestKey == key);
                if (previous != null) return previous.OrderId;
                var address = db.CustomerAddresses.SingleOrDefault(a => a.AddressId == addressId && a.CustomerId == customerId);
                if (address == null) throw new SaleConflict("Chọn địa chỉ nhận hàng của bạn.");
                QuoteRequest quote = null;
                List<CartEntry> lines;
                if (quoteId.HasValue)
                {
                    quote = db.QuoteRequests.SingleOrDefault(q => q.QuoteId == quoteId && q.CustomerId == customerId);
                    if (quote == null || quote.Status != "Approved" || quote.ExpiresUtc <= DateTime.UtcNow)
                        throw new SaleConflict("Báo giá chưa được duyệt, đã hết hạn hoặc đã tạo đơn.");
                    lines = new List<CartEntry> { new CartEntry { ProductId = quote.ProductId, Quantity = quote.Quantity } };
                }
                else
                {
                    lines = db.CartItems.Where(i => i.CustomerId == customerId).OrderBy(i => i.ProductId).ToList();
                    if (lines.Count == 0) throw new SaleConflict("Giỏ hàng đang trống.");
                }
                var items = new List<SalesOrderItem>();
                foreach (var line in lines)
                {
                    var p = db.StoreProducts.Find(line.ProductId);
                    if (p == null || !p.IsActive || (quote == null && p.IsQuoteOnly))
                        throw new SaleConflict("Sản phẩm đã ngừng bán hoặc cần báo giá.");
                    if (db.Database.ExecuteSqlCommand("UPDATE dbo.SalesInventory SET Reserved=Reserved+@p1 WHERE ProductId=@p0 AND OnHand-Reserved>=@p1", p.ProductId, line.Quantity) != 1)
                        throw new SaleConflict("Không đủ tồn khả dụng cho " + p.Sku + ".");
                    items.Add(new SalesOrderItem { ProductId = p.ProductId, Sku = p.Sku, Name = p.Name, Quantity = line.Quantity, UnitPrice = quote?.UnitPrice ?? p.Price });
                }
                var total = items.Sum(i => i.UnitPrice * i.Quantity);
                if (total > 9999999999999999.99m)
                    throw new SaleConflict("Giá trị đơn vượt giới hạn. Vui lòng chia đơn hàng.");
                var order = db.SalesOrders.Add(new SalesOrder { CustomerId = customerId, RequestKey = key, QuoteId = quoteId,
                    Recipient = address.Recipient, Phone = address.Phone, Street = address.Street, Status = "Pending",
                    Total = total, CreatedUtc = DateTime.UtcNow });
                db.SaveChanges();
                foreach (var item in items) { item.OrderId = order.OrderId; db.SalesOrderItems.Add(item); }
                if (quote == null) db.CartItems.RemoveRange(lines);
                else quote.Status = "Converted";
                RecordStatus(order, customerId, null);
                db.SaveChanges();
                tx.Commit();
                return order.OrderId;
            }
        }

        private void RecordStatus(SalesOrder order, int? customerId, int? userId)
        {
            db.OrderStatusHistory.Add(new OrderEvent { OrderId = order.OrderId, CustomerId = customerId,
                UserId = userId, Status = order.Status, CreatedUtc = DateTime.UtcNow });
        }

        public bool CanHandle(int userId)
        {
            return db.Database.SqlQuery<int>(@"SELECT s.UserId FROM dbo.SalesStaff s JOIN dbo.Users u ON u.UserId=s.UserId
                JOIN dbo.Roles r ON r.RoleId=u.RoleId WHERE s.UserId=@p0 AND u.IsActive=1 AND r.RoleCode='STAFF'", userId).Any();
        }

        /// <summary>Hiện liên kết cho nhân viên đang có quyền bán ở database tích hợp.</summary>
        public static bool ShowStaffMenu(int? userId)
        {
            if (!userId.HasValue) return false;
            using (var medical = new MedicalEquipmentContext())
            {
                if (medical.Database.Connection.Database != "MedicalEquipmentDB_StoreDev") return false;
            }
            using (var sales = new SalesContext())
                return new SalesWorkflow(sales).CanHandle(userId.Value);
        }

        /// <summary>Khóa đơn trước khi đổi trạng thái. Hủy giải phóng giữ chỗ, chuyển giao hàng xuất kho đúng một lần.</summary>
        public void Transition(int orderId, string next, int? customerId, int? userId, string role, int? assignTo)
        {
            using (var tx = db.Database.BeginTransaction(IsolationLevel.Serializable))
            {
                var order = db.SalesOrders.SqlQuery("SELECT * FROM dbo.SalesOrders WITH (UPDLOCK,HOLDLOCK) WHERE OrderId=@p0", orderId).SingleOrDefault();
                bool manager = userId.HasValue && (role == "ADMIN" || role == "MANAGER");
                bool staff = userId.HasValue && role == "STAFF" && CanHandle(userId.Value) && order?.AssignedTo == userId;
                if (order == null || (!manager && !staff && !(customerId.HasValue && order.CustomerId == customerId)))
                    throw new SaleConflict("Không thể xử lý đơn này.");
                if (next == "Assign")
                {
                    if (!manager || !assignTo.HasValue || !CanHandle(assignTo.Value) || order.Status == "Cancelled" || order.Status == "Completed")
                        throw new SaleConflict("Phân công không hợp lệ.");
                    order.AssignedTo = assignTo;
                }
                else
                {
                    bool allowed = (next == "Cancelled" && (order.Status == "Pending" || (manager && (order.Status == "Confirmed" || order.Status == "Preparing"))) && (customerId.HasValue || manager))
                        || (next == "Confirmed" && order.Status == "Pending" && manager)
                        || (next == "Preparing" && order.Status == "Confirmed" && (staff || manager))
                        || (next == "Shipping" && order.Status == "Preparing" && (staff || manager))
                        || (next == "Completed" && order.Status == "Shipping" && (staff || manager));
                    if (!allowed) throw new SaleConflict("Trạng thái đơn đã thay đổi hoặc thao tác vượt quyền.");
                    if (next == "Cancelled" || next == "Shipping")
                    {
                        var lines = db.SalesOrderItems.Where(i => i.OrderId == orderId).OrderBy(i => i.ProductId).ToList();
                        foreach (var line in lines)
                        {
                            int issue = next == "Shipping" ? line.Quantity : 0;
                            if (db.Database.ExecuteSqlCommand("UPDATE dbo.SalesInventory SET Reserved=Reserved-@p1,OnHand=OnHand-@p2 WHERE ProductId=@p0 AND Reserved>=@p1", line.ProductId, line.Quantity, issue) != 1)
                                throw new SaleConflict("Tồn giữ chỗ cần đối soát.");
                        }
                    }
                    order.Status = next;
                    RecordStatus(order, customerId, userId);
                }
                db.SaveChanges();
                tx.Commit();
            }
        }
    }
}
