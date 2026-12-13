import 'package:meta/meta.dart';

/// Minimal authenticated identity exposed by the auth provider.
@immutable
final class AuthAccount {
  /// Creates an immutable [AuthAccount].
  const new({
    required this.uid,
    required this.emailVerified,
    this.email,
  });

  final String uid;
  final String? email;
  final bool emailVerified;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuthAccount &&
          uid == other.uid &&
          email == other.email &&
          emailVerified == other.emailVerified);

  @override
  int get hashCode => Object.hash(uid, email, emailVerified);
}
