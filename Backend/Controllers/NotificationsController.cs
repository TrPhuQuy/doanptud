using System.Security.Claims;
using Backend.Entities;
using Backend.Helpers;
using Backend.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Backend.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class NotificationsController : ControllerBase
{
    private readonly INotificationRepository _notificationRepo;

    public NotificationsController(INotificationRepository notificationRepo)
    {
        _notificationRepo = notificationRepo;
    }

    [HttpGet]
    public async Task<ActionResult<ApiResponse<List<object>>>> GetAll([FromQuery] bool unreadOnly = false)
    {
        var userId = GetUserId();
        var notifications = await _notificationRepo.GetByUserIdAsync(userId, unreadOnly);
        var result = notifications.Select(n => (object)new
        {
            n.Id, n.UserId, n.Title, n.Message,
            n.IsRead, n.Type, n.CreatedAt
        }).ToList();
        return Ok(ApiResponse<List<object>>.Ok(result));
    }

    [HttpGet("unread-count")]
    public async Task<ActionResult<ApiResponse<int>>> GetUnreadCount()
    {
        var userId = GetUserId();
        var count = await _notificationRepo.GetUnreadCountAsync(userId);
        return Ok(ApiResponse<int>.Ok(count));
    }

    [HttpPut("{id}/read")]
    public async Task<ActionResult<ApiResponse<bool>>> MarkAsRead(int id)
    {
        var userId = GetUserId();
        var success = await _notificationRepo.MarkAsReadAsync(id, userId);
        if (!success) return NotFound(ApiResponse<bool>.Fail("Notification not found."));
        return Ok(ApiResponse<bool>.Ok(true, "Marked as read."));
    }

    [HttpPut("read-all")]
    public async Task<ActionResult<ApiResponse<bool>>> MarkAllAsRead()
    {
        var userId = GetUserId();
        await _notificationRepo.MarkAllAsReadAsync(userId);
        return Ok(ApiResponse<bool>.Ok(true, "All notifications marked as read."));
    }

    private int GetUserId() =>
        int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
}
