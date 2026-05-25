namespace Backend.DTOs.Category;

public record CreateCategoryDto(
    string Name,
    string Icon,
    string Color,
    string Type // "Income" or "Expense"
);

public record UpdateCategoryDto(
    string Name,
    string Icon,
    string Color
);

public record CategoryDto(
    int Id,
    int UserId,
    string Name,
    string Icon,
    string Color,
    string Type,
    bool IsDefault,
    DateTime CreatedAt
);
