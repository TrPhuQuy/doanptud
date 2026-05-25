namespace Backend.DTOs.Auth;

public record LoginRequestDto(string FirebaseUid, string Email, string FullName, string? AvatarUrl);

public record AuthResponseDto(
    string Token,
    DateTime ExpiresAt,
    UserProfileDto User
);

public record UserProfileDto(
    int Id,
    string FirebaseUid,
    string FullName,
    string Email,
    string? AvatarUrl,
    string Currency,
    DateTime CreatedAt
);

public record UpdateProfileDto(
    string FullName,
    string? AvatarUrl,
    string Currency
);
