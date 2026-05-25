class User {
  const User({
    required this.id,
    required this.phone,
    required this.displayName,
    this.avatarUrl,
  });

  final String id;
  final String phone;
  final String displayName;
  final String? avatarUrl;
}
