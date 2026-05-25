using Backend.Entities;
using Microsoft.EntityFrameworkCore;

namespace Backend.Data;

public class AppDbContext : DbContext
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

    public DbSet<User> Users => Set<User>();
    public DbSet<Category> Categories => Set<Category>();
    public DbSet<Transaction> Transactions => Set<Transaction>();
    public DbSet<Budget> Budgets => Set<Budget>();
    public DbSet<Notification> Notifications => Set<Notification>();
    public DbSet<SavingsGoal> SavingsGoals => Set<SavingsGoal>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // User indexes
        modelBuilder.Entity<User>()
            .HasIndex(u => u.FirebaseUid).IsUnique();
        modelBuilder.Entity<User>()
            .HasIndex(u => u.Email).IsUnique();

        // Category configuration
        modelBuilder.Entity<Category>()
            .HasOne(c => c.User)
            .WithMany(u => u.Categories)
            .HasForeignKey(c => c.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        // Transaction configuration
        modelBuilder.Entity<Transaction>()
            .HasOne(t => t.User)
            .WithMany(u => u.Transactions)
            .HasForeignKey(t => t.UserId)
            .OnDelete(DeleteBehavior.ClientCascade); // avoid multi-cascade-path

        modelBuilder.Entity<Transaction>()
            .HasOne(t => t.Category)
            .WithMany(c => c.Transactions)
            .HasForeignKey(t => t.CategoryId)
            .OnDelete(DeleteBehavior.SetNull);

        // Budget configuration
        modelBuilder.Entity<Budget>()
            .HasOne(b => b.User)
            .WithMany(u => u.Budgets)
            .HasForeignKey(b => b.UserId)
            .OnDelete(DeleteBehavior.ClientCascade); // avoid multi-cascade-path

        modelBuilder.Entity<Budget>()
            .HasOne(b => b.Category)
            .WithMany(c => c.Budgets)
            .HasForeignKey(b => b.CategoryId)
            .OnDelete(DeleteBehavior.SetNull);

        // Notification configuration
        modelBuilder.Entity<Notification>()
            .HasOne(n => n.User)
            .WithMany(u => u.Notifications)
            .HasForeignKey(n => n.UserId)
            .OnDelete(DeleteBehavior.ClientCascade); // avoid multi-cascade-path

        // SavingsGoal configuration
        modelBuilder.Entity<SavingsGoal>()
            .HasOne(sg => sg.User)
            .WithMany(u => u.SavingsGoals)
            .HasForeignKey(sg => sg.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        // Seed default categories
        SeedDefaultData(modelBuilder);
    }

    private static void SeedDefaultData(ModelBuilder modelBuilder)
    {
        // Seed a demo user
        modelBuilder.Entity<User>().HasData(new User
        {
            Id = 1,
            FirebaseUid = "demo_firebase_uid_001",
            FullName = "Người Dùng Demo",
            Email = "demo@expensemanager.com",
            Currency = "VND",
            CreatedAt = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc)
        });

        // Seed default expense categories
        var expenseCategories = new[]
        {
            new Category { Id = 1, UserId = 1, Name = "Ăn uống", Icon = "restaurant", Color = "#F97316", Type = CategoryType.Expense, IsDefault = true, CreatedAt = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc) },
            new Category { Id = 2, UserId = 1, Name = "Di chuyển", Icon = "directions_car", Color = "#3B82F6", Type = CategoryType.Expense, IsDefault = true, CreatedAt = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc) },
            new Category { Id = 3, UserId = 1, Name = "Mua sắm", Icon = "shopping_bag", Color = "#EC4899", Type = CategoryType.Expense, IsDefault = true, CreatedAt = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc) },
            new Category { Id = 4, UserId = 1, Name = "Giải trí", Icon = "movie", Color = "#8B5CF6", Type = CategoryType.Expense, IsDefault = true, CreatedAt = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc) },
            new Category { Id = 5, UserId = 1, Name = "Sức khỏe", Icon = "local_hospital", Color = "#10B981", Type = CategoryType.Expense, IsDefault = true, CreatedAt = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc) },
            new Category { Id = 6, UserId = 1, Name = "Hóa đơn", Icon = "receipt_long", Color = "#EF4444", Type = CategoryType.Expense, IsDefault = true, CreatedAt = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc) },
            new Category { Id = 7, UserId = 1, Name = "Giáo dục", Icon = "school", Color = "#F59E0B", Type = CategoryType.Expense, IsDefault = true, CreatedAt = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc) },
            new Category { Id = 8, UserId = 1, Name = "Lương", Icon = "account_balance_wallet", Color = "#10B981", Type = CategoryType.Income, IsDefault = true, CreatedAt = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc) },
            new Category { Id = 9, UserId = 1, Name = "Thưởng", Icon = "stars", Color = "#F59E0B", Type = CategoryType.Income, IsDefault = true, CreatedAt = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc) },
            new Category { Id = 10, UserId = 1, Name = "Đầu tư", Icon = "trending_up", Color = "#6366F1", Type = CategoryType.Income, IsDefault = true, CreatedAt = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc) },
        };
        modelBuilder.Entity<Category>().HasData(expenseCategories);

        // Seed sample transactions for demo
        modelBuilder.Entity<Transaction>().HasData(
            new Transaction { Id = 1, UserId = 1, CategoryId = 8, Amount = 15000000, Type = TransactionType.Income, Note = "Lương tháng 5", TransactionDate = new DateTime(2026, 5, 1, 0, 0, 0, DateTimeKind.Utc), CreatedAt = new DateTime(2026, 5, 1, 0, 0, 0, DateTimeKind.Utc) },
            new Transaction { Id = 2, UserId = 1, CategoryId = 1, Amount = 150000, Type = TransactionType.Expense, Note = "Ăn trưa", TransactionDate = new DateTime(2026, 5, 5, 0, 0, 0, DateTimeKind.Utc), CreatedAt = new DateTime(2026, 5, 5, 0, 0, 0, DateTimeKind.Utc) },
            new Transaction { Id = 3, UserId = 1, CategoryId = 2, Amount = 200000, Type = TransactionType.Expense, Note = "Đổ xăng", TransactionDate = new DateTime(2026, 5, 6, 0, 0, 0, DateTimeKind.Utc), CreatedAt = new DateTime(2026, 5, 6, 0, 0, 0, DateTimeKind.Utc) },
            new Transaction { Id = 4, UserId = 1, CategoryId = 3, Amount = 500000, Type = TransactionType.Expense, Note = "Mua quần áo", TransactionDate = new DateTime(2026, 5, 8, 0, 0, 0, DateTimeKind.Utc), CreatedAt = new DateTime(2026, 5, 8, 0, 0, 0, DateTimeKind.Utc) },
            new Transaction { Id = 5, UserId = 1, CategoryId = 9, Amount = 2000000, Type = TransactionType.Income, Note = "Thưởng dự án", TransactionDate = new DateTime(2026, 5, 10, 0, 0, 0, DateTimeKind.Utc), CreatedAt = new DateTime(2026, 5, 10, 0, 0, 0, DateTimeKind.Utc) },
            new Transaction { Id = 6, UserId = 1, CategoryId = 6, Amount = 800000, Type = TransactionType.Expense, Note = "Tiền điện nước", TransactionDate = new DateTime(2026, 5, 12, 0, 0, 0, DateTimeKind.Utc), CreatedAt = new DateTime(2026, 5, 12, 0, 0, 0, DateTimeKind.Utc) },
            new Transaction { Id = 7, UserId = 1, CategoryId = 1, Amount = 300000, Type = TransactionType.Expense, Note = "Ăn tối gia đình", TransactionDate = new DateTime(2026, 5, 15, 0, 0, 0, DateTimeKind.Utc), CreatedAt = new DateTime(2026, 5, 15, 0, 0, 0, DateTimeKind.Utc) },
            new Transaction { Id = 8, UserId = 1, CategoryId = 4, Amount = 250000, Type = TransactionType.Expense, Note = "Xem phim", TransactionDate = new DateTime(2026, 5, 17, 0, 0, 0, DateTimeKind.Utc), CreatedAt = new DateTime(2026, 5, 17, 0, 0, 0, DateTimeKind.Utc) }
        );

        // Seed sample budget
        modelBuilder.Entity<Budget>().HasData(
            new Budget { Id = 1, UserId = 1, CategoryId = 1, Name = "Ngân sách ăn uống", LimitAmount = 3000000, Month = 5, Year = 2026, CreatedAt = new DateTime(2026, 5, 1, 0, 0, 0, DateTimeKind.Utc) },
            new Budget { Id = 2, UserId = 1, CategoryId = 3, Name = "Ngân sách mua sắm", LimitAmount = 2000000, Month = 5, Year = 2026, CreatedAt = new DateTime(2026, 5, 1, 0, 0, 0, DateTimeKind.Utc) }
        );

        // Seed savings goal
        modelBuilder.Entity<SavingsGoal>().HasData(
            new SavingsGoal { Id = 1, UserId = 1, GoalName = "Mua laptop mới", TargetAmount = 30000000, CurrentAmount = 5000000, Deadline = new DateTime(2026, 12, 31, 0, 0, 0, DateTimeKind.Utc), Icon = "laptop", Color = "#6366F1", CreatedAt = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc) }
        );
    }
}
