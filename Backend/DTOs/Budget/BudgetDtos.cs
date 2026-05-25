namespace Backend.DTOs.Budget;

public record CreateBudgetDto(
    int? CategoryId,
    string Name,
    decimal LimitAmount,
    int Month,
    int Year
);

public record UpdateBudgetDto(
    string Name,
    decimal LimitAmount
);

public record BudgetDto(
    int Id,
    int UserId,
    int? CategoryId,
    string? CategoryName,
    string? CategoryIcon,
    string? CategoryColor,
    string Name,
    decimal LimitAmount,
    decimal SpentAmount,
    decimal RemainingAmount,
    double PercentageUsed,
    int Month,
    int Year,
    DateTime CreatedAt
);

public record CreateSavingsGoalDto(
    string GoalName,
    decimal TargetAmount,
    decimal CurrentAmount,
    DateTime? Deadline,
    string? Icon,
    string? Color
);

public record UpdateSavingsGoalDto(
    string GoalName,
    decimal TargetAmount,
    decimal CurrentAmount,
    DateTime? Deadline
);

public record SavingsGoalDto(
    int Id,
    int UserId,
    string GoalName,
    decimal TargetAmount,
    decimal CurrentAmount,
    decimal RemainingAmount,
    double PercentageCompleted,
    DateTime? Deadline,
    string? Icon,
    string? Color,
    bool IsCompleted,
    DateTime CreatedAt
);
