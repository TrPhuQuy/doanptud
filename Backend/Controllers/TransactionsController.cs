using System.Security.Claims;
using Backend.DTOs.Transaction;
using Backend.Entities;
using Backend.Helpers;
using Backend.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Backend.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class TransactionsController : ControllerBase
{
    private readonly ITransactionRepository _transactionRepo;

    public TransactionsController(ITransactionRepository transactionRepo)
    {
        _transactionRepo = transactionRepo;
    }

    /// <summary>
    /// Get paginated list of transactions with optional filtering and search.
    /// Query params: page, pageSize, search, categoryId, type (Income/Expense), fromDate, toDate, sortBy, descending
    /// </summary>
    [HttpGet]
    public async Task<ActionResult<ApiResponse<PagedResult<TransactionDto>>>> GetAll([FromQuery] Backend.DTOs.Transaction.TransactionQueryParams queryParams)
    {
        var userId = GetUserId();
        var result = await _transactionRepo.GetPagedAsync(userId, queryParams);
        var dtos = new PagedResult<TransactionDto>
        {
            Items = result.Items.Select(MapToDto).ToList(),
            TotalCount = result.TotalCount,
            Page = result.Page,
            PageSize = result.PageSize
        };
        return Ok(ApiResponse<PagedResult<TransactionDto>>.Ok(dtos));
    }

    /// <summary>Get recent transactions (last 10 by default)</summary>
    [HttpGet("recent")]
    public async Task<ActionResult<ApiResponse<List<TransactionDto>>>> GetRecent([FromQuery] int count = 10)
    {
        var userId = GetUserId();
        var transactions = await _transactionRepo.GetRecentAsync(userId, count);
        return Ok(ApiResponse<List<TransactionDto>>.Ok(transactions.Select(MapToDto).ToList()));
    }

    /// <summary>Get a single transaction by ID</summary>
    [HttpGet("{id}")]
    public async Task<ActionResult<ApiResponse<TransactionDto>>> GetById(int id)
    {
        var userId = GetUserId();
        var transaction = await _transactionRepo.GetByIdAsync(id, userId);
        if (transaction == null) return NotFound(ApiResponse<TransactionDto>.Fail("Transaction not found."));
        return Ok(ApiResponse<TransactionDto>.Ok(MapToDto(transaction)));
    }

    /// <summary>Create a new transaction (income or expense)</summary>
    [HttpPost]
    public async Task<ActionResult<ApiResponse<TransactionDto>>> Create([FromBody] CreateTransactionDto dto)
    {
        var userId = GetUserId();
        if (!Enum.TryParse<TransactionType>(dto.Type, out var transactionType))
            return BadRequest(ApiResponse<TransactionDto>.Fail("Invalid type. Use 'Income' or 'Expense'."));

        var transaction = new Transaction
        {
            UserId = userId,
            CategoryId = dto.CategoryId,
            Amount = dto.Amount,
            Type = transactionType,
            Note = dto.Note,
            ReceiptImageUrl = dto.ReceiptImageUrl,
            TransactionDate = dto.TransactionDate
        };

        var created = await _transactionRepo.CreateAsync(transaction);
        return CreatedAtAction(nameof(GetById), new { id = created.Id },
            ApiResponse<TransactionDto>.Ok(MapToDto(created), "Transaction created."));
    }

    /// <summary>Update an existing transaction</summary>
    [HttpPut("{id}")]
    public async Task<ActionResult<ApiResponse<TransactionDto>>> Update(int id, [FromBody] UpdateTransactionDto dto)
    {
        var userId = GetUserId();
        var transaction = await _transactionRepo.GetByIdAsync(id, userId);
        if (transaction == null) return NotFound(ApiResponse<TransactionDto>.Fail("Transaction not found."));

        if (!Enum.TryParse<TransactionType>(dto.Type, out var transactionType))
            return BadRequest(ApiResponse<TransactionDto>.Fail("Invalid type. Use 'Income' or 'Expense'."));

        transaction.CategoryId = dto.CategoryId;
        transaction.Amount = dto.Amount;
        transaction.Type = transactionType;
        transaction.Note = dto.Note;
        transaction.ReceiptImageUrl = dto.ReceiptImageUrl;
        transaction.TransactionDate = dto.TransactionDate;

        var updated = await _transactionRepo.UpdateAsync(transaction);
        return Ok(ApiResponse<TransactionDto>.Ok(MapToDto(updated), "Transaction updated."));
    }

    /// <summary>Delete a transaction</summary>
    [HttpDelete("{id}")]
    public async Task<ActionResult<ApiResponse<bool>>> Delete(int id)
    {
        var userId = GetUserId();
        var success = await _transactionRepo.DeleteAsync(id, userId);
        if (!success) return NotFound(ApiResponse<bool>.Fail("Transaction not found."));
        return Ok(ApiResponse<bool>.Ok(true, "Transaction deleted."));
    }

    private static TransactionDto MapToDto(Transaction t) => new(
        t.Id, t.UserId, t.CategoryId,
        t.Category?.Name, t.Category?.Icon, t.Category?.Color,
        t.Amount, t.Type.ToString(), t.Note,
        t.ReceiptImageUrl, t.TransactionDate, t.CreatedAt
    );

    private int GetUserId() =>
        int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
}
