using System.Security.Claims;
using Backend.DTOs.Statistics;
using Backend.Helpers;
using Backend.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Backend.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class StatisticsController : ControllerBase
{
    private readonly IStatisticsService _statisticsService;

    public StatisticsController(IStatisticsService statisticsService)
    {
        _statisticsService = statisticsService;
    }

    /// <summary>Get full dashboard summary data</summary>
    [HttpGet("dashboard")]
    public async Task<ActionResult<ApiResponse<DashboardDto>>> GetDashboard()
    {
        var userId = GetUserId();
        var dashboard = await _statisticsService.GetDashboardAsync(userId);
        return Ok(ApiResponse<DashboardDto>.Ok(dashboard));
    }

    /// <summary>Get income/expense stats for the last 6 months</summary>
    [HttpGet("monthly")]
    public async Task<ActionResult<ApiResponse<List<MonthlyStatDto>>>> GetMonthly()
    {
        var userId = GetUserId();
        var result = await _statisticsService.GetLast6MonthsAsync(userId);
        return Ok(ApiResponse<List<MonthlyStatDto>>.Ok(result));
    }

    /// <summary>Get category-level breakdown for a specific month. type = Income or Expense</summary>
    [HttpGet("categories")]
    public async Task<ActionResult<ApiResponse<List<CategoryStatDto>>>> GetCategoryStats(
        [FromQuery] int? month, [FromQuery] int? year, [FromQuery] string type = "Expense")
    {
        var userId = GetUserId();
        var now = DateTime.UtcNow;
        var result = await _statisticsService.GetCategoryStatsAsync(
            userId, month ?? now.Month, year ?? now.Year, type);
        return Ok(ApiResponse<List<CategoryStatDto>>.Ok(result));
    }

    /// <summary>Get 12-month income vs expense chart data for a given year</summary>
    [HttpGet("chart")]
    public async Task<ActionResult<ApiResponse<IncomeExpenseChartDto>>> GetChart([FromQuery] int? year)
    {
        var userId = GetUserId();
        var result = await _statisticsService.GetIncomeExpenseChartAsync(
            userId, year ?? DateTime.UtcNow.Year);
        return Ok(ApiResponse<IncomeExpenseChartDto>.Ok(result));
    }

    private int GetUserId() =>
        int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
}
