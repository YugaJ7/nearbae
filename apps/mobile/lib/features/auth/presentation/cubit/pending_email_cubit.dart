import 'package:hydrated_bloc/hydrated_bloc.dart';

/// Persists the email address awaiting passwordless link confirmation.
///
/// Never logged. Cleared after a successful link sign-in and on sign-out
/// (ADR 0028 item 8).
class PendingEmailCubit extends HydratedCubit<String?> {
  /// Creates a [PendingEmailCubit] defaulting to `null`.
  new() : super(null);

  static const String _emailKey = 'email';

  /// Stores [email] as the pending sign-in address.
  void save(String email) => emit(email);

  /// Clears any stored pending email address in memory and storage.
  @override
  Future<void> clear() async {
    emit(null);
    await super.clear();
  }

  @override
  String? fromJson(Map<String, dynamic> json) {
    final raw = json[_emailKey];
    if (raw is String && raw.isNotEmpty) return raw;
    return null;
  }

  @override
  Map<String, dynamic>? toJson(String? state) => <String, dynamic>{
    _emailKey: state,
  };
}
