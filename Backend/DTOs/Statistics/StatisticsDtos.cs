namespace Backend.DTOs.Statistics;

public record MonthlyStatDto(
    int Month,
    int Year,
    decimal TotalIncome,
    decimal TotalExpense,
    decimal Balance
);

public record CategoryStatDto(
    int CategoryId,
    string CategoryName,
    string CategoryIcon,
    string CategoryColor,
    string Type,
    decimal TotalAmount,
    int TransactionCount,
    double Percentage
);

public record DashboardDto(
    decimal TotalBalance,
    decimal MonthlyIncome,
    decimal MonthlyExpense,
    decimal MonthlyBalance,
    List<MonthlyStatDto> Last6Months,
    List<CategoryStatDto> TopExpenseCategories,
    List<RecentTransactionDto> RecentTransactions,
    int UnreadNotifications
);

public record RecentTransactionDto(
    int Id,
    string? CategoryName,
    string? CategoryIcon,
    string? CategoryColor,
    decimal Amount,
    string Type,
    string? Note,
    DateTime TransactionDate
);

public record IncomeExpenseChartDto(
    List<string> Labels,
    List<decimal> IncomeData,
    List<decimal> ExpenseData
);
