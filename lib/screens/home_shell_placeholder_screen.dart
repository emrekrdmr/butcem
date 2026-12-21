import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_providers.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/responsive_scaffold.dart';

/// Modül 1 (Kimlik Doğrulama) sonrasında oturum açmış kullanıcıyı karşılayan
/// dürüst ana kabuk ekranı.
///
/// Henüz Dashboard modülü yazılmadığı için yalnızca gerçek Firebase oturumu,
/// aktif `householdId`, rol bilgisi ve Çıkış Yap aksiyonunu gösterir.
class HomeShellPlaceholderScreen extends ConsumerWidget {
  const HomeShellPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(authStateProvider).value;
    final profileAsync = ref.watch(currentUserProfileProvider);
    final activeHouseholdId = ref.watch(activeHouseholdIdProvider);
    final activeRole = ref.watch(activeMembershipRoleProvider);
    final isSigningOut = ref.watch(authControllerProvider).isLoading;

    return ResponsiveScaffold(
      appBar: AppBar(
        title: const Text('Bütçem — Modül 1 Kabuğu'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Çıkış Yap',
            onPressed: isSigningOut
                ? null
                : () => ref.read(authControllerProvider.notifier).signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const LoadingView(message: 'Profil yükleniyor...'),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Profil okunamadı: $error'),
          ),
        ),
        data: (profile) {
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
                        Text('Ad Soyad: ${profile?.displayName ?? '-'}'),
                        const SizedBox(height: 6),
                        Text(
                          'Aktif Çalışma Alanı (householdId): ${activeHouseholdId ?? 'Henüz yok'}',
                        ),
                        const SizedBox(height: 6),
                        Text('Aktif Rol: ${activeRole?.value ?? '-'}'),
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
                            onPressed: isSigningOut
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
