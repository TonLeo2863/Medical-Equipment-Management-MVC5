using System.Collections.Generic;
using System.Globalization;
using System.IO;
using Newtonsoft.Json;

namespace MedicalEquipmentManagement.ViewModels
{
    /// <summary>Danh mục thương mại minh họa đóng gói trong ứng dụng, độc lập với DbContext quản lý tài sản.</summary>
    public sealed class StoreCatalog
    {
        public StoreCategory[] Categories { get; set; }
        public StoreProduct[] Products { get; set; }

        internal static StoreCatalog Load()
        {
            using (var stream = typeof(StoreCatalog).Assembly.GetManifestResourceStream("MedicalEquipmentManagement.StoreCatalog.json"))
            using (var reader = new StreamReader(stream))
                return JsonConvert.DeserializeObject<StoreCatalog>(reader.ReadToEnd());
        }
    }

    public sealed class StoreCategory
    {
        public string Id { get; set; }
        public string Name { get; set; }
        public string ShortName { get; set; }
        public string Desc { get; set; }
    }

    public sealed class StoreProduct
    {
        public string Id { get; set; }
        public string Sku { get; set; }
        public string Name { get; set; }
        public string Brand { get; set; }
        public string CategoryId { get; set; }
        public string Origin { get; set; }
        public string ShortDesc { get; set; }
        public decimal? Price { get; set; }
        public bool IsQuoteOnly { get; set; }
        public bool Featured { get; set; }
        public bool InStock { get; set; }
        public int WarrantyMonths { get; set; }
        public string[][] Specs { get; set; }
        public string PriceLabel => IsQuoteOnly ? "Liên hệ báo giá" : Money(Price.GetValueOrDefault());

        public static string Money(decimal amount) => amount.ToString("N0", CultureInfo.GetCultureInfo("vi-VN")) + " ₫";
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
