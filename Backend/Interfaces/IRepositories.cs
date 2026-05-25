using Backend.Entities;
using Backend.Helpers;
using Backend.DTOs.Transaction;

namespace Backend.Interfaces;

public interface IUserRepository
{
    Task<User?> GetByIdAsync(int id);
    Task<User?> GetByFirebaseUidAsync(string firebaseUid);
    Task<User?> GetByEmailAsync(string email);
    Task<User> CreateAsync(User user);
    Task<User> UpdateAsync(User user);
    Task<bool> ExistsAsync(string firebaseUid);
}

public interface ICategoryRepository
{
    Task<List<Category>> GetByUserIdAsync(int userId, CategoryType? type = null);
    Task<Category?> GetByIdAsync(int id, int userId);
    Task<Category> CreateAsync(Category category);
    Task<Category> UpdateAsync(Category category);
    Task<bool> DeleteAsync(int id, int userId);
}

public interface ITransactionRepository
{
    Task<PagedResult<Transaction>> GetPagedAsync(int userId, TransactionQueryParams queryParams);
    Task<Transaction?> GetByIdAsync(int id, int userId);
    Task<List<Transaction>> GetRecentAsync(int userId, int count = 10);
    Task<Transaction> CreateAsync(Transaction transaction);
    Task<Transaction> UpdateAsync(Transaction transaction);
    Task<bool> DeleteAsync(int id, int userId);
    Task<decimal> GetTotalByTypeAsync(int userId, TransactionType type, int month, int year);
}

public interface IBudgetRepository
{
    Task<List<Budget>> GetByUserIdAsync(int userId, int month, int year);
    Task<Budget?> GetByIdAsync(int id, int userId);
    Task<Budget> CreateAsync(Budget budget);
    Task<Budget> UpdateAsync(Budget budget);
    Task<bool> DeleteAsync(int id, int userId);
}

public interface ISavingsGoalRepository
{
    Task<List<SavingsGoal>> GetByUserIdAsync(int userId);
    Task<SavingsGoal?> GetByIdAsync(int id, int userId);
    Task<SavingsGoal> CreateAsync(SavingsGoal goal);
    Task<SavingsGoal> UpdateAsync(SavingsGoal goal);
    Task<bool> DeleteAsync(int id, int userId);
}

public interface INotificationRepository
{
    Task<List<Notification>> GetByUserIdAsync(int userId, bool unreadOnly = false);
    Task<Notification> CreateAsync(Notification notification);
    Task<bool> MarkAsReadAsync(int id, int userId);
    Task<bool> MarkAllAsReadAsync(int userId);
    Task<int> GetUnreadCountAsync(int userId);
}
