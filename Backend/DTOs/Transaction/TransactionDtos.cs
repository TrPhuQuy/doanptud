using Backend.Entities;

namespace Backend.DTOs.Transaction;

public record CreateTransactionDto(
    int? CategoryId,
    decimal Amount,
    string Type, // "Income" or "Expense"
    string? Note,
    string? ReceiptImageUrl,
    DateTime TransactionDate
);

public record UpdateTransactionDto(
    int? CategoryId,
    decimal Amount,
    string Type,
    string? Note,
    string? ReceiptImageUrl,
    DateTime TransactionDate
);

public record TransactionDto(
    int Id,
    int UserId,
    int? CategoryId,
    string? CategoryName,
    string? CategoryIcon,
    string? CategoryColor,
    decimal Amount,
    string Type,
    string? Note,
    string? ReceiptImageUrl,
    DateTime TransactionDate,
    DateTime CreatedAt
);
