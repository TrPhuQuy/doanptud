using System;
using System.ComponentModel.DataAnnotations;

namespace Backend.DTOs.Transaction;

public class TransactionQueryParams
{
    private const int MaxPageSize = 100;
    private int _pageSize = 20;

    /// <summary>
    /// Page number (1‑based).
    /// </summary>
    [Range(1, int.MaxValue)]
    public int Page { get; set; } = 1;

    /// <summary>
    /// Number of items per page. Capped at 100.
    /// </summary>
    [Range(1, MaxPageSize)]
    public int PageSize
    {
        get => _pageSize;
        set => _pageSize = (value > MaxPageSize) ? MaxPageSize : value;
    }

    public string? Search { get; set; }
    public int? CategoryId { get; set; }
    public string? Type { get; set; } // "Income" or "Expense"
    public DateTime? FromDate { get; set; }
    public DateTime? ToDate { get; set; }
    public string? SortBy { get; set; }
    public bool Descending { get; set; } = false;
}
