import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../providers/auth_providers.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/responsive_scaffold.dart';

/// Modül 1 (Kimlik Doğrulama) sonrasında oturum açmış kullanıcıyı karşılayan
/// dürüst ana kabuk ekranı.
///
/// Henüz Dashboard modülü yazılmadığı için yalnızca gerçek Firebase oturumu,
/// aktif `householdId`, rol bilgisi ve Çıkış Yap aksiyonunu gösterir.
class HomeShellPlaceholderScreen extends ConsumerWidget {
  const HomeShellPlaceholderScreen({super.key});

  String _formatError(Object error) {
    if (error is AppException) return error.message;
    return error.toString();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(authStateProvider).value;
    final profileAsync = ref.watch(currentUserProfileProvider);
    final membershipsAsync = ref.watch(userMembershipsProvider);
    final activeHouseholdId = ref.watch(activeHouseholdIdProvider);
    final activeRole = ref.watch(activeMembershipRoleProvider);
    final controllerState = ref.watch(authControllerProvider);
    final isBusy = controllerState.isLoading;

    return ResponsiveScaffold(
      appBar: AppBar(
        title: const Text('Bütçem — Modül 1 Kabuğu'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Çıkış Yap',
            onPressed: isBusy
                ? null
                : () => ref.read(authControllerProvider.notifier).signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const LoadingView(message: 'Profil yükleniyor...'),
        error: (error, _) => ErrorView(
          message: 'Firestore profil okuma hatası: ${_formatError(error)}',
          onRetry: () => ref.invalidate(currentUserProfileProvider),
        ),
        data: (profile) {
          if (membershipsAsync.hasError) {
            return ErrorView(
              message:
                  'Çalışma alanı üyelikleri okunamadı: ${_formatError(membershipsAsync.error!)}',
              onRetry: () => ref.invalidate(userMembershipsProvider),
            );
          }

          if (membershipsAsync.isLoading) {
            return const LoadingView(
              message: 'Çalışma alanı bilgileri yükleniyor...',
            );
          }

          final isMissingSetup = profile == null;

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'Oturum Aktif (Gerçek Firebase Auth)',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        Text('E-posta: ${authUser?.email ?? '-'}'),
                        const SizedBox(height: 6),
                        Text('Ad Soyad: ${profile?.displayName ?? 'Bulunamadı'}'),
                        const SizedBox(height: 6),
                        Text(
                          'Aktif Çalışma Alanı (householdId): ${activeHouseholdId ?? 'Bulunamadı'}',
                        ),
                        const SizedBox(height: 6),
                        Text('Aktif Rol: ${activeRole?.value ?? 'Bulunamadı'}'),
                        if (isMissingSetup) ...<Widget>[
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .errorContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Firestore kurulum dokümanları eksik görünüyor. İlk kayıt sırasında WriteBatch tamamlanamamış olabilir.',
                                  style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onErrorContainer,
                                  ),
                                ),
                                if (controllerState.hasError) ...<Widget>[
                                  const SizedBox(height: 8),
                                  Text(
                                    'Hata: ${_formatError(controllerState.error!)}',
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onErrorContainer,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                FilledButton.icon(
                                  onPressed: isBusy
                                      ? null
                                      : () => ref
                                          .read(authControllerProvider.notifier)
                                          .completeMissingSetup(),
                                  icon: const Icon(Icons.build_circle_outlined),
                                  label: const Text('Kurulumu Tamamla'),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Text(
                          'Not: Dashboard, İşlemler ve Bütçe ekranları sonraki modüllerde eklenecektir.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: isBusy
                                ? null
                                : () => ref
                                    .read(authControllerProvider.notifier)
                                    .signOut(),
                            icon: const Icon(Icons.logout_rounded),
                            label: const Text('Çıkış Yap'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
