
using System.ComponentModel.DataAnnotations;

namespace BabyShopHub.API.Models
{
    public class UserUpdateRequest
    {
        [Required]
        public string FullName { get; set; } = string.Empty;

        [Required]
        [EmailAddress]
        public string Email { get; set; } = string.Empty;

        [Required]
        public string Role { get; set; } = "User";
    }
}
