import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore Timestamp / DateTime / ISO String ve sayısal alanlar için
/// güvenli dönüşüm yardımcıları.
abstract final class FirestoreConverters {
  static final DateTime epochUtc = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

  static DateTime parseDateTime(dynamic value, {DateTime? fallback}) {
    final parsed = parseNullableDateTime(value);
    return parsed ?? fallback ?? epochUtc;
  }

  static DateTime? parseNullableDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static Timestamp toTimestamp(DateTime dateTime) {
    return Timestamp.fromDate(dateTime);
  }

  static Timestamp? toNullableTimestamp(DateTime? dateTime) {
    return dateTime == null ? null : Timestamp.fromDate(dateTime);
  }

  static int parseInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static int? parseNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static bool parseBool(dynamic value, {bool fallback = false}) {
    if (value is bool) return value;
    return fallback;
  }

  static String parseString(dynamic value, {String fallback = ''}) {
    if (value is String) return value;
    return fallback;
  }

  static String? parseNullableString(dynamic value) {
    if (value is String && value.isNotEmpty) return value;
    return null;
  }

  static List<String> parseStringList(dynamic value) {
    if (value is Iterable) {
      return value.whereType<String>().toList(growable: false);
    }
    return const <String>[];
  }
}
