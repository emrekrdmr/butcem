import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/finance_ui_helpers.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_providers.dart';
import '../../providers/governance_providers.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _initialized = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveName(String uid) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(settingsProfileRepositoryProvider).updateDisplayName(
            userId: uid,
            displayName: _nameCtrl.text,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil güncellendi.')),
        );
      }
    } catch (e) {
      if (mounted) {
        final msg = e is AppException ? e.message : e.toString();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(currentUserProfileProvider);
    final activeRole = ref.watch(activeMembershipRoleProvider);
    final isSigningOut = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: profileAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (profile) {
          if (profile == null) {
            return const ErrorView(message: 'Kullanıcı profili bulunamadı.');
          }
          if (!_initialized) {
            _nameCtrl.text = profile.displayName;
            _initialized = true;
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Hesap Bilgileri',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Text('E-posta: ${profile.email}'),
                      const SizedBox(height: 6),
                      Text('Sistem Rolü: ${profile.globalRole.value}'),
                      const SizedBox(height: 6),
                      Text(
                        'Aktif Alan Rolü: ${FinanceUiHelpers.roleLabel(activeRole)}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: TextFormField(
                  controller: _nameCtrl,
                  enabled: !_isSaving,
                  validator: (v) => Validators.requiredText(
                    v,
                    minLength: 2,
                    fieldName: 'Ad Soyad',
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Ad Soyad',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _isSaving ? null : () => _saveName(profile.uid),
                child: const Text('Ad Soyadı Güncelle'),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () async {
                  final ok = await ref
                      .read(authControllerProvider.notifier)
                      .sendPasswordResetEmail(email: profile.email);
                  if (context.mounted && ok) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.',
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.lock_reset_outlined),
                label: const Text('Şifre Sıfırlama E-postası Gönder'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: isSigningOut
                    ? null
                    : () => ref.read(authControllerProvider.notifier).signOut(),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Güvenli Çıkış Yap'),
              ),
            ],
          );
        },
      ),
    );
  }
}
