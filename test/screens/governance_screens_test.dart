import 'package:butcem/models/models.dart';
import 'package:butcem/providers/finance_providers.dart';
import 'package:butcem/providers/governance_providers.dart';
import 'package:butcem/screens/approvals/expense_approvals_screen.dart';
import 'package:butcem/screens/notifications/notifications_screen.dart';
import 'package:butcem/screens/reports/reports_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 22, 12, 0);

  group('ExpenseApprovalsScreen widget testleri', () {
    testWidgets('viewer rolünde talep ve onay/ret butonları gizlenir',
        (WidgetTester tester) async {
      final pending = <ExpenseApprovalModel>[
        ExpenseApprovalModel(
          id: 'ap_1',
          householdId: 'h_1',
          transactionId: 'tx_1',
          requestedBy: 'u_2',
          amountMinor: 250000,
          status: ApprovalStatus.pending,
          createdAt: now,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            canWriteTransactionsProvider.overrideWithValue(false),
            canManageStructureProvider.overrideWithValue(false),
            expenseApprovalsProvider.overrideWith(
              (ref) => Stream<List<ExpenseApprovalModel>>.value(pending),
            ),
          ],
          child: const MaterialApp(home: ExpenseApprovalsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Talep Oluştur'), findsNothing);
      expect(find.text('Onayla'), findsNothing);
      expect(find.text('Reddet'), findsNothing);
    });

    testWidgets('owner rolünde bekleyen talep için Onayla ve Reddet görünür',
        (WidgetTester tester) async {
      final pending = <ExpenseApprovalModel>[
        ExpenseApprovalModel(
          id: 'ap_1',
          householdId: 'h_1',
          transactionId: 'tx_1',
          requestedBy: 'u_2',
          amountMinor: 250000,
          status: ApprovalStatus.pending,
          createdAt: now,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            canWriteTransactionsProvider.overrideWithValue(true),
            canManageStructureProvider.overrideWithValue(true),
            expenseApprovalsProvider.overrideWith(
              (ref) => Stream<List<ExpenseApprovalModel>>.value(pending),
            ),
          ],
          child: const MaterialApp(home: ExpenseApprovalsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Talep Oluştur'), findsOneWidget);
      expect(find.text('Onayla'), findsOneWidget);
      expect(find.text('Reddet'), findsOneWidget);
    });
  });

  group('NotificationsScreen widget testleri', () {
    testWidgets('boş bildirim durumunda EmptyStateView görünür',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificationsProvider.overrideWith(
              (ref) => Stream<List<NotificationModel>>.value(const []),
            ),
          ],
          child: const MaterialApp(home: NotificationsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Yeni Bildirim Yok'), findsOneWidget);
    });

    testWidgets('okunmamış bildirim varsa Tümünü Okundu Yap görünür',
        (WidgetTester tester) async {
      final items = <NotificationModel>[
        NotificationModel(
          id: 'n_1',
          userId: 'u_1',
          title: 'Bütçe Eşiği Uyarısı',
          body: '%80 sınırına ulaşıldı.',
          isRead: false,
          createdAt: now,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificationsProvider.overrideWith(
              (ref) => Stream<List<NotificationModel>>.value(items),
            ),
          ],
          child: const MaterialApp(home: NotificationsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bütçe Eşiği Uyarısı'), findsOneWidget);
      expect(find.text('Tümünü Okundu Yap'), findsOneWidget);
    });
  });

  group('ReportsScreen widget testleri', () {
    testWidgets('veri yokken Raporlanacak Veri Yok mesajı görünür',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transactionsProvider.overrideWith(
              (ref) => Stream<List<TransactionModel>>.value(const []),
            ),
            categoriesProvider.overrideWith(
              (ref) => Stream<List<CategoryModel>>.value(const []),
            ),
          ],
          child: const MaterialApp(home: ReportsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Raporlanacak Veri Yok'), findsOneWidget);
    });
  });
}
