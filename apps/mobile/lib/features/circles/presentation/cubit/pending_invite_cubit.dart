import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/features/circles/presentation/cubit/join_circle_cubit.dart';

/// Persists a pending circle invite code received from a deep link so it
/// survives sign-in, legal acceptance, and profile setup.
///
/// Only valid 8-character Crockford Base32 codes are stored (normalized to
/// uppercase). Cleared after the verify page joins or is left.
@injectable
class PendingInviteCubit extends HydratedCubit<String?> {
  /// Creates a [PendingInviteCubit] defaulting to `null`.
  new() : super(null);

  static const String _codeKey = 'code';

  /// Expected host for invite links.
  static const String inviteHost = 'nearbae-in.web.app';

  /// Extracts and validates the 8-character Crockford Base32 invite code from
  /// `https://nearbae-in.web.app/join/<CODE>`.
  ///
  /// Returns the normalized uppercase code, or `null` for any other URI or
  /// invalid code.
  static String? parseJoinCode(Uri uri) {
    if (uri.scheme != 'https' || uri.host != inviteHost) return null;
    final segments = uri.pathSegments;
    if (segments.length != 2 || segments[0] != 'join') return null;

    final normalized = normalizeInviteCode(segments[1]);
    return isValidInviteCode(normalized) ? normalized : null;
  }

  /// Stores [raw] if it is a valid 8-character Crockford Base32 invite code.
  ///
  /// Returns `true` when stored, `false` when ignored.
  bool save(String raw) {
    final normalized = normalizeInviteCode(raw);
    if (!isValidInviteCode(normalized)) return false;
    emit(normalized);
    return true;
  }

  /// Checks [uri] for a valid `/join/<CODE>` invite link and stores the code.
  ///
  /// Returns `true` when a valid invite link was handled, `false` otherwise.
  bool handleUri(Uri uri) {
    final code = parseJoinCode(uri);
    if (code == null) return false;
    emit(code);
    return true;
  }

  /// Clears any stored pending invite code in memory and storage.
  @override
  Future<void> clear() async {
    emit(null);
    await super.clear();
  }

  @override
  String? fromJson(Map<String, dynamic> json) {
    final raw = json[_codeKey];
    if (raw is! String) return null;
    final normalized = normalizeInviteCode(raw);
    return isValidInviteCode(normalized) ? normalized : null;
  }

  @override
  Map<String, dynamic>? toJson(String? state) => <String, dynamic>{
    _codeKey: state,
  };
}
