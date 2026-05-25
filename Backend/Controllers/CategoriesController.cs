using System.Security.Claims;
using Backend.DTOs.Category;
using Backend.Entities;
using Backend.Helpers;
using Backend.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Backend.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class CategoriesController : ControllerBase
{
    private readonly ICategoryRepository _categoryRepo;

    public CategoriesController(ICategoryRepository categoryRepo)
    {
        _categoryRepo = categoryRepo;
    }

    /// <summary>Get all categories for current user. Filter by type: Income/Expense</summary>
    [HttpGet]
    public async Task<ActionResult<ApiResponse<List<CategoryDto>>>> GetAll([FromQuery] string? type)
    {
        var userId = GetUserId();
        CategoryType? categoryType = null;
        if (!string.IsNullOrEmpty(type) && Enum.TryParse<CategoryType>(type, out var parsed))
            categoryType = parsed;

        var categories = await _categoryRepo.GetByUserIdAsync(userId, categoryType);
        var dtos = categories.Select(MapToDto).ToList();
        return Ok(ApiResponse<List<CategoryDto>>.Ok(dtos));
    }

    /// <summary>Get category by ID</summary>
    [HttpGet("{id}")]
    public async Task<ActionResult<ApiResponse<CategoryDto>>> GetById(int id)
    {
        var userId = GetUserId();
        var category = await _categoryRepo.GetByIdAsync(id, userId);
        if (category == null) return NotFound(ApiResponse<CategoryDto>.Fail("Category not found."));
        return Ok(ApiResponse<CategoryDto>.Ok(MapToDto(category)));
    }

    /// <summary>Create a new category</summary>
    [HttpPost]
    public async Task<ActionResult<ApiResponse<CategoryDto>>> Create([FromBody] CreateCategoryDto dto)
    {
        var userId = GetUserId();
        if (!Enum.TryParse<CategoryType>(dto.Type, out var categoryType))
            return BadRequest(ApiResponse<CategoryDto>.Fail("Invalid category type. Use 'Income' or 'Expense'."));

        var category = new Category
        {
            UserId = userId,
            Name = dto.Name,
            Icon = dto.Icon,
            Color = dto.Color,
            Type = categoryType
        };

        var created = await _categoryRepo.CreateAsync(category);
        return CreatedAtAction(nameof(GetById), new { id = created.Id }, ApiResponse<CategoryDto>.Ok(MapToDto(created), "Category created."));
    }

    /// <summary>Update an existing category</summary>
    [HttpPut("{id}")]
    public async Task<ActionResult<ApiResponse<CategoryDto>>> Update(int id, [FromBody] UpdateCategoryDto dto)
    {
        var userId = GetUserId();
        var category = await _categoryRepo.GetByIdAsync(id, userId);
        if (category == null) return NotFound(ApiResponse<CategoryDto>.Fail("Category not found."));

        category.Name = dto.Name;
        category.Icon = dto.Icon;
        category.Color = dto.Color;

        var updated = await _categoryRepo.UpdateAsync(category);
        return Ok(ApiResponse<CategoryDto>.Ok(MapToDto(updated), "Category updated."));
    }

    /// <summary>Delete a category</summary>
    [HttpDelete("{id}")]
    public async Task<ActionResult<ApiResponse<bool>>> Delete(int id)
    {
        var userId = GetUserId();
        var success = await _categoryRepo.DeleteAsync(id, userId);
        if (!success) return NotFound(ApiResponse<bool>.Fail("Category not found."));
        return Ok(ApiResponse<bool>.Ok(true, "Category deleted."));
    }

    private static CategoryDto MapToDto(Category c) => new(
        c.Id, c.UserId, c.Name, c.Icon, c.Color,
        c.Type.ToString(), c.IsDefault, c.CreatedAt
    );

    private int GetUserId() =>
        int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
}
