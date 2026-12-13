
using Microsoft.AspNetCore.Mvc;
using MongoDB.Driver;
using BabyShopHub.API.Models;
using BabyShopHub.API.Services;
using Microsoft.AspNetCore.Authorization;
using System.Security.Claims;

namespace BabyShopHub.API.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class AuthController : ControllerBase
    {
        private readonly IMongoCollection<User> _users;
        private readonly JwtService _jwtService;

        public AuthController(MongoDBService mongoDBService, JwtService jwtService)
        {
            _users = mongoDBService.Database.GetCollection<User>("Users");

            _jwtService = jwtService;
        }

        [HttpPost("register")]
        public async Task<IActionResult> Register(
            RegisterRequest request)
        {
            var email = request.Email.Trim().ToLowerInvariant();

            var existingUser = await _users
                .Find(u => u.Email == email)
                .FirstOrDefaultAsync();

            if (existingUser != null)
            {
                return BadRequest(new
                {
                    message = "Email is already registered."
                });
            }

            var user = new User
            {
                FullName = request.FullName.Trim(),
                Email = email,
                PasswordHash = BCrypt.Net.BCrypt.HashPassword(
                    request.Password
                ),
                Role = "User",
                CreatedAt = DateTime.UtcNow
            };

            await _users.InsertOneAsync(user);

            return Ok(new
            {
                message = "Registration successful!",
                user = new
                {
                    user.Id,
                    user.FullName,
                    user.Email,
                    user.Role
                }
            });
        }

        [HttpPost("login")]
        public async Task<IActionResult> Login(LoginRequest request)
        {
            var email = request.Email.Trim().ToLowerInvariant();

            var user = await _users
                .Find(u => u.Email == email)
                .FirstOrDefaultAsync();

            if (user == null)
            {
                return Unauthorized(new
                {
                    message = "Invalid email or password."
                });
            }

            bool passwordValid = BCrypt.Net.BCrypt.Verify(
                request.Password,
                user.PasswordHash
            );

            if (!passwordValid)
            {
                return Unauthorized(new
                {
                    message = "Invalid email or password."
                });
            }

            var token = _jwtService.GenerateToken(
                user.Id!,
                user.Email,
                user.Role
            );

            return Ok(new
            {
                message = "Login successful!",
                token = token,
                user = new
                {
                    user.Id,
                    user.FullName,
                    user.Email,
                    user.Role
                }
            });
        }


        [Authorize]
        [HttpGet("profile")]
        public async Task<IActionResult> GetProfile()
        {
            var userId = User.FindFirstValue(
                ClaimTypes.NameIdentifier
            );

            var user = await _users
                .Find(u => u.Id == userId)
                .FirstOrDefaultAsync();

            if (user == null)
            {
                return NotFound(new
                {
                    message = "User not found."
                });
            }

            return Ok(new
            {
                user.Id,
                user.FullName,
                user.Email,
                user.Role
            });
        }

    }
}
