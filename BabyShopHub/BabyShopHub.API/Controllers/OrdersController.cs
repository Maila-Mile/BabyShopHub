
using BabyShopHub.API.Models;
using BabyShopHub.API.Services;
using Microsoft.AspNetCore.Mvc;

namespace BabyShopHub.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class OrdersController : ControllerBase
{
    private readonly OrderService _orderService;

    public OrdersController(OrderService orderService)
    {
        _orderService = orderService;
    }

    [HttpGet]
    public async Task<ActionResult<List<Order>>> GetOrders()
    {
        var orders = await _orderService.GetAllAsync();
        return Ok(orders);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<Order>> GetOrderById(string id)
    {
        var order = await _orderService.GetByIdAsync(id);

        if (order is null)
            return NotFound(new { message = "Order not found" });

        return Ok(order);
    }

    [HttpPost]
    public async Task<ActionResult<Order>> CreateOrder([FromBody] Order order)
    {
        if (string.IsNullOrWhiteSpace(order.CustomerName) ||
            string.IsNullOrWhiteSpace(order.Phone) ||
            string.IsNullOrWhiteSpace(order.ShippingAddress))
        {
            return BadRequest(new { message = "CustomerName, Phone, and ShippingAddress are required." });
        }

        if (order.Items is null || order.Items.Count == 0)
        {
            return BadRequest(new { message = "At least one item is required." });
        }

        var created = await _orderService.CreateAsync(order);

        return CreatedAtAction(
            nameof(GetOrderById),
            new { id = created.Id },
            created
        );
    }

    [HttpPut("{id}")]
    public async Task<IActionResult> UpdateOrder(string id, [FromBody] Order order)
    {
        if (string.IsNullOrWhiteSpace(order.CustomerName) ||
            string.IsNullOrWhiteSpace(order.Phone) ||
            string.IsNullOrWhiteSpace(order.ShippingAddress))
        {
            return BadRequest(new { message = "CustomerName, Phone, and ShippingAddress are required." });
        }

        if (order.Items is null || order.Items.Count == 0)
        {
            return BadRequest(new { message = "At least one item is required." });
        }

        var updated = await _orderService.UpdateAsync(id, order);

        if (!updated)
            return NotFound(new { message = "Order not found." });

        return Ok(new { message = "Order updated successfully." });
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteOrder(string id)
    {
        var deleted = await _orderService.DeleteAsync(id);

        if (!deleted)
            return NotFound(new { message = "Order not found." });

        return Ok(new { message = "Order deleted successfully." });
    }
}
