import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/finance_ui_helpers.dart';
import '../../models/models.dart';
import '../../providers/governance_providers.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconForType(NotificationType type) {
    return switch (type) {
      NotificationType.budgetAlert => Icons.pie_chart_outline_rounded,
      NotificationType.billDue => Icons.receipt_long_outlined,
      NotificationType.approvalUpdate => Icons.fact_check_outlined,
      NotificationType.system => Icons.notifications_outlined,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifAsync = ref.watch(notificationsProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bildirimler'),
        actions: <Widget>[
          if (unreadCount > 0)
            TextButton(
              onPressed: () {
                final items = notifAsync.value ?? const <NotificationModel>[];
                ref.read(notificationRepositoryProvider).markAllAsRead(items);
              },
              child: const Text('Tümünü Okundu Yap'),
            ),
        ],
      ),
      body: notifAsync.when(
        loading: () => const LoadingView(message: 'Bildirimler yükleniyor...'),
        error: (error, _) => ErrorView(
          message: 'Bildirimler yüklenemedi: $error',
          onRetry: () => ref.invalidate(notificationsProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyStateView(
              icon: Icons.notifications_none_rounded,
              title: 'Yeni Bildirim Yok',
              description:
                  'Bütçe eşik uyarıları, geciken faturalar ve onay sonuçları burada listelenir.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              final colorScheme = Theme.of(context).colorScheme;
              return Card(
                color: item.isRead
                    ? null
                    : colorScheme.primaryContainer.withValues(alpha: 0.35),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(_iconForType(item.type)),
                  ),
                  title: Text(
                    item.title,
                    style: TextStyle(
                      fontWeight:
                          item.isRead ? FontWeight.normal : FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${item.body}\n${FinanceUiHelpers.formatDateTime(item.createdAt)}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    tooltip: 'Sil',
                    onPressed: () => ref
                        .read(notificationRepositoryProvider)
                        .deleteNotification(item.id),
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                  onTap: item.isRead
                      ? null
                      : () => ref
                          .read(notificationRepositoryProvider)
                          .markAsRead(item.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
