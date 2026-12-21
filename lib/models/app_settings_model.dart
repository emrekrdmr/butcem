import 'package:equatable/equatable.dart';

import '../core/constants/app_constants.dart';
import 'firestore_converters.dart';

enum AppThemePreference {
  system('system'),
  light('light'),
  dark('dark');

  const AppThemePreference(this.value);
  final String value;

  static AppThemePreference fromString(String? value) {
    return switch (value) {
      'light' => AppThemePreference.light,
      'dark' => AppThemePreference.dark,
      _ => AppThemePreference.system,
    };
  }
}

/// `app_settings` koleksiyonu veri modeli (`userId`).
class AppSettingsModel extends Equatable {
  const AppSettingsModel({
    required this.userId,
    this.themeMode = AppThemePreference.system,
    this.language = AppConstants.defaultLanguage,
    this.enableInAppAlerts = true,
    this.hideBalancesOnHome = false,
    required this.updatedAt,
  });

  final String userId;
  final AppThemePreference themeMode;
  final String language;
  final bool enableInAppAlerts;
  final bool hideBalancesOnHome;
  final DateTime updatedAt;

  factory AppSettingsModel.fromMap(Map<String, dynamic> map, String id) {
    return AppSettingsModel(
      userId: FirestoreConverters.parseString(map['userId'], fallback: id),
      themeMode: AppThemePreference.fromString(
        FirestoreConverters.parseNullableString(map['themeMode']),
      ),
      language: FirestoreConverters.parseString(
        map['language'],
        fallback: AppConstants.defaultLanguage,
      ),
      enableInAppAlerts: FirestoreConverters.parseBool(
        map['enableInAppAlerts'],
        fallback: true,
      ),
      hideBalancesOnHome:
          FirestoreConverters.parseBool(map['hideBalancesOnHome']),
      updatedAt: FirestoreConverters.parseDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'themeMode': themeMode.value,
      'language': language,
      'enableInAppAlerts': enableInAppAlerts,
      'hideBalancesOnHome': hideBalancesOnHome,
      'updatedAt': FirestoreConverters.toTimestamp(updatedAt),
    };
  }

  AppSettingsModel copyWith({
    String? userId,
    AppThemePreference? themeMode,
    String? language,
    bool? enableInAppAlerts,
    bool? hideBalancesOnHome,
    DateTime? updatedAt,
  }) {
    return AppSettingsModel(
      userId: userId ?? this.userId,
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      enableInAppAlerts: enableInAppAlerts ?? this.enableInAppAlerts,
      hideBalancesOnHome: hideBalancesOnHome ?? this.hideBalancesOnHome,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        userId,
        themeMode,
        language,
        enableInAppAlerts,
        hideBalancesOnHome,
        updatedAt,
      ];
}
