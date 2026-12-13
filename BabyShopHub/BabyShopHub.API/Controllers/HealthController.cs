using Microsoft.AspNetCore.Mvc;
using BabyShopHub.API.Services;

namespace BabyShopHub.API.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class HealthController : ControllerBase
    {
        private readonly MongoDBService _mongoDBService;
        private readonly ILogger<HealthController> _logger;

        public HealthController(
            MongoDBService mongoDBService,
            ILogger<HealthController> logger)
        {
            _mongoDBService = mongoDBService;
            _logger = logger;
        }

        [HttpGet("database")]
        public async Task<IActionResult> CheckDatabase()
        {
            try
            {
                await _mongoDBService.PingAsync();

                return Ok(new
                {
                    message = "MongoDB Atlas connected successfully!",
                    database = "BabyShopHub"
                });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "MongoDB connection failed.");

                return StatusCode(503, new
                {
                    message = "MongoDB connection failed."
                });
            }
        }
    }
}
