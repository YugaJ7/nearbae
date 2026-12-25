import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/session/data/session_mapper.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart';

Me _buildMe({
  String id = '507f1f77bcf86cd799439011',
  String email = 'a@b.edu',
  String? name = 'Asha',
  Gender? gender = Gender.female,
  Avatar avatar = const Avatar(type: AvatarType.initial, value: 'teal'),
  String? upiId = 'asha@upi',
  bool verified = true,
  String? activeGroupId,
}) => Me(
  id: ObjectId(id),
  email: email,
  emailDomain: 'b.edu',
  name: name,
  gender: gender,
  avatar: avatar,
  upiId: upiId,
  stats: const UserStats(
    ratingUp: 4,
    ratingDown: 1,
    ordersPooled: 3,
    feesSavedInr: Inr(120),
  ),
  settings: const UserSettings(
    notifications: NotificationSettings(
      nearbyOrders: true,
      requests: true,
      orderUpdates: true,
      orderRuns: true,
      messages: true,
    ),
    theme: ThemePreference.system,
  ),
  status: UserStatus.active,
  verified: verified,
  activeGroupId: activeGroupId == null ? null : ObjectId(activeGroupId),
);

void main() {
  group('MeMapper', () {
    test('maps the active group id, null when in no group', () {
      const groupId = '507f1f77bcf86cd799439022';
      expect(
        _buildMe(activeGroupId: groupId).toDomain().activeGroupId,
        groupId,
      );
      expect(_buildMe().toDomain().activeGroupId, isNull);
    });

    test('maps every populated field accurately', () {
      final user = _buildMe().toDomain();

      expect(
        user,
        const SessionUser(
          id: '507f1f77bcf86cd799439011',
          email: 'a@b.edu',
          displayName: 'Asha',
          avatarColor: AvatarColorId.teal,
          gender: ProfileGender.female,
          upiId: 'asha@upi',
          verified: true,
          feesSavedInr: 120,
          ordersPooled: 3,
          ratingUp: 4,
          ratingDown: 1,
        ),
      );
    });

    test('maps nullable fields as null', () {
      final user = _buildMe(
        name: null,
        gender: null,
        upiId: null,
        verified: false,
      ).toDomain();

      expect(user.displayName, isNull);
      expect(user.gender, isNull);
      expect(user.upiId, isNull);
      expect(user.verified, isFalse);
    });

    test('maps unsupported avatar type or unknown color to null', () {
      const presetAvatar = Avatar(type: AvatarType.preset, value: 'teal');
      const unknownColor = Avatar(type: AvatarType.initial, value: 'purple');

      expect(presetAvatar.toDomainColor(), isNull);
      expect(unknownColor.toDomainColor(), isNull);
    });

    test('maps unknown gender to null', () {
      const unknown = GenderUnknown('non_binary');
      expect(unknown.toDomain(), isNull);
    });
  });

  group('AvatarColorId & ProfileGender API mappers', () {
    test('round-trips every AvatarColorId', () {
      for (final color in AvatarColorId.values) {
        expect(color.toApi().toDomainColor(), color);
      }
    });

    test('round-trips every ProfileGender', () {
      for (final gender in ProfileGender.values) {
        expect(gender.toApi().toDomain(), gender);
      }
    });
  });

  group('SessionResponseMapper', () {
    test('maps SessionResponse and OnboardingFlags', () {
      final response = SessionResponse(
        user: _buildMe(),
        needsOnboarding: const OnboardingFlags(
          legal: true,
          profile: false,
          circle: true,
        ),
        isNewUser: true,
      );

      final result = response.toDomain();

      expect(result.isNewUser, isTrue);
      expect(
        result.onboarding,
        const OnboardingStatus(
          needsLegal: true,
          needsProfile: false,
          needsCircle: true,
        ),
      );
      expect(result.user.id, '507f1f77bcf86cd799439011');
    });
  });
}
