
using System.ComponentModel.DataAnnotations;

namespace BabyShopHub.API.Models
{
    public class ProductRequest
    {
        [Required]
        public string Name { get; set; } = string.Empty;

        [Required]
        public string Brand { get; set; } = string.Empty;

        [Required]
        public string Category { get; set; } = string.Empty;

        public string Description { get; set; } = string.Empty;

        [Range(0.01, 10000000)]
        public decimal Price { get; set; }

        [Range(0, 1000000)]
        public int Stock { get; set; }

        public string ImageUrl { get; set; } = string.Empty;
    }
}
