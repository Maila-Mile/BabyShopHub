
using MongoDB.Bson;
using MongoDB.Driver;

namespace BabyShopHub.API.Services
{
    public class MongoDBService
    {
        private readonly IMongoDatabase _database;

        public MongoDBService(IConfiguration configuration)
        {
            var connectionString =
                configuration["MongoDB:ConnectionString"];

            var databaseName =
                configuration["MongoDB:DatabaseName"];

            if (string.IsNullOrWhiteSpace(connectionString))
                throw new InvalidOperationException(
                    "MongoDB connection string is missing.");

            if (string.IsNullOrWhiteSpace(databaseName))
                throw new InvalidOperationException(
                    "MongoDB database name is missing.");

            var client = new MongoClient(connectionString);

            _database = client.GetDatabase(databaseName);
        }

        public IMongoDatabase Database => _database;

        public async Task PingAsync()
        {
            await _database.RunCommandAsync<BsonDocument>(
                new BsonDocument("ping", 1)
            );
        }
    }
}
