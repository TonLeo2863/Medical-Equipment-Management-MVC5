using System.Collections.Generic;
using System.Globalization;

namespace MedicalEquipmentManagement.ViewModels
{
    /// <summary>Dữ liệu trình bày danh mục bán, giá và số lượng khả dụng.</summary>
    public sealed class StoreCatalog
    {
        public StoreCategory[] Categories { get; set; }
        public StoreProduct[] Products { get; set; }

        public static string StatusLabel(string status)
        {
            switch (status)
            {
                case "Pending": return "Chờ xác nhận";
                case "Confirmed": return "Đã xác nhận";
                case "Preparing": return "Đang chuẩn bị";
                case "Shipping": return "Đang giao";
                case "Completed": return "Hoàn tất";
                case "Cancelled": return "Đã hủy";
                case "Requested": return "Chờ báo giá";
                case "Approved": return "Đã duyệt báo giá";
                case "Converted": return "Đã chuyển thành đơn";
                default: return status;
            }
        }
    }

    public sealed class StoreCategory
    {
        public string Id { get; set; }
        public string Name { get; set; }
        public string ShortName { get; set; }
    }

    public sealed class StoreProduct
    {
        public string Id { get; set; }
        public string Sku { get; set; }
        public string Name { get; set; }
        public string Brand { get; set; }
        public string CategoryId { get; set; }
        public string ImageKey { get; set; }
        public string ImagePath => ImageKey == "PHOTO" ? "~/Store/Photo/" + Id : "~/Content/GeminiUI/products/" + ImageKey + ".svg";
        public string ShortDesc { get; set; }
        public decimal? Price { get; set; }
        public bool IsQuoteOnly { get; set; }
        public bool InStock { get; set; }
        public string PriceLabel => IsQuoteOnly ? "Liên hệ báo giá" : Money(Price.GetValueOrDefault());

        public static string Money(decimal amount) => amount.ToString("#,0.##", CultureInfo.GetCultureInfo("vi-VN")) + " ₫";
    }

    public sealed class StoreListing
    {
        public List<StoreProduct> Items { get; set; }
        public int Count { get; set; }
        public int Page { get; set; }
        public int Pages { get; set; }
    }

    public sealed class StoreCartLine
    {
        public StoreProduct Product { get; set; }
        public int Quantity { get; set; }
        public decimal Total => Quantity * Product.Price.GetValueOrDefault();
    }
}
