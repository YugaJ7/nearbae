// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';

part 'saved_location.freezed.dart';

/// A locally persisted location snapshot (ADR 0030: device-only, 4 dp).
@Freezed(fromJson: false, toJson: false)
abstract class SavedLocation with _$SavedLocation {
  const factory SavedLocation({
    required GeoPoint point,
    required DateTime savedAt,
    String? landmark,
  }) = _SavedLocation;

  const SavedLocation._();

  /// Deserializes a [SavedLocation] from JSON.
  factory SavedLocation.fromJson(Map<String, Object?> json) => SavedLocation(
    point: GeoPoint.fromJson(json['point']! as Map<String, Object?>),
    landmark: json['landmark'] as String?,
    savedAt: DateTime.parse(json['savedAt']! as String).toUtc(),
  );

  /// Serializes this [SavedLocation] to JSON.
  Map<String, Object?> toJson() => <String, Object?>{
    'point': point.toJson(),
    'landmark': landmark,
    'savedAt': savedAt.toUtc().toIso8601String(),
  };
}
