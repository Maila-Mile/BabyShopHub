
using BabyShopHub.API.Models;
using MongoDB.Driver;

namespace BabyShopHub.API.Services;

public class OrderService
{
    private readonly IMongoCollection<Order> _ordersCollection;

    public OrderService(MongoDBService mongoDBService)
    {
        _ordersCollection = mongoDBService.Database.GetCollection<Order>("orders");
    }

    public async Task<List<Order>> GetAllAsync() =>
        await _ordersCollection.Find(_ => true)
            .SortByDescending(o => o.CreatedAt)
            .ToListAsync();

    public async Task<Order?> GetByIdAsync(string id) =>
        await _ordersCollection.Find(o => o.Id == id).FirstOrDefaultAsync();

    public async Task<Order> CreateAsync(Order order)
    {
        order.TotalAmount = order.Items.Sum(i => i.UnitPrice * i.Quantity);
        order.Status = string.IsNullOrWhiteSpace(order.Status) ? "Pending" : order.Status;
        order.CreatedAt = DateTime.UtcNow;

        await _ordersCollection.InsertOneAsync(order);
        return order;
    }

    public async Task<bool> UpdateAsync(string id, Order updatedOrder)
    {
        var existingOrder = await GetByIdAsync(id);

        if (existingOrder == null)
            return false;

        existingOrder.CustomerName = updatedOrder.CustomerName;
        existingOrder.Phone = updatedOrder.Phone;
        existingOrder.ShippingAddress = updatedOrder.ShippingAddress;
        existingOrder.City = updatedOrder.City;
        existingOrder.PaymentMethod = updatedOrder.PaymentMethod;
        existingOrder.Items = updatedOrder.Items;
        existingOrder.Status = updatedOrder.Status;
        existingOrder.TotalAmount = updatedOrder.Items.Sum(
            item => item.UnitPrice * item.Quantity
        );

        var result = await _ordersCollection.ReplaceOneAsync(
            o => o.Id == id,
            existingOrder
        );

        return result.ModifiedCount > 0;
    }

    public async Task<bool> DeleteAsync(string id)
    {
        var result = await _ordersCollection.DeleteOneAsync(
            o => o.Id == id
        );

        return result.DeletedCount > 0;
    }
}
