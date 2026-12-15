
using BabyShopHub.API.Models;
using MongoDB.Driver;
using MongoDB.Bson;

namespace BabyShopHub.API.Services
{
    public class DatabaseInitializer
    {
        private readonly MongoDBService _mongoDBService;

        public DatabaseInitializer(MongoDBService mongoDBService)
        {
            _mongoDBService = mongoDBService;
        }

        public async Task InitializeAsync()
        {
            var users = _mongoDBService.Database
                .GetCollection<User>("Users");

            var existingIndexes = await users.Indexes.ListAsync();

            var indexes = await existingIndexes.ToListAsync();

            var emailIndexExists = indexes.Any(index =>
                index["name"] == "Email_1" &&
                index["unique"] == true
            );

            if (!emailIndexExists)
            {
                var emailIndex = new CreateIndexModel<User>(
                    Builders<User>.IndexKeys
                        .Ascending(user => user.Email),
                    new CreateIndexOptions
                    {
                        Unique = true,
                        Name = "Unique_User_Email"
                    }
                );

                await users.Indexes.CreateOneAsync(emailIndex);
            }
        }
    }
}
