import 'dart:async';

import 'package:butcem/models/models.dart';
import 'package:butcem/providers/auth_providers.dart';
import 'package:butcem/providers/finance_providers.dart';
import 'package:butcem/providers/governance_providers.dart';
import 'package:butcem/screens/dashboard/dashboard_screen.dart';
import 'package:butcem/screens/transactions/transaction_form_screen.dart';
import 'package:butcem/screens/transactions/transaction_list_screen.dart';
import 'package:butcem/widgets/confirm_delete_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 22, 10, 0);

  final sampleAccounts = <AccountModel>[
    AccountModel(
      id: 'acc_1',
      householdId: 'h_1',
      name: 'Nakit Cüzdan',
      balanceMinor: 50000,
      createdBy: 'u_1',
      createdAt: now,
      updatedAt: now,
    ),
    AccountModel(
      id: 'acc_2',
      householdId: 'h_1',
      name: 'Banka Hesabı',
      balanceMinor: 120000,
      createdBy: 'u_1',
      createdAt: now,
      updatedAt: now,
    ),
  ];

  final sampleCategories = <CategoryModel>[
    CategoryModel(
      id: 'cat_1',
      householdId: 'h_1',
      name: 'Market',
      type: CategoryType.expense,
      createdAt: now,
    ),
  ];

  group('TransactionFormScreen widget testleri', () {
    testWidgets('boş başlık ve tutar girildiğinde validasyon mesajları görünür',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            canWriteTransactionsProvider.overrideWithValue(true),
            accountsProvider.overrideWith(
              (ref) => Stream<List<AccountModel>>.value(sampleAccounts),
            ),
            categoriesProvider.overrideWith(
              (ref) => Stream<List<CategoryModel>>.value(sampleCategories),
            ),
          ],
          child: const MaterialApp(home: TransactionFormScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final saveBtn = find.widgetWithText(FilledButton, 'Kaydet');
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.text('Başlık en az 2 karakter olmalıdır.'), findsOneWidget);
      expect(
        find.text("Lütfen 0'dan büyük geçerli bir tutar girin."),
        findsOneWidget,
      );
    });

    testWidgets('transfer türünde kaynak ve hedef hesap aynı olamaz',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            canWriteTransactionsProvider.overrideWithValue(true),
            accountsProvider.overrideWith(
              (ref) => Stream<List<AccountModel>>.value(sampleAccounts),
            ),
            categoriesProvider.overrideWith(
              (ref) => Stream<List<CategoryModel>>.value(sampleCategories),
            ),
          ],
          child: const MaterialApp(home: TransactionFormScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Transfer'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Başlık'),
        'Hesap Aktarımı',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Tutar (₺)'),
        '100',
      );

      // Hedef hesap seçilmediği için validasyon hatası göstermeli
      final saveBtn = find.widgetWithText(FilledButton, 'Kaydet');
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.text('Lütfen hedef hesabı seçin.'), findsOneWidget);
    });

    testWidgets('viewer rolünde form erişimi ve Dashboard FAB gizlenir',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            activeHouseholdIdProvider.overrideWithValue('h_1'),
            activeMembershipRoleProvider.overrideWithValue(HouseholdRole.viewer),
            canWriteTransactionsProvider.overrideWithValue(false),
            canManageStructureProvider.overrideWithValue(false),
            accountsProvider.overrideWith(
              (ref) => Stream<List<AccountModel>>.value(sampleAccounts),
            ),
            categoriesProvider.overrideWith(
              (ref) => Stream<List<CategoryModel>>.value(sampleCategories),
            ),
            transactionsProvider.overrideWith(
              (ref) => Stream<List<TransactionModel>>.value(const []),
            ),
          ],
          child: const MaterialApp(home: DashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Yeni İşlem'), findsNothing);
      expect(find.text('İzleyici (viewer)'), findsOneWidget);
    });

    testWidgets('app_settings.hideBalancesOnHome true iken bakiyeler maskelenir',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            activeHouseholdIdProvider.overrideWithValue('h_1'),
            activeMembershipRoleProvider.overrideWithValue(HouseholdRole.owner),
            canWriteTransactionsProvider.overrideWithValue(true),
            canManageStructureProvider.overrideWithValue(true),
            appSettingsProvider.overrideWith(
              (ref) => Stream<AppSettingsModel?>.value(
                AppSettingsModel(
                  userId: 'u_1',
                  hideBalancesOnHome: true,
                  updatedAt: now,
                ),
              ),
            ),
            accountsProvider.overrideWith(
              (ref) => Stream<List<AccountModel>>.value(sampleAccounts),
            ),
            categoriesProvider.overrideWith(
              (ref) => Stream<List<CategoryModel>>.value(sampleCategories),
            ),
            transactionsProvider.overrideWith(
              (ref) => Stream<List<TransactionModel>>.value(const []),
            ),
          ],
          child: const MaterialApp(home: DashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('•••••• ₺'), findsWidgets);
    });

    testWidgets(
        'TransactionListScreen filtrede listede olmayan accountId/categoryId varsa çökmez',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            activeHouseholdIdProvider.overrideWithValue('h_1'),
            canWriteTransactionsProvider.overrideWithValue(true),
            transactionFilterProvider.overrideWith(
              () => _StaleFilterNotifier(),
            ),
            accountsProvider.overrideWith(
              (ref) => Stream<List<AccountModel>>.value(sampleAccounts),
            ),
            categoriesProvider.overrideWith(
              (ref) => Stream<List<CategoryModel>>.value(sampleCategories),
            ),
            transactionsProvider.overrideWith(
              (ref) => Stream<List<TransactionModel>>.value(const []),
            ),
          ],
          child: const MaterialApp(home: TransactionListScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kriterlere Uygun İşlem Bulunamadı'), findsOneWidget);
    });

    testWidgets('showDeleteConfirmDialog onay ve iptal durumlarını doğru döndürür',
        (tester) async {
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await showDeleteConfirmDialog(
                    context,
                    title: 'Kaydı Sil',
                    message: 'Bu işlem geri alınamaz.',
                  );
                },
                child: const Text('Aç'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Aç'));
      await tester.pumpAndSettle();
      expect(find.text('Kaydı Sil'), findsOneWidget);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(result, isFalse);

      await tester.tap(find.text('Aç'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sil'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    test('HideBalancesOverrideNotifier authState değişiminde sıfırlanır',
        () async {
      final authController = StreamController<User?>();
      addTearDown(authController.close);

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => authController.stream),
        ],
      );
      addTearDown(container.dispose);

      container.listen(hideBalancesOverrideProvider, (_, __) {});

      expect(container.read(hideBalancesOverrideProvider), isNull);
      container.read(hideBalancesOverrideProvider.notifier).toggle(false);
      expect(container.read(hideBalancesOverrideProvider), isTrue);

      authController.add(null);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(container.read(hideBalancesOverrideProvider), isNull);
    });
  });
}

class _StaleFilterNotifier extends TransactionFilterNotifier {
  @override
  TransactionFilter build() => const TransactionFilter(
        accountId: 'deleted_or_other_household_acc',
        categoryId: 'deleted_or_other_household_cat',
      );
}
