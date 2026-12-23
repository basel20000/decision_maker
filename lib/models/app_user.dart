class AppUser {
  const AppUser({
    required this.id,
    required this.displayName,
    required this.email,
    this.avatarAsset,
  });

  final String id;
  final String displayName;
  final String email;
  final String? avatarAsset;
}
