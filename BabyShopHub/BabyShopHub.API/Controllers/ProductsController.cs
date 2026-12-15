
using BabyShopHub.API.Models;
using BabyShopHub.API.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using MongoDB.Driver;

namespace BabyShopHub.API.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class ProductsController : ControllerBase
    {
        private readonly IMongoCollection<Product> _products;

        public ProductsController(MongoDBService mongoDBService)
        {
            _products = mongoDBService.Database
                .GetCollection<Product>("Products");
        }

        // GET: api/products
        [HttpGet]
        public async Task<IActionResult> GetAllProducts()
        {
            var products = await _products
                .Find(_ => true)
                .ToListAsync();

            return Ok(products);
        }

        // GET: api/products/{id}
        [HttpGet("{id}")]
        public async Task<IActionResult> GetProductById(string id)
        {
            if (!MongoDB.Bson.ObjectId.TryParse(id, out _))
                return BadRequest(new { message = "Invalid product ID." });

            var product = await _products
                .Find(p => p.Id == id)
                .FirstOrDefaultAsync();

            if (product == null)
                return NotFound(new { message = "Product not found." });

            return Ok(product);
        }

        // POST: api/products
        [Authorize(Roles = "Admin")]
        [HttpPost]
        public async Task<IActionResult> CreateProduct(
            [FromBody] ProductRequest request)
        {
            var product = new Product
            {
                Name = request.Name.Trim(),
                Brand = request.Brand.Trim(),
                Category = request.Category.Trim(),
                Description = request.Description,
                Price = request.Price,
                Stock = request.Stock,
                ImageUrl = request.ImageUrl,
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow
            };

            await _products.InsertOneAsync(product);

            return CreatedAtAction(
                nameof(GetProductById),
                new { id = product.Id },
                product
            );
        }

        // PUT: api/products/{id}
        [Authorize(Roles = "Admin")]
        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateProduct(
            string id,
            [FromBody] ProductRequest request)
        {
            if (!MongoDB.Bson.ObjectId.TryParse(id, out _))
                return BadRequest(new { message = "Invalid product ID." });

            var update = Builders<Product>.Update
                .Set(p => p.Name, request.Name.Trim())
                .Set(p => p.Brand, request.Brand.Trim())
                .Set(p => p.Category, request.Category.Trim())
                .Set(p => p.Description, request.Description)
                .Set(p => p.Price, request.Price)
                .Set(p => p.Stock, request.Stock)
                .Set(p => p.ImageUrl, request.ImageUrl)
                .Set(p => p.UpdatedAt, DateTime.UtcNow);

            var result = await _products.UpdateOneAsync(
                p => p.Id == id,
                update
            );

            if (result.MatchedCount == 0)
                return NotFound(new { message = "Product not found." });

            return Ok(new { message = "Product updated successfully." });
        }

        // DELETE: api/products/{id}
        [Authorize(Roles = "Admin")]
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteProduct(string id)
        {
            if (!MongoDB.Bson.ObjectId.TryParse(id, out _))
                return BadRequest(new { message = "Invalid product ID." });

            var result = await _products.DeleteOneAsync(
                p => p.Id == id
            );

            if (result.DeletedCount == 0)
                return NotFound(new { message = "Product not found." });

            return Ok(new { message = "Product deleted successfully." });
        }
    }
}
