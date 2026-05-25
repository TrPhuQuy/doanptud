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
public class SavingsGoalsController : ControllerBase
{
    private readonly ISavingsGoalRepository _goalsRepo;

    public SavingsGoalsController(ISavingsGoalRepository goalsRepo)
    {
        _goalsRepo = goalsRepo;
    }

    [HttpGet]
    public async Task<ActionResult<ApiResponse<List<SavingsGoalDto>>>> GetAll()
    {
        var userId = GetUserId();
        var goals = await _goalsRepo.GetByUserIdAsync(userId);
        return Ok(ApiResponse<List<SavingsGoalDto>>.Ok(goals.Select(MapToDto).ToList()));
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<ApiResponse<SavingsGoalDto>>> GetById(int id)
    {
        var userId = GetUserId();
        var goal = await _goalsRepo.GetByIdAsync(id, userId);
        if (goal == null) return NotFound(ApiResponse<SavingsGoalDto>.Fail("Goal not found."));
        return Ok(ApiResponse<SavingsGoalDto>.Ok(MapToDto(goal)));
    }

    [HttpPost]
    public async Task<ActionResult<ApiResponse<SavingsGoalDto>>> Create([FromBody] CreateSavingsGoalDto dto)
    {
        var userId = GetUserId();
        var goal = new SavingsGoal
        {
            UserId = userId,
            GoalName = dto.GoalName,
            TargetAmount = dto.TargetAmount,
            CurrentAmount = dto.CurrentAmount,
            Deadline = dto.Deadline,
            Icon = dto.Icon ?? "savings",
            Color = dto.Color ?? "#10B981"
        };
        var created = await _goalsRepo.CreateAsync(goal);
        return CreatedAtAction(nameof(GetById), new { id = created.Id },
            ApiResponse<SavingsGoalDto>.Ok(MapToDto(created), "Savings goal created."));
    }

    [HttpPut("{id}")]
    public async Task<ActionResult<ApiResponse<SavingsGoalDto>>> Update(int id, [FromBody] UpdateSavingsGoalDto dto)
    {
        var userId = GetUserId();
        var goal = await _goalsRepo.GetByIdAsync(id, userId);
        if (goal == null) return NotFound(ApiResponse<SavingsGoalDto>.Fail("Goal not found."));

        goal.GoalName = dto.GoalName;
        goal.TargetAmount = dto.TargetAmount;
        goal.CurrentAmount = dto.CurrentAmount;
        goal.Deadline = dto.Deadline;
        goal.IsCompleted = dto.CurrentAmount >= dto.TargetAmount;

        var updated = await _goalsRepo.UpdateAsync(goal);
        return Ok(ApiResponse<SavingsGoalDto>.Ok(MapToDto(updated), "Goal updated."));
    }

    [HttpDelete("{id}")]
    public async Task<ActionResult<ApiResponse<bool>>> Delete(int id)
    {
        var userId = GetUserId();
        var success = await _goalsRepo.DeleteAsync(id, userId);
        if (!success) return NotFound(ApiResponse<bool>.Fail("Goal not found."));
        return Ok(ApiResponse<bool>.Ok(true, "Goal deleted."));
    }

    private static SavingsGoalDto MapToDto(SavingsGoal g)
    {
        var remaining = g.TargetAmount - g.CurrentAmount;
        var pct = g.TargetAmount > 0 ? Math.Round((double)(g.CurrentAmount / g.TargetAmount) * 100, 2) : 0;
        return new SavingsGoalDto(g.Id, g.UserId, g.GoalName, g.TargetAmount, g.CurrentAmount,
            remaining, pct, g.Deadline, g.Icon, g.Color, g.IsCompleted, g.CreatedAt);
    }

    private int GetUserId() =>
        int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
}
