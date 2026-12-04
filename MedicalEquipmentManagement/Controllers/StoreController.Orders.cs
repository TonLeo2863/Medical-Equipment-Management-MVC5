using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Mvc;
using MedicalEquipmentManagement.Helpers;
using MedicalEquipmentManagement.Models.Sales;
using MedicalEquipmentManagement.ViewModels;

namespace MedicalEquipmentManagement.Controllers
{
    public partial class StoreController
    {
        private SalesWorkflow Workflow => new SalesWorkflow(db);

        private List<StoreCartLine> CartLines()
        {
            var cart = db.CartItems.Where(i => i.CustomerId == customer.CustomerId).ToList();
            var products = ReadCatalog(true).Products.ToDictionary(p => p.Id);
            return cart.Select(i => new StoreCartLine { Product = products[i.ProductId.ToString()], Quantity = i.Quantity }).ToList();
        }

        public ActionResult Cart()
        {
            if (customer == null) return NeedLogin();
            return View(CartLines());
        }

        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult UpdateCart(int id, int quantity, string command)
        {
            if (customer == null) return NeedLogin();
            if (!ModelState.IsValid) return new HttpStatusCodeResult(400);
            Workflow.UpdateCart(customer.CustomerId, id, quantity, command);
            return RedirectToAction("Cart");
        }

        public ActionResult Checkout()
        {
            if (customer == null) return NeedLogin();
            ViewBag.Addresses = Addresses();
            ViewBag.RequestKey = Guid.NewGuid();
            return View(CartLines());
        }

        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult Confirm(int addressId, Guid requestKey, int? quoteId)
        {
            if (customer == null) return NeedLogin();
            if (!ModelState.IsValid) return new HttpStatusCodeResult(400);
            int id = Workflow.Checkout(customer.CustomerId, addressId, requestKey, quoteId);
            return RedirectToAction("Order", new { id });
        }

        public ActionResult Orders()
        {
            if (customer == null) return NeedLogin();
            var orders = db.SalesOrders.Where(o => o.CustomerId == customer.CustomerId);
            ViewBag.Updates = (from entry in db.OrderStatusHistory
                               join order in orders on entry.OrderId equals order.OrderId
                               where entry.UserId.HasValue
                               orderby entry.HistoryId descending select entry).Take(5).ToList();
            return View(orders.OrderByDescending(o => o.OrderId).ToList());
        }

        public ActionResult Order(int id)
        {
            if (customer == null) return NeedLogin();
            var order = db.SalesOrders.SingleOrDefault(o => o.OrderId == id && o.CustomerId == customer.CustomerId);
            return OrderDetails(order);
        }

        private ActionResult OrderDetails(SalesOrder order)
        {
            if (order == null) return HttpNotFound();
            ViewBag.Lines = db.SalesOrderItems.Where(i => i.OrderId == order.OrderId).OrderBy(i => i.ProductId).ToList();
            ViewBag.History = db.OrderStatusHistory.Where(h => h.OrderId == order.OrderId).OrderBy(h => h.HistoryId).ToList();
            return View("Order", order);
        }

        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult Cancel(int id)
        {
            if (customer == null) return NeedLogin();
            if (!db.SalesOrders.Any(o => o.OrderId == id && o.CustomerId == customer.CustomerId)) return HttpNotFound();
            Workflow.Transition(id, "Cancelled", customer.CustomerId, null, null, null);
            return RedirectToAction("Order", new { id });
        }

        public ActionResult Quote(int? id)
        {
            if (customer == null) return NeedLogin();
            ViewBag.SelectedProduct = id?.ToString();
            ViewBag.Quotes = db.QuoteRequests.Where(q => q.CustomerId == customer.CustomerId).OrderByDescending(q => q.QuoteId).ToList();
            ViewBag.Addresses = Addresses();
            return View(Catalog.Products);
        }

        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult RequestQuote(int id, int quantity)
        {
            if (customer == null) return NeedLogin();
            if (!ModelState.IsValid || quantity < 1 || quantity > 99 || !db.StoreProducts.Any(p => p.ProductId == id && p.IsActive))
                return new HttpStatusCodeResult(400);
            db.QuoteRequests.Add(new QuoteRequest { CustomerId = customer.CustomerId, ProductId = id,
                Quantity = quantity, Status = "Requested", CreatedUtc = DateTime.UtcNow });
            db.SaveChanges();
            return RedirectToAction("Quote");
        }
    }
}
