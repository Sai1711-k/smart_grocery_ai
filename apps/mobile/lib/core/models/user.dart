class AppUser {
  final String id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final String role; // 'user' | 'admin'
  final bool emailVerified;
  final DateTime? createdAt;
  final Map<String, dynamic> userMetadata;

  const AppUser({
    required this.id,
    required this.email,
    required this.fullName,
    this.avatarUrl,
    this.role = 'user',
    this.emailVerified = false,
    this.createdAt,
    this.userMetadata = const {},
  });

  bool get isAdmin =>
      role == 'admin' || email == 'sai17042004@gmail.com';

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (fullName.isNotEmpty) return fullName.substring(0, 2).toUpperCase();
    if (email.isNotEmpty) return email.substring(0, 2).toUpperCase();
    return 'U';
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final meta = (json['user_metadata'] as Map<String, dynamic>?) ?? {};
    final role = meta['role'] as String? ??
        json['role'] as String? ??
        'user';
    final fullName = meta['full_name'] as String? ??
        json['full_name'] as String? ??
        (json['email'] as String? ?? '').split('@').first;

    return AppUser(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      fullName: fullName,
      avatarUrl: json['avatar_url'] as String?,
      role: role,
      emailVerified: json['email_confirmed_at'] != null ||
          json['email_verified'] == true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      userMetadata: meta,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'full_name': fullName,
        'avatar_url': avatarUrl,
        'role': role,
        'email_verified': emailVerified,
        'created_at': createdAt?.toIso8601String(),
        'user_metadata': userMetadata,
      };

  AppUser copyWith({
    String? id,
    String? email,
    String? fullName,
    String? avatarUrl,
    String? role,
    bool? emailVerified,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      emailVerified: emailVerified ?? this.emailVerified,
      createdAt: createdAt,
      userMetadata: userMetadata,
    );
  }
}

class AuthSession {
  final String accessToken;
  final String? refreshToken;
  final AppUser user;

  const AuthSession({
    required this.accessToken,
    required this.user,
    this.refreshToken,
  });

  /// A real Supabase JWT starts with 'ey'
  bool get isRealJwt => accessToken.startsWith('ey');

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final sessionMap =
        (json['session'] as Map<String, dynamic>?) ?? json;
    final userMap =
        (json['user'] as Map<String, dynamic>?) ?? {};

    return AuthSession(
      accessToken: sessionMap['access_token'] as String? ?? '',
      refreshToken: sessionMap['refresh_token'] as String?,
      user: AppUser.fromJson(userMap),
    );
  }

  Map<String, dynamic> toJson() => {
        'session': {
          'access_token': accessToken,
          'refresh_token': refreshToken,
        },
        'user': user.toJson(),
      };
}
