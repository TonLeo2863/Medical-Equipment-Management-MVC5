using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MedicalEquipmentManagement.Models.Sales
{
    [Table("Customers")]
    public sealed class Customer
    {
        [Key]
        public int CustomerId { get; set; }
        [Required, StringLength(254)]
        public string Email { get; set; }
        [Required, StringLength(120)]
        public string FullName { get; set; }
        [Required, StringLength(160)]
        public string PasswordHash { get; set; }
        public bool IsActive { get; set; }
        public Guid SecurityStamp { get; set; }
    }

    [Table("CustomerAddresses")]
    public sealed class CustomerAddress
    {
        [Key]
        public int AddressId { get; set; }
        public int CustomerId { get; set; }
        [Required, StringLength(120)]
        public string Recipient { get; set; }
        [Required, StringLength(30)]
        public string Phone { get; set; }
        [Required, StringLength(400)]
        public string Street { get; set; }
    }

    [Table("StoreProducts")]
    public sealed class SaleProduct
    {
        [Key]
        public int ProductId { get; set; }
        [Required, StringLength(50)]
        public string Sku { get; set; }
        [Required, StringLength(180)]
        public string Name { get; set; }
        [Required, StringLength(80)]
        public string Category { get; set; }
        [Required, StringLength(80)]
        public string Brand { get; set; }
        [StringLength(1200)]
        public string Description { get; set; }
        [Required, StringLength(60)]
        public string ImageKey { get; set; }
        public decimal Price { get; set; }
        public bool IsQuoteOnly { get; set; }
        public bool IsActive { get; set; }
    }

    [Table("SalesInventory")]
    public sealed class SaleStock
    {
        [Key, DatabaseGenerated(DatabaseGeneratedOption.None)]
        public int ProductId { get; set; }
        public int OnHand { get; set; }
        public int Reserved { get; set; }
    }

    [Table("StoreProductPhotos")]
    public sealed class StoreProductPhoto
    {
        [Key, DatabaseGenerated(DatabaseGeneratedOption.None)]
        public int ProductId { get; set; }
        [Required]
        public byte[] Photo { get; set; }
    }

    [Table("CartItems")]
    public sealed class CartEntry
    {
        [Key, Column(Order = 0)]
        public int CustomerId { get; set; }
        [Key, Column(Order = 1)]
        public int ProductId { get; set; }
        public int Quantity { get; set; }
    }

    [Table("SalesStaff")]
    public sealed class SalesStaffMember
    {
        [Key, DatabaseGenerated(DatabaseGeneratedOption.None)]
        public int UserId { get; set; }
    }

    [Table("QuoteRequests")]
    public sealed class QuoteRequest
    {
        [Key]
        public int QuoteId { get; set; }
        public int CustomerId { get; set; }
        public int ProductId { get; set; }
        public int Quantity { get; set; }
        [Required, Column(TypeName = "varchar"), StringLength(16)]
        public string Status { get; set; }
        public decimal? UnitPrice { get; set; }
        [Column(TypeName = "datetime2")]
        public DateTime? ExpiresUtc { get; set; }
        public int? ApprovedBy { get; set; }
        [Column(TypeName = "datetime2")]
        public DateTime CreatedUtc { get; set; }
    }

    [Table("SalesOrders")]
    public sealed class SalesOrder
    {
        [Key]
        public int OrderId { get; set; }
        public int CustomerId { get; set; }
        public Guid RequestKey { get; set; }
        public int? QuoteId { get; set; }
        public int? AssignedTo { get; set; }
        [Required, Column(TypeName = "varchar"), StringLength(16)]
        public string Status { get; set; }
        [Required, StringLength(120)]
        public string Recipient { get; set; }
        [Required, StringLength(30)]
        public string Phone { get; set; }
        [Required, StringLength(400)]
        public string Street { get; set; }
        public decimal Total { get; set; }
        [Column(TypeName = "datetime2")]
        public DateTime CreatedUtc { get; set; }
    }

    [Table("SalesOrderItems")]
    public sealed class SalesOrderItem
    {
        [Key, Column(Order = 0)]
        public int OrderId { get; set; }
        [Key, Column(Order = 1)]
        public int ProductId { get; set; }
        [Required, StringLength(50)]
        public string Sku { get; set; }
        [Required, StringLength(180)]
        public string Name { get; set; }
        public decimal UnitPrice { get; set; }
        public int Quantity { get; set; }
    }

    [Table("OrderStatusHistory")]
    public sealed class OrderEvent
    {
        [Key]
        public int HistoryId { get; set; }
        public int OrderId { get; set; }
        public int? CustomerId { get; set; }
        public int? UserId { get; set; }
        [Required, Column(TypeName = "varchar"), StringLength(16)]
        public string Status { get; set; }
        [Column(TypeName = "datetime2")]
        public DateTime CreatedUtc { get; set; }
    }
}
