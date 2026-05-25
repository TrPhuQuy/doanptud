using Backend.Data;
using Backend.Entities;
using Backend.Helpers;
using Backend.Interfaces;
using Backend.DTOs.Transaction;
using Microsoft.EntityFrameworkCore;

namespace Backend.Repositories;

public class UserRepository : IUserRepository
{
    private readonly AppDbContext _context;

    public UserRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<User?> GetByIdAsync(int id) =>
        await _context.Users.FindAsync(id);

    public async Task<User?> GetByFirebaseUidAsync(string firebaseUid) =>
        await _context.Users.FirstOrDefaultAsync(u => u.FirebaseUid == firebaseUid);

    public async Task<User?> GetByEmailAsync(string email) =>
        await _context.Users.FirstOrDefaultAsync(u => u.Email == email);

    public async Task<User> CreateAsync(User user)
    {
        _context.Users.Add(user);
        await _context.SaveChangesAsync();
        return user;
    }

    public async Task<User> UpdateAsync(User user)
    {
        user.UpdatedAt = DateTime.UtcNow;
        _context.Users.Update(user);
        await _context.SaveChangesAsync();
        return user;
    }

    public async Task<bool> ExistsAsync(string firebaseUid) =>
        await _context.Users.AnyAsync(u => u.FirebaseUid == firebaseUid);
}

public class CategoryRepository : ICategoryRepository
{
    private readonly AppDbContext _context;

    public CategoryRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<List<Category>> GetByUserIdAsync(int userId, CategoryType? type = null)
    {
        var query = _context.Categories.Where(c => c.UserId == userId);
        if (type.HasValue) query = query.Where(c => c.Type == type.Value);
        return await query.OrderBy(c => c.Name).ToListAsync();
    }

    public async Task<Category?> GetByIdAsync(int id, int userId) =>
        await _context.Categories.FirstOrDefaultAsync(c => c.Id == id && c.UserId == userId);

    public async Task<Category> CreateAsync(Category category)
    {
        _context.Categories.Add(category);
        await _context.SaveChangesAsync();
        return category;
    }

    public async Task<Category> UpdateAsync(Category category)
    {
        _context.Categories.Update(category);
        await _context.SaveChangesAsync();
        return category;
    }

    public async Task<bool> DeleteAsync(int id, int userId)
    {
        var category = await GetByIdAsync(id, userId);
        if (category == null) return false;
        _context.Categories.Remove(category);
        await _context.SaveChangesAsync();
        return true;
    }
}

public class TransactionRepository : ITransactionRepository
{
    private readonly AppDbContext _context;

    public TransactionRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<PagedResult<Transaction>> GetPagedAsync(int userId, TransactionQueryParams q)
    {
        var query = _context.Transactions
            .Include(t => t.Category)
            .Where(t => t.UserId == userId);

        // Filtering
        if (!string.IsNullOrWhiteSpace(q.Search))
            query = query.Where(t => t.Note != null && t.Note.Contains(q.Search));

        if (q.CategoryId.HasValue)
            query = query.Where(t => t.CategoryId == q.CategoryId.Value);

        if (!string.IsNullOrWhiteSpace(q.Type) && Enum.TryParse<TransactionType>(q.Type, out var type))
            query = query.Where(t => t.Type == type);

        if (q.FromDate.HasValue)
            query = query.Where(t => t.TransactionDate >= q.FromDate.Value);

        if (q.ToDate.HasValue)
            query = query.Where(t => t.TransactionDate <= q.ToDate.Value);

        // Sorting
        query = q.SortBy switch
        {
            "Amount" => q.Descending ? query.OrderByDescending(t => t.Amount) : query.OrderBy(t => t.Amount),
            _ => q.Descending ? query.OrderByDescending(t => t.TransactionDate) : query.OrderBy(t => t.TransactionDate)
        };

        var totalCount = await query.CountAsync();

        var items = await query
            .Skip((q.Page - 1) * q.PageSize)
            .Take(q.PageSize)
            .ToListAsync();

        return new PagedResult<Transaction>
        {
            Items = items,
            TotalCount = totalCount,
            Page = q.Page,
            PageSize = q.PageSize
        };
    }

    public async Task<Transaction?> GetByIdAsync(int id, int userId) =>
        await _context.Transactions.Include(t => t.Category)
            .FirstOrDefaultAsync(t => t.Id == id && t.UserId == userId);

    public async Task<List<Transaction>> GetRecentAsync(int userId, int count = 10) =>
        await _context.Transactions.Include(t => t.Category)
            .Where(t => t.UserId == userId)
            .OrderByDescending(t => t.TransactionDate)
            .Take(count)
            .ToListAsync();

    public async Task<Transaction> CreateAsync(Transaction transaction)
    {
        _context.Transactions.Add(transaction);
        await _context.SaveChangesAsync();
        return transaction;
    }

    public async Task<Transaction> UpdateAsync(Transaction transaction)
    {
        transaction.UpdatedAt = DateTime.UtcNow;
        _context.Transactions.Update(transaction);
        await _context.SaveChangesAsync();
        return transaction;
    }

    public async Task<bool> DeleteAsync(int id, int userId)
    {
        var transaction = await _context.Transactions
            .FirstOrDefaultAsync(t => t.Id == id && t.UserId == userId);
        if (transaction == null) return false;
        _context.Transactions.Remove(transaction);
        await _context.SaveChangesAsync();
        return true;
    }

    public async Task<decimal> GetTotalByTypeAsync(int userId, TransactionType type, int month, int year) =>
        await _context.Transactions
            .Where(t => t.UserId == userId && t.Type == type &&
                        t.TransactionDate.Month == month && t.TransactionDate.Year == year)
            .SumAsync(t => (decimal?)t.Amount) ?? 0;
}

public class BudgetRepository : IBudgetRepository
{
    private readonly AppDbContext _context;

    public BudgetRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<List<Budget>> GetByUserIdAsync(int userId, int month, int year) =>
        await _context.Budgets.Include(b => b.Category)
            .Where(b => b.UserId == userId && b.Month == month && b.Year == year)
            .ToListAsync();

    public async Task<Budget?> GetByIdAsync(int id, int userId) =>
        await _context.Budgets.Include(b => b.Category)
            .FirstOrDefaultAsync(b => b.Id == id && b.UserId == userId);

    public async Task<Budget> CreateAsync(Budget budget)
    {
        _context.Budgets.Add(budget);
        await _context.SaveChangesAsync();
        return budget;
    }

    public async Task<Budget> UpdateAsync(Budget budget)
    {
        _context.Budgets.Update(budget);
        await _context.SaveChangesAsync();
        return budget;
    }

    public async Task<bool> DeleteAsync(int id, int userId)
    {
        var budget = await GetByIdAsync(id, userId);
        if (budget == null) return false;
        _context.Budgets.Remove(budget);
        await _context.SaveChangesAsync();
        return true;
    }
}

public class SavingsGoalRepository : ISavingsGoalRepository
{
    private readonly AppDbContext _context;

    public SavingsGoalRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<List<SavingsGoal>> GetByUserIdAsync(int userId) =>
        await _context.SavingsGoals.Where(sg => sg.UserId == userId)
            .OrderByDescending(sg => sg.CreatedAt).ToListAsync();

    public async Task<SavingsGoal?> GetByIdAsync(int id, int userId) =>
        await _context.SavingsGoals.FirstOrDefaultAsync(sg => sg.Id == id && sg.UserId == userId);

    public async Task<SavingsGoal> CreateAsync(SavingsGoal goal)
    {
        _context.SavingsGoals.Add(goal);
        await _context.SaveChangesAsync();
        return goal;
    }

    public async Task<SavingsGoal> UpdateAsync(SavingsGoal goal)
    {
        goal.UpdatedAt = DateTime.UtcNow;
        _context.SavingsGoals.Update(goal);
        await _context.SaveChangesAsync();
        return goal;
    }

    public async Task<bool> DeleteAsync(int id, int userId)
    {
        var goal = await GetByIdAsync(id, userId);
        if (goal == null) return false;
        _context.SavingsGoals.Remove(goal);
        await _context.SaveChangesAsync();
        return true;
    }
}

public class NotificationRepository : INotificationRepository
{
    private readonly AppDbContext _context;

    public NotificationRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<List<Notification>> GetByUserIdAsync(int userId, bool unreadOnly = false)
    {
        var query = _context.Notifications.Where(n => n.UserId == userId);
        if (unreadOnly) query = query.Where(n => !n.IsRead);
        return await query.OrderByDescending(n => n.CreatedAt).ToListAsync();
    }

    public async Task<Notification> CreateAsync(Notification notification)
    {
        _context.Notifications.Add(notification);
        await _context.SaveChangesAsync();
        return notification;
    }

    public async Task<bool> MarkAsReadAsync(int id, int userId)
    {
        var notification = await _context.Notifications
            .FirstOrDefaultAsync(n => n.Id == id && n.UserId == userId);
        if (notification == null) return false;
        notification.IsRead = true;
        await _context.SaveChangesAsync();
        return true;
    }

    public async Task<bool> MarkAllAsReadAsync(int userId)
    {
        var notifications = await _context.Notifications
            .Where(n => n.UserId == userId && !n.IsRead).ToListAsync();
        notifications.ForEach(n => n.IsRead = true);
        await _context.SaveChangesAsync();
        return true;
    }

    public async Task<int> GetUnreadCountAsync(int userId) =>
        await _context.Notifications.CountAsync(n => n.UserId == userId && !n.IsRead);
}
