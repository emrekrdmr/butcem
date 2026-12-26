import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/finance_ui_helpers.dart';
import '../../core/utils/validators.dart';
import '../../models/models.dart';
import '../../providers/auth_providers.dart';
import '../../providers/finance_providers.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  Future<void> _showCategoryDialog(
    BuildContext context,
    WidgetRef ref, {
    CategoryModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    var selectedType = existing?.type ?? CategoryType.expense;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text(
                existing == null ? 'Yeni Kategori' : 'Kategoriyi Düzenle',
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextFormField(
                      controller: nameCtrl,
                      validator: (v) => Validators.requiredText(
                        v,
                        minLength: 2,
                        fieldName: 'Kategori Adı',
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Kategori Adı',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<CategoryType>(
                      value: selectedType,
                      decoration: const InputDecoration(labelText: 'Tür'),
                      items: const <DropdownMenuItem<CategoryType>>[
                        DropdownMenuItem<CategoryType>(
                          value: CategoryType.expense,
                          child: Text('Gider'),
                        ),
                        DropdownMenuItem<CategoryType>(
                          value: CategoryType.income,
                          child: Text('Gelir'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedType = val);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Vazgeç'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (!(formKey.currentState?.validate() ?? false)) return;

                    final householdId = ref.read(activeHouseholdIdProvider);
                    final user = ref.read(authStateProvider).value;
                    if (householdId == null || user == null) return;

                    try {
                      final repo = ref.read(categoryRepositoryProvider);
                      if (existing == null) {
                        await repo.createCategory(
                          householdId: householdId,
                          name: nameCtrl.text,
                          type: selectedType,
                          iconName: selectedType == CategoryType.income
                              ? 'payments'
                              : 'category',
                          colorHex: selectedType == CategoryType.income
                              ? '#2E7D32'
                              : '#C62828',
                          actorId: user.uid,
                        );
                      } else {
                        await repo.updateCategory(
                          category: existing.copyWith(
                            name: nameCtrl.text,
                            type: selectedType,
                          ),
                          actorId: user.uid,
                        );
                      }
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    } catch (e) {
                      if (context.mounted) {
                        final msg =
                            e is AppException ? e.message : e.toString();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(msg)),
                        );
                      }
                    }
                  },
                  child: const Text('Kaydet'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _seedDefaults(BuildContext context, WidgetRef ref) async {
    final householdId = ref.read(activeHouseholdIdProvider);
    final user = ref.read(authStateProvider).value;
    if (householdId == null || user == null) return;

    try {
      final seeded =
          await ref.read(categoryRepositoryProvider).seedDefaultCategoriesIfEmpty(
                householdId: householdId,
                actorId: user.uid,
              );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              seeded
                  ? 'Varsayılan Türkçe kategoriler yüklendi.'
                  : 'Kategoriler zaten mevcut.',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        final msg = e is AppException ? e.message : e.toString();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final canManage = ref.watch(canManageStructureProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kategoriler')),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => _showCategoryDialog(context, ref),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Kategori Ekle'),
            )
          : null,
      body: categoriesAsync.when(
        loading: () => const LoadingView(message: 'Kategoriler yükleniyor...'),
        error: (error, _) => ErrorView(
          message: 'Kategoriler yüklenemedi: $error',
          onRetry: () => ref.invalidate(categoriesProvider),
        ),
        data: (categories) {
          if (categories.isEmpty) {
            return EmptyStateView(
              icon: Icons.category_outlined,
              title: 'Henüz Kategori Yok',
              description: canManage
                  ? 'Varsayılan Türkçe gelir/gider kategorilerini tek dokunuşla yükleyebilir veya özel kategori ekleyebilirsiniz.'
                  : 'Çalışma alanı sahibi henüz kategori eklememiş.',
              actionLabel: canManage ? 'Varsayılan Kategorileri Yükle' : null,
              onAction: canManage ? () => _seedDefaults(context, ref) : null,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final category = categories[index];
              final color = FinanceUiHelpers.parseColorHex(category.colorHex);
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(
                      category.type == CategoryType.income
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded,
                      color: color,
                    ),
                  ),
                  title: Text(category.name),
                  subtitle: Text(
                    category.type == CategoryType.income ? 'Gelir' : 'Gider',
                  ),
                  trailing: canManage
                      ? PopupMenuButton<String>(
                          onSelected: (action) async {
                            if (action == 'edit') {
                              await _showCategoryDialog(
                                context,
                                ref,
                                existing: category,
                              );
                            } else if (action == 'delete') {
                              final confirmed = await showDeleteConfirmDialog(
                                context,
                                title: 'Kategoriyi Sil',
                                message:
                                    '"${category.name}" kategorisini silmek istediğinize emin misiniz?',
                              );
                              if (!confirmed || !context.mounted) return;
                              final user = ref.read(authStateProvider).value;
                              if (user == null) return;
                              try {
                                await ref
                                    .read(categoryRepositoryProvider)
                                    .deleteCategory(
                                      category: category,
                                      actorId: user.uid,
                                    );
                              } catch (e) {
                                if (context.mounted) {
                                  final msg = e is AppException
                                      ? e.message
                                      : e.toString();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(msg)),
                                  );
                                }
                              }
                            }
                          },
                          itemBuilder: (_) => const <PopupMenuEntry<String>>[
                            PopupMenuItem<String>(
                              value: 'edit',
                              child: Text('Düzenle'),
                            ),
                            PopupMenuItem<String>(
                              value: 'delete',
                              child: Text('Sil'),
                            ),
                          ],
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
