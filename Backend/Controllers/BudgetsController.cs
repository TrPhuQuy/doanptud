using System.Security.Claims;
using Backend.DTOs.Budget;
using Backend.Entities;
using Backend.Helpers;
using Backend.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Backend.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class BudgetsController : ControllerBase
{
    private readonly IBudgetRepository _budgetRepo;
    private readonly ITransactionRepository _transactionRepo;

    public BudgetsController(IBudgetRepository budgetRepo, ITransactionRepository transactionRepo)
    {
        _budgetRepo = budgetRepo;
        _transactionRepo = transactionRepo;
    }

    /// <summary>Get all budgets for current month/year</summary>
    [HttpGet]
    public async Task<ActionResult<ApiResponse<List<BudgetDto>>>> GetAll([FromQuery] int? month, [FromQuery] int? year)
    {
        var userId = GetUserId();
        var now = DateTime.UtcNow;
        var m = month ?? now.Month;
        var y = year ?? now.Year;

        var budgets = await _budgetRepo.GetByUserIdAsync(userId, m, y);
        var dtos = new List<BudgetDto>();

        foreach (var budget in budgets)
        {
            var spent = budget.CategoryId.HasValue
                ? await _transactionRepo.GetTotalByTypeAsync(userId, TransactionType.Expense, m, y)
                : 0;
            dtos.Add(MapToDto(budget, spent));
        }

        return Ok(ApiResponse<List<BudgetDto>>.Ok(dtos));
    }

    /// <summary>Get a budget by ID</summary>
    [HttpGet("{id}")]
    public async Task<ActionResult<ApiResponse<BudgetDto>>> GetById(int id)
    {
        var userId = GetUserId();
        var budget = await _budgetRepo.GetByIdAsync(id, userId);
        if (budget == null) return NotFound(ApiResponse<BudgetDto>.Fail("Budget not found."));

        var spent = budget.CategoryId.HasValue
            ? await _transactionRepo.GetTotalByTypeAsync(userId, TransactionType.Expense, budget.Month, budget.Year)
            : 0;

        return Ok(ApiResponse<BudgetDto>.Ok(MapToDto(budget, spent)));
    }

    /// <summary>Create a new budget</summary>
    [HttpPost]
    public async Task<ActionResult<ApiResponse<BudgetDto>>> Create([FromBody] CreateBudgetDto dto)
    {
        var userId = GetUserId();
        var budget = new Budget
        {
            UserId = userId,
            CategoryId = dto.CategoryId,
            Name = dto.Name,
            LimitAmount = dto.LimitAmount,
            Month = dto.Month,
            Year = dto.Year
        };

        var created = await _budgetRepo.CreateAsync(budget);
        return CreatedAtAction(nameof(GetById), new { id = created.Id },
            ApiResponse<BudgetDto>.Ok(MapToDto(created, 0), "Budget created."));
    }

    /// <summary>Update a budget</summary>
    [HttpPut("{id}")]
    public async Task<ActionResult<ApiResponse<BudgetDto>>> Update(int id, [FromBody] UpdateBudgetDto dto)
    {
        var userId = GetUserId();
        var budget = await _budgetRepo.GetByIdAsync(id, userId);
        if (budget == null) return NotFound(ApiResponse<BudgetDto>.Fail("Budget not found."));

        budget.Name = dto.Name;
        budget.LimitAmount = dto.LimitAmount;

        var updated = await _budgetRepo.UpdateAsync(budget);
        return Ok(ApiResponse<BudgetDto>.Ok(MapToDto(updated, 0), "Budget updated."));
    }

    /// <summary>Delete a budget</summary>
    [HttpDelete("{id}")]
    public async Task<ActionResult<ApiResponse<bool>>> Delete(int id)
    {
        var userId = GetUserId();
        var success = await _budgetRepo.DeleteAsync(id, userId);
        if (!success) return NotFound(ApiResponse<bool>.Fail("Budget not found."));
        return Ok(ApiResponse<bool>.Ok(true, "Budget deleted."));
    }

    private static BudgetDto MapToDto(Budget b, decimal spent)
    {
        var remaining = b.LimitAmount - spent;
        var percentage = b.LimitAmount > 0 ? Math.Round((double)(spent / b.LimitAmount) * 100, 2) : 0;
        return new BudgetDto(
            b.Id, b.UserId, b.CategoryId,
            b.Category?.Name, b.Category?.Icon, b.Category?.Color,
            b.Name, b.LimitAmount, spent, remaining, percentage,
            b.Month, b.Year, b.CreatedAt
        );
    }

    private int GetUserId() =>
        int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
}
