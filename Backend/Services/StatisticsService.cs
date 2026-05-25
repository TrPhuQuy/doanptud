using Backend.Data;
using Backend.DTOs.Statistics;
using Backend.Entities;
using Backend.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace Backend.Services;

public interface IStatisticsService
{
    Task<DashboardDto> GetDashboardAsync(int userId);
    Task<List<MonthlyStatDto>> GetLast6MonthsAsync(int userId);
    Task<List<CategoryStatDto>> GetCategoryStatsAsync(int userId, int month, int year, string type);
    Task<IncomeExpenseChartDto> GetIncomeExpenseChartAsync(int userId, int year);
}

public class StatisticsService : IStatisticsService
{
    private readonly AppDbContext _context;
    private readonly INotificationRepository _notificationRepo;

    public StatisticsService(AppDbContext context, INotificationRepository notificationRepo)
    {
        _context = context;
        _notificationRepo = notificationRepo;
    }

    public async Task<DashboardDto> GetDashboardAsync(int userId)
    {
        var now = DateTime.UtcNow;

        var monthlyIncome = await GetMonthTotalAsync(userId, TransactionType.Income, now.Month, now.Year);
        var monthlyExpense = await GetMonthTotalAsync(userId, TransactionType.Expense, now.Month, now.Year);

        var allIncome = await _context.Transactions
            .Where(t => t.UserId == userId && t.Type == TransactionType.Income)
            .SumAsync(t => (decimal?)t.Amount) ?? 0;
        var allExpense = await _context.Transactions
            .Where(t => t.UserId == userId && t.Type == TransactionType.Expense)
            .SumAsync(t => (decimal?)t.Amount) ?? 0;

        var last6Months = await GetLast6MonthsAsync(userId);
        var topExpenses = await GetCategoryStatsAsync(userId, now.Month, now.Year, "Expense");
        var unread = await _notificationRepo.GetUnreadCountAsync(userId);

        var recent = await _context.Transactions
            .Include(t => t.Category)
            .Where(t => t.UserId == userId)
            .OrderByDescending(t => t.TransactionDate)
            .Take(5)
            .Select(t => new RecentTransactionDto(
                t.Id,
                t.Category != null ? t.Category.Name : null,
                t.Category != null ? t.Category.Icon : null,
                t.Category != null ? t.Category.Color : null,
                t.Amount,
                t.Type.ToString(),
                t.Note,
                t.TransactionDate
            ))
            .ToListAsync();

        return new DashboardDto(
            allIncome - allExpense,
            monthlyIncome,
            monthlyExpense,
            monthlyIncome - monthlyExpense,
            last6Months,
            topExpenses.Take(5).ToList(),
            recent,
            unread
        );
    }

    public async Task<List<MonthlyStatDto>> GetLast6MonthsAsync(int userId)
    {
        var result = new List<MonthlyStatDto>();
        var now = DateTime.UtcNow;

        for (int i = 5; i >= 0; i--)
        {
            var date = now.AddMonths(-i);
            var income = await GetMonthTotalAsync(userId, TransactionType.Income, date.Month, date.Year);
            var expense = await GetMonthTotalAsync(userId, TransactionType.Expense, date.Month, date.Year);
            result.Add(new MonthlyStatDto(date.Month, date.Year, income, expense, income - expense));
        }

        return result;
    }

    public async Task<List<CategoryStatDto>> GetCategoryStatsAsync(int userId, int month, int year, string type)
    {
        var transactionType = Enum.Parse<TransactionType>(type);

        var data = await _context.Transactions
            .Include(t => t.Category)
            .Where(t => t.UserId == userId && t.Type == transactionType &&
                        t.TransactionDate.Month == month && t.TransactionDate.Year == year &&
                        t.CategoryId != null)
            .GroupBy(t => new { t.CategoryId, t.Category!.Name, t.Category.Icon, t.Category.Color })
            .Select(g => new
            {
                g.Key.CategoryId,
                g.Key.Name,
                g.Key.Icon,
                g.Key.Color,
                TotalAmount = g.Sum(t => t.Amount),
                TransactionCount = g.Count()
            })
            .OrderByDescending(g => g.TotalAmount)
            .ToListAsync();

        var grandTotal = data.Sum(d => d.TotalAmount);
        if (grandTotal == 0) grandTotal = 1;

        return data.Select(d => new CategoryStatDto(
            d.CategoryId!.Value,
            d.Name,
            d.Icon,
            d.Color,
            type,
            d.TotalAmount,
            d.TransactionCount,
            Math.Round((double)(d.TotalAmount / grandTotal) * 100, 2)
        )).ToList();
    }

    public async Task<IncomeExpenseChartDto> GetIncomeExpenseChartAsync(int userId, int year)
    {
        var labels = new List<string>();
        var incomeData = new List<decimal>();
        var expenseData = new List<decimal>();
        var monthNames = new[] { "T1", "T2", "T3", "T4", "T5", "T6", "T7", "T8", "T9", "T10", "T11", "T12" };

        for (int m = 1; m <= 12; m++)
        {
            labels.Add(monthNames[m - 1]);
            incomeData.Add(await GetMonthTotalAsync(userId, TransactionType.Income, m, year));
            expenseData.Add(await GetMonthTotalAsync(userId, TransactionType.Expense, m, year));
        }

        return new IncomeExpenseChartDto(labels, incomeData, expenseData);
    }

    private async Task<decimal> GetMonthTotalAsync(int userId, TransactionType type, int month, int year) =>
        await _context.Transactions
            .Where(t => t.UserId == userId && t.Type == type &&
                        t.TransactionDate.Month == month && t.TransactionDate.Year == year)
            .SumAsync(t => (decimal?)t.Amount) ?? 0;
}
