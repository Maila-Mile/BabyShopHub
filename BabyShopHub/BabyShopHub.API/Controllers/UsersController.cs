
using BabyShopHub.API.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using MongoDB.Driver;
using System.Security.Claims;
using MongoDB.Bson;

namespace BabyShopHub.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize(Roles = "Admin")]
    public class UsersController : ControllerBase
    {
        private readonly IMongoCollection<User> _users;

        public UsersController(IMongoDatabase database)
        {
            _users = database.GetCollection<User>("Users");
        }

        [HttpGet]
        public async Task<IActionResult> GetUsers()
        {
            var users = await _users
                .Find(_ => true)
                .SortByDescending(u => u.CreatedAt)
                .ToListAsync();

            var response = users.Select(user => new UserResponse
            {
                Id = user.Id,
                FullName = user.FullName,
                Email = user.Email,
                Role = user.Role,
                CreatedAt = user.CreatedAt
            }).ToList();

            return Ok(response);
        }

        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateUser(
        string id,
         [FromBody] UserUpdateRequest request)
        {
            if (!ObjectId.TryParse(id, out _))
                return BadRequest(new { message = "Invalid user ID." });

            var email = request.Email.Trim().ToLowerInvariant();
            var fullName = request.FullName.Trim();
            var role = request.Role.Trim();

            if (string.IsNullOrWhiteSpace(fullName))
                return BadRequest(new { message = "Name is required." });

            if (role != "User" && role != "Admin")
                return BadRequest(new { message = "Invalid role." });

            var user = await _users.Find(u => u.Id == id).FirstOrDefaultAsync();

            if (user == null)
                return NotFound(new { message = "User not found." });

            // Prevent changing your own admin role.
            var currentUserId = User.FindFirstValue(ClaimTypes.NameIdentifier);

            if (currentUserId == id && role != "Admin")
                return BadRequest(new { message = "You cannot remove your own admin role." });

            // Check whether another account uses this email.
            var duplicateEmail = await _users.Find(
                u => u.Email == email && u.Id != id
            ).FirstOrDefaultAsync();

            if (duplicateEmail != null)
                return BadRequest(new { message = "Email is already registered." });

            // Prevent removing the last administrator.
            if (user.Role == "Admin" && role != "Admin")
            {
                var adminCount = await _users.CountDocumentsAsync(
                    u => u.Role == "Admin"
                );

                if (adminCount <= 1)
                    return BadRequest(new { message = "Cannot remove the last administrator." });
            }

            var update = Builders<User>.Update
                .Set(u => u.FullName, fullName)
                .Set(u => u.Email, email)
                .Set(u => u.Role, role);

            await _users.UpdateOneAsync(u => u.Id == id, update);

            return Ok(new { message = "User updated successfully!" });
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteUser(string id)
        {
            if (!ObjectId.TryParse(id, out _))
                return BadRequest(new { message = "Invalid user ID." });

            var user = await _users.Find(u => u.Id == id).FirstOrDefaultAsync();

            if (user == null)
                return NotFound(new { message = "User not found." });

            var currentUserId = User.FindFirstValue(ClaimTypes.NameIdentifier);

            // Prevent an administrator from deleting their own account.
            if (currentUserId == id)
                return BadRequest(new { message = "You cannot delete your own account." });

            // Prevent deleting the last administrator.
            if (user.Role == "Admin")
            {
                var adminCount = await _users.CountDocumentsAsync(
                    u => u.Role == "Admin"
                );

                if (adminCount <= 1)
                    return BadRequest(new { message = "Cannot delete the last administrator." });
            }

            await _users.DeleteOneAsync(u => u.Id == id);

            return Ok(new { message = "User deleted successfully!" });
        }
    }
}
