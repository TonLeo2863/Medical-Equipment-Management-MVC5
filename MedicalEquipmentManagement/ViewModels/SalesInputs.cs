using System.ComponentModel.DataAnnotations;
using System.Web.Mvc;

namespace MedicalEquipmentManagement.ViewModels
{
    public sealed class CustomerRegistration : NewPasswordInput
    {
        [Required, EmailAddress, StringLength(254)]
        public string Email { get; set; }
        [Required, StringLength(120)]
        public string FullName { get; set; }
    }

    public sealed class CustomerLogin
    {
        [Required, EmailAddress, StringLength(254)] public string Email { get; set; }
        [Required, AllowHtml, StringLength(256)] public string Password { get; set; }
    }

    public sealed class ShippingInput
    {
        [Required, StringLength(120)] public string Recipient { get; set; }
        [Required, Phone, StringLength(30)] public string Phone { get; set; }
        [Required, StringLength(400)] public string Street { get; set; }
    }
}
