import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/governance_providers.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _updateSettings(
    WidgetRef ref,
    AppSettingsModel current,
  ) async {
    await ref.read(settingsProfileRepositoryProvider).saveSettings(current);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);
    final user = ref.watch(authStateProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: settingsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (settings) {
          final current = settings ??
              AppSettingsModel(
                userId: user?.uid ?? '',
                updatedAt: DateTime.now(),
              );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Tema Tercihi',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<AppThemePreference>(
                        segments: const <ButtonSegment<AppThemePreference>>[
                          ButtonSegment<AppThemePreference>(
                            value: AppThemePreference.system,
                            label: Text('Sistem'),
                          ),
                          ButtonSegment<AppThemePreference>(
                            value: AppThemePreference.light,
                            label: Text('Açık'),
                          ),
                          ButtonSegment<AppThemePreference>(
                            value: AppThemePreference.dark,
                            label: Text('Koyu'),
                          ),
                        ],
                        selected: <AppThemePreference>{current.themeMode},
                        onSelectionChanged: user == null
                            ? null
                            : (sel) => _updateSettings(
                                  ref,
                                  current.copyWith(themeMode: sel.first),
                                ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: <Widget>[
                    SwitchListTile(
                      title: const Text('Ana Ekranda Bakiyeleri Gizle'),
                      subtitle: const Text(
                        'Özet ekranında tutarları varsayılan olarak maskele',
                      ),
                      value: current.hideBalancesOnHome,
                      onChanged: user == null
                          ? null
                          : (val) => _updateSettings(
                                ref,
                                current.copyWith(hideBalancesOnHome: val),
                              ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Uygulama İçi Uyarılar'),
                      subtitle: const Text(
                        'Bütçe %80/%100 ve geciken fatura bildirimlerini aç',
                      ),
                      value: current.enableInAppAlerts,
                      onChanged: user == null
                          ? null
                          : (val) => _updateSettings(
                                ref,
                                current.copyWith(enableInAppAlerts: val),
                              ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
