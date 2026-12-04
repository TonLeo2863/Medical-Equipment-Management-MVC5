using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;
using System.Web;

namespace MedicalEquipmentManagement.Helpers
{
    /// <summary>Nhận ảnh sản phẩm từ quản trị viên, giải mã và ghi lại JPEG để chỉ lưu điểm ảnh trong SQL.</summary>
    internal static class ProductPhoto
    {
        private const int MaximumBytes = 2097152;

        public static byte[] Read(HttpPostedFileBase upload)
        {
            if (upload == null || upload.ContentLength == 0) return null;
            if (upload.ContentLength > MaximumBytes) throw new SaleConflict("Ảnh tối đa 2 MB.");
            try
            {
                using (var image = Image.FromStream(upload.InputStream, false, false))
                {
                    if (image.RawFormat.Guid != ImageFormat.Jpeg.Guid && image.RawFormat.Guid != ImageFormat.Png.Guid)
                        throw new SaleConflict("Chọn ảnh JPEG hoặc PNG.");
                    if ((long)image.Width * image.Height > 8000000)
                        throw new SaleConflict("Ảnh tối đa 8 triệu điểm ảnh.");
                    var scale = Math.Min(1d, 1400d / Math.Max(image.Width, image.Height));
                    using (var bitmap = new Bitmap(Math.Max(1, (int)(image.Width * scale)), Math.Max(1, (int)(image.Height * scale))))
                    using (var canvas = Graphics.FromImage(bitmap))
                    using (var output = new MemoryStream())
                    {
                        canvas.Clear(Color.White);
                        canvas.InterpolationMode = InterpolationMode.HighQualityBicubic;
                        canvas.DrawImage(image, 0, 0, bitmap.Width, bitmap.Height);
                        bitmap.Save(output, ImageFormat.Jpeg);
                        if (output.Length > MaximumBytes) throw new SaleConflict("Hãy chọn ảnh có kích thước nhỏ hơn.");
                        return output.ToArray();
                    }
                }
            }
            catch (Exception ex) when (ex is ArgumentException || ex is ExternalException || ex is OutOfMemoryException)
            {
                throw new SaleConflict("Không đọc được ảnh JPEG hoặc PNG.");
            }
        }
    }
}
