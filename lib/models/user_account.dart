/// A signed-in user. Credentials live in AuthRepository, not here.
class UserAccount {
  final String email;
  final String name;
  final int avatarIndex;

  const UserAccount({
    required this.email,
    required this.name,
    this.avatarIndex = 0,
  });

  UserAccount copyWith({String? name, int? avatarIndex}) => UserAccount(
        email: email,
        name: name ?? this.name,
        avatarIndex: avatarIndex ?? this.avatarIndex,
      );
}
