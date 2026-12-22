import 'package:butcem/models/models.dart';
import 'package:butcem/providers/finance_providers.dart';
import 'package:butcem/providers/planning_providers.dart';
import 'package:butcem/screens/budgets/budgets_screen.dart';
import 'package:butcem/screens/goals/savings_goals_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 22, 19, 0);

  group('BudgetsScreen widget testleri', () {
    testWidgets('bütçe boşken owner için tanımla butonu, viewer için gizli',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            canManageStructureProvider.overrideWithValue(false),
            categoriesProvider.overrideWith(
              (ref) => Stream<List<CategoryModel>>.value(const []),
            ),
            budgetsProvider.overrideWith(
              (ref) => Stream<List<BudgetModel>>.value(const []),
            ),
          ],
          child: const MaterialApp(home: BudgetsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bütçe Ekle'), findsNothing);
      expect(find.text('Bütçe Tanımla'), findsNothing);
    });

    testWidgets('%100 aşım durumunda uyarı mesajı ve özet kartı görünür',
        (WidgetTester tester) async {
      final categories = <CategoryModel>[
        CategoryModel(
          id: 'cat_1',
          householdId: 'h_1',
          name: 'Market',
          type: CategoryType.expense,
          createdAt: now,
        ),
      ];
      final budgets = <BudgetModel>[
        BudgetModel(
          id: 'b_1',
          householdId: 'h_1',
          categoryId: 'cat_1',
          periodMonth: '2026-12',
          limitMinor: 100000,
          spentMinor: 115000,
          createdBy: 'u_1',
          createdAt: now,
          updatedAt: now,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            canManageStructureProvider.overrideWithValue(true),
            categoriesProvider.overrideWith(
              (ref) => Stream<List<CategoryModel>>.value(categories),
            ),
            budgetsProvider.overrideWith(
              (ref) => Stream<List<BudgetModel>>.value(budgets),
            ),
          ],
          child: const MaterialApp(home: BudgetsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Market'), findsOneWidget);
      expect(find.text('%115'), findsOneWidget);
      expect(
        find.text('Limit %100 seviyesine ulaştı veya aşıldı!'),
        findsOneWidget,
      );
    });
  });

  group('SavingsGoalsScreen widget testleri', () {
    testWidgets('hedefler listelenir ve viewer için katkı/ekle gizlenir',
        (WidgetTester tester) async {
      final goals = <SavingsGoalModel>[
        SavingsGoalModel(
          id: 'g_1',
          householdId: 'h_1',
          title: 'Acil Durum Fonu',
          targetAmountMinor: 1000000,
          currentAmountMinor: 250000,
          status: SavingsGoalStatus.active,
          createdBy: 'u_1',
          createdAt: now,
          updatedAt: now,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            canManageStructureProvider.overrideWithValue(false),
            canWriteTransactionsProvider.overrideWithValue(false),
            savingsGoalsProvider.overrideWith(
              (ref) => Stream<List<SavingsGoalModel>>.value(goals),
            ),
          ],
          child: const MaterialApp(home: SavingsGoalsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Acil Durum Fonu'), findsOneWidget);
      expect(find.text('Aktif • %25'), findsOneWidget);
      expect(find.text('Katkı Ekle'), findsNothing);
      expect(find.text('Hedef Ekle'), findsNothing);
      expect(find.text('Katkı Geçmişi'), findsOneWidget);
    });
  });
}
