using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Backend.Data;
using Backend.DTOs.Auth;
using Backend.Entities;
using Backend.Interfaces;
using Microsoft.IdentityModel.Tokens;

namespace Backend.Services;

public interface IAuthService
{
    Task<AuthResponseDto?> LoginOrRegisterAsync(LoginRequestDto dto);
    Task<UserProfileDto?> GetProfileAsync(int userId);
    Task<UserProfileDto?> UpdateProfileAsync(int userId, UpdateProfileDto dto);
}

public class AuthService : IAuthService
{
    private readonly IUserRepository _userRepo;
    private readonly IConfiguration _config;
    private readonly AppDbContext _context;

    public AuthService(IUserRepository userRepo, IConfiguration config, AppDbContext context)
    {
        _userRepo = userRepo;
        _config = config;
        _context = context;
    }

    public async Task<AuthResponseDto?> LoginOrRegisterAsync(LoginRequestDto dto)
    {
        var user = await _userRepo.GetByFirebaseUidAsync(dto.FirebaseUid);
        bool isNewUser = false;

        if (user == null)
        {
            // Register new user
            user = new User
            {
                FirebaseUid = dto.FirebaseUid,
                Email = dto.Email,
                FullName = dto.FullName,
                AvatarUrl = dto.AvatarUrl,
                Currency = "VND"
            };
            user = await _userRepo.CreateAsync(user);
            isNewUser = true;
        }
        else
        {
            // Update avatar if changed
            if (dto.AvatarUrl != null && user.AvatarUrl != dto.AvatarUrl)
            {
                user.AvatarUrl = dto.AvatarUrl;
                user = await _userRepo.UpdateAsync(user);
            }
        }

        if (isNewUser)
        {
            try
            {
                await SeedUserDataAsync(user.Id);
            }
            catch (Exception ex)
            {
                // Log and swallow seeding errors to prevent registration failure
                Serilog.Log.Error(ex, "Failed to seed default data for new user {UserId}", user.Id);
            }
        }

        var token = GenerateJwtToken(user);
        var expires = DateTime.UtcNow.AddDays(30);

        return new AuthResponseDto(
            token,
            expires,
            MapToProfileDto(user)
        );
    }

    private async Task SeedUserDataAsync(int userId)
    {
        // 1. Seed Categories
        var categories = new List<Category>
        {
            new Category { UserId = userId, Name = "Ăn uống", Icon = "restaurant", Color = "#F97316", Type = CategoryType.Expense, IsDefault = true },
            new Category { UserId = userId, Name = "Di chuyển", Icon = "directions_car", Color = "#3B82F6", Type = CategoryType.Expense, IsDefault = true },
            new Category { UserId = userId, Name = "Mua sắm", Icon = "shopping_bag", Color = "#EC4899", Type = CategoryType.Expense, IsDefault = true },
            new Category { UserId = userId, Name = "Giải trí", Icon = "movie", Color = "#8B5CF6", Type = CategoryType.Expense, IsDefault = true },
            new Category { UserId = userId, Name = "Sức khỏe", Icon = "local_hospital", Color = "#10B981", Type = CategoryType.Expense, IsDefault = true },
            new Category { UserId = userId, Name = "Hóa đơn", Icon = "receipt_long", Color = "#EF4444", Type = CategoryType.Expense, IsDefault = true },
            new Category { UserId = userId, Name = "Giáo dục", Icon = "school", Color = "#F59E0B", Type = CategoryType.Expense, IsDefault = true },
            new Category { UserId = userId, Name = "Lương", Icon = "account_balance_wallet", Color = "#10B981", Type = CategoryType.Income, IsDefault = true },
            new Category { UserId = userId, Name = "Thưởng", Icon = "stars", Color = "#F59E0B", Type = CategoryType.Income, IsDefault = true },
            new Category { UserId = userId, Name = "Đầu tư", Icon = "trending_up", Color = "#6366F1", Type = CategoryType.Income, IsDefault = true }
        };
        
        _context.Categories.AddRange(categories);
        await _context.SaveChangesAsync();

        // Find created category IDs for seeding transactions/budgets
        var foodCat = categories.First(c => c.Name == "Ăn uống");
        var transportCat = categories.First(c => c.Name == "Di chuyển");
        var shopCat = categories.First(c => c.Name == "Mua sắm");
        var entertainmentCat = categories.First(c => c.Name == "Giải trí");
        var billsCat = categories.First(c => c.Name == "Hóa đơn");
        var salaryCat = categories.First(c => c.Name == "Lương");
        var bonusCat = categories.First(c => c.Name == "Thưởng");

        // 2. Seed Transactions
        var now = DateTime.UtcNow;
        var transactions = new List<Transaction>
        {
            new Transaction { UserId = userId, CategoryId = salaryCat.Id, Amount = 15000000, Type = TransactionType.Income, Note = "Lương tháng này", TransactionDate = now.AddDays(-15), CreatedAt = now.AddDays(-15) },
            new Transaction { UserId = userId, CategoryId = foodCat.Id, Amount = 150000, Type = TransactionType.Expense, Note = "Ăn trưa với đồng nghiệp", TransactionDate = now.AddDays(-10), CreatedAt = now.AddDays(-10) },
            new Transaction { UserId = userId, CategoryId = transportCat.Id, Amount = 200000, Type = TransactionType.Expense, Note = "Đổ xăng xe máy", TransactionDate = now.AddDays(-9), CreatedAt = now.AddDays(-9) },
            new Transaction { UserId = userId, CategoryId = shopCat.Id, Amount = 500000, Type = TransactionType.Expense, Note = "Mua quần áo mới", TransactionDate = now.AddDays(-8), CreatedAt = now.AddDays(-8) },
            new Transaction { UserId = userId, CategoryId = bonusCat.Id, Amount = 2000000, Type = TransactionType.Income, Note = "Thưởng hiệu quả công việc", TransactionDate = now.AddDays(-5), CreatedAt = now.AddDays(-5) },
            new Transaction { UserId = userId, CategoryId = billsCat.Id, Amount = 800000, Type = TransactionType.Expense, Note = "Thanh toán hóa đơn điện nước", TransactionDate = now.AddDays(-3), CreatedAt = now.AddDays(-3) },
            new Transaction { UserId = userId, CategoryId = foodCat.Id, Amount = 300000, Type = TransactionType.Expense, Note = "Ăn tối gia đình", TransactionDate = now.AddDays(-1), CreatedAt = now.AddDays(-1) },
            new Transaction { UserId = userId, CategoryId = entertainmentCat.Id, Amount = 250000, Type = TransactionType.Expense, Note = "Xem phim cuối tuần", TransactionDate = now, CreatedAt = now }
        };
        _context.Transactions.AddRange(transactions);

        // 3. Seed Budgets
        var budgets = new List<Budget>
        {
            new Budget { UserId = userId, CategoryId = foodCat.Id, Name = "Ngân sách ăn uống", LimitAmount = 3000000, Month = now.Month, Year = now.Year, CreatedAt = now },
            new Budget { UserId = userId, CategoryId = shopCat.Id, Name = "Ngân sách mua sắm", LimitAmount = 2000000, Month = now.Month, Year = now.Year, CreatedAt = now }
        };
        _context.Budgets.AddRange(budgets);

        // 4. Seed Savings Goal
        var goal = new SavingsGoal
        {
            UserId = userId,
            GoalName = "Mua laptop mới",
            TargetAmount = 30000000,
            CurrentAmount = 5000000,
            Deadline = new DateTime(now.Year + 1, 12, 31, 0, 0, 0, DateTimeKind.Utc),
            Icon = "laptop",
            Color = "#6366F1",
            CreatedAt = now
        };
        _context.SavingsGoals.Add(goal);

        await _context.SaveChangesAsync();
    }

    public async Task<UserProfileDto?> GetProfileAsync(int userId)
    {
        var user = await _userRepo.GetByIdAsync(userId);
        return user == null ? null : MapToProfileDto(user);
    }

    public async Task<UserProfileDto?> UpdateProfileAsync(int userId, UpdateProfileDto dto)
    {
        var user = await _userRepo.GetByIdAsync(userId);
        if (user == null) return null;

        user.FullName = dto.FullName;
        user.AvatarUrl = dto.AvatarUrl ?? user.AvatarUrl;
        user.Currency = dto.Currency;
        user = await _userRepo.UpdateAsync(user);

        return MapToProfileDto(user);
    }

    private string GenerateJwtToken(User user)
    {
        var jwtSettings = _config.GetSection("JwtSettings");
        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSettings["SecretKey"]!));
        var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

        var claims = new[]
        {
            new Claim(ClaimTypes.NameIdentifier, user.Id.ToString()),
            new Claim(ClaimTypes.Email, user.Email),
            new Claim(ClaimTypes.Name, user.FullName),
            new Claim("firebase_uid", user.FirebaseUid),
            new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString())
        };

        var token = new JwtSecurityToken(
            issuer: jwtSettings["Issuer"],
            audience: jwtSettings["Audience"],
            claims: claims,
            expires: DateTime.UtcNow.AddDays(30),
            signingCredentials: creds
        );

        return new JwtSecurityTokenHandler().WriteToken(token);
    }

    private static UserProfileDto MapToProfileDto(User user) => new(
        user.Id, user.FirebaseUid, user.FullName,
        user.Email, user.AvatarUrl, user.Currency, user.CreatedAt
    );
}
