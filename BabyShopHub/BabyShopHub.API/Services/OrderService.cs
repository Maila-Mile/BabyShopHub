using BabyShopHub.API.Models;
using MongoDB.Driver;

namespace BabyShopHub.API.Services;

public class OrderService
{
    private readonly IMongoCollection<Order> _ordersCollection;

    public OrderService(MongoDBService mongoDBService)
    {
        var client = new MongoClient(
            Environment.GetEnvironmentVariable("MongoDb__ConnectionString")
            ?? throw new InvalidOperationException("MongoDb__ConnectionString not configured")
        );
        var dbName = Environment.GetEnvironmentVariable("MongoDb__DatabaseName") ?? "BabyShopHub";
        _ordersCollection = client.GetDatabase(dbName).GetCollection<Order>("orders");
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
}