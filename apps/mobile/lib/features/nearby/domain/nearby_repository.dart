import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';

/// Domain contract for fetching nearby people with active intents.
abstract interface class NearbyRepository {
  /// Lists visible nearby people within [radiusM] around [at].
  Future<Result<List<NearbyPerson>, AppFailure>> list({
    required int radiusM,
    required GeoPoint at,
  });
}
