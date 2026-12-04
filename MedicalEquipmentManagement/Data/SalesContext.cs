using System;
using System.Data.Entity;
using MedicalEquipmentManagement.Models.Sales;

namespace MedicalEquipmentManagement.Data
{
    /// <summary>Đọc và ghi bảng thương mại trên bản sao đã được nâng cấp thủ công.</summary>
    public sealed class SalesContext : DbContext
    {
        static SalesContext() { Database.SetInitializer<SalesContext>(null); }

        public SalesContext() : base("name=MedicalEquipmentConnection")
        {
            if (!string.Equals(Database.Connection.Database, "MedicalEquipmentDB_StoreDev", StringComparison.OrdinalIgnoreCase))
                throw new InvalidOperationException("Kết nối bán hàng phải trỏ tới MedicalEquipmentDB_StoreDev.");
        }

        public DbSet<Customer> Customers { get; set; }
        public DbSet<CustomerAddress> CustomerAddresses { get; set; }
        public DbSet<SaleProduct> StoreProducts { get; set; }
        public DbSet<SaleStock> SalesInventory { get; set; }
        public DbSet<StoreProductPhoto> StoreProductPhotos { get; set; }
        public DbSet<CartEntry> CartItems { get; set; }
        public DbSet<SalesStaffMember> SalesStaff { get; set; }
        public DbSet<QuoteRequest> QuoteRequests { get; set; }
        public DbSet<SalesOrder> SalesOrders { get; set; }
        public DbSet<SalesOrderItem> SalesOrderItems { get; set; }
        public DbSet<OrderEvent> OrderStatusHistory { get; set; }
    }
}
