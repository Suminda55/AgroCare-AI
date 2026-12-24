class AccountProfile {
  final int userId;
  final String fullName;
  final String email;
  final DateTime? createdAt;

  const AccountProfile._({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.createdAt,
  });

  factory AccountProfile.fromJson(
    Map<String, dynamic> json, {
    int? expectedUserId,
  }) {
    final id = json['user_id'];
    final name = json['full_name'];
    final email = json['email'];
    final rawDate = json['created_at'];

    if (id is! int ||
        id <= 0 ||
        (expectedUserId != null && id != expectedUserId)) {
      throw const FormatException('Invalid account identity.');
    }

    if (name is! String || name.trim().isEmpty || name.runes.length > 100) {
      throw const FormatException('Invalid account name.');
    }

    if (email is! String || !email.contains('@') || email.runes.length > 255) {
      throw const FormatException('Invalid account email.');
    }

    DateTime? createdAt;

    if (rawDate != null) {
      if (rawDate is! String || rawDate.length > 64) {
        throw const FormatException('Invalid account creation date.');
      }

      createdAt = DateTime.tryParse(rawDate);

      if (createdAt == null) {
        throw const FormatException('Invalid account creation date.');
      }
    }

    return AccountProfile._(
      userId: id,
      fullName: name,
      email: email,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toUserMap() {
    return Map<String, dynamic>.unmodifiable({
      'user_id': userId,
      'full_name': fullName,
      'email': email,
      'created_at': createdAt?.toIso8601String(),
    });
  }
}
