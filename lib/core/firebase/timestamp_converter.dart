import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

/// Firestore [Timestamp] ⇄ [DateTime] for json_serializable DTOs.
class TimestampConverter implements JsonConverter<DateTime?, Object?> {
  const new();

  @override
  DateTime? fromJson(Object? json) => switch (json) {
    Timestamp() => json.toDate(),
    DateTime() => json,
    String() => DateTime.tryParse(json),
    _ => null,
  };

  @override
  Object? toJson(DateTime? date) =>
      date == null ? null : Timestamp.fromDate(date);
}
