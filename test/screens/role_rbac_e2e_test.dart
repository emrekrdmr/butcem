import 'package:butcem/models/models.dart';
import 'package:butcem/providers/auth_providers.dart';
import 'package:butcem/providers/finance_providers.dart';
import 'package:butcem/providers/governance_providers.dart';
import 'package:butcem/providers/planning_providers.dart';
import 'package:butcem/screens/approvals/expense_approvals_screen.dart';
import 'package:butcem/screens/budgets/budgets_screen.dart';
import 'package:butcem/screens/main_shell_screen.dart';
import 'package:butcem/screens/transactions/transaction_form_screen.dart';
import 'package:butcem/services/planning_sync_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeUser implements User {
  _FakeUser(this._uid);

  final String _uid;

  @override
  String get uid => _uid;

  @override
  String? get email => '$_uid@butcem.com';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePlanningSyncController extends PlanningSyncController {
  @override
  Future<PlanningSyncResult?> build() async => null;

  @override
  Future<PlanningSyncResult?> syncNow() async => null;
}

class _FakeAuthController extends AuthController {
  @override
  Future<void> build() async {}
}

void main() {
  final now = DateTime(2026, 12, 26, 12, 0);

  Widget buildShellScope({
    required String uid,
    required GlobalUserRole globalRole,
    required HouseholdRole householdRole,
    bool permissionDenied = false,
  }) {
    final profile = UserModel(
      uid: uid,
      email: '$uid@butcem.com',
      displayName: 'Test $uid',
      globalRole: globalRole,
      activeHouseholdId: 'h_1',
      createdAt: now,
      updatedAt: now,
    );
    final membership = HouseholdMemberModel(
      id: 'h_1_$uid',
      householdId: 'h_1',
      userId: uid,
      role: householdRole,
      status: MembershipStatus.active,
      joinedAt: now,
    );
    final household = HouseholdModel(
      id: 'h_1',
      name: 'Ortak Bütçe',
      type: HouseholdType.shared,
      currency: 'TRY',
      ownerId: 'u_owner',
      approvalThresholdMinor: 500000,
      createdAt: now,
      updatedAt: now,
    );

    final isAdmin = globalRole == GlobalUserRole.admin;
    final isViewer = !isAdmin && householdRole == HouseholdRole.viewer;
    final canWrite = isAdmin ||
        householdRole == HouseholdRole.owner ||
        householdRole == HouseholdRole.member;
    final canManage = isAdmin || householdRole == HouseholdRole.owner;

    return ProviderScope(
      overrides: [
        authStateProvider
            .overrideWith((ref) => Stream<User?>.value(_FakeUser(uid))),
        authControllerProvider.overrideWith(_FakeAuthController.new),
        planningSyncControllerProvider.overrideWith(
          _FakePlanningSyncController.new,
        ),
        currentUserProfileProvider.overrideWith(
          (ref) => Stream<UserModel?>.value(profile),
        ),
        userMembershipsProvider.overrideWith(
          (ref) => Stream<List<HouseholdMemberModel>>.value([membership]),
        ),
        activeHouseholdIdProvider.overrideWithValue('h_1'),
        activeMembershipRoleProvider.overrideWithValue(householdRole),
        isGlobalAdminProvider.overrideWithValue(isAdmin),
        isViewerProvider.overrideWithValue(isViewer),
        canWriteTransactionsProvider.overrideWithValue(canWrite),
        canManageStructureProvider.overrideWithValue(canManage),
        userHouseholdsProvider.overrideWith(
          (ref) => Future<List<HouseholdModel>>.value([household]),
        ),
        activeHouseholdProvider.overrideWithValue(household),
        accountsProvider.overrideWith(
          (ref) => Stream<List<AccountModel>>.value(const <AccountModel>[]),
        ),
        categoriesProvider.overrideWith(
          (ref) => Stream<List<CategoryModel>>.value(const <CategoryModel>[]),
        ),
        transactionsProvider.overrideWith(
          (ref) =>
              Stream<List<TransactionModel>>.value(const <TransactionModel>[]),
        ),
        appSettingsProvider.overrideWith(
          (ref) => Stream<AppSettingsModel?>.value(null),
        ),
        unreadNotificationsCountProvider.overrideWithValue(0),
        rolesListProvider.overrideWith(
          (ref) => Stream<List<RoleModel>>.value(const <RoleModel>[]),
        ),
        auditLogsProvider.overrideWith(
          (ref) => Stream<List<AuditLogModel>>.value(const <AuditLogModel>[]),
        ),
        allHouseholdsSummaryProvider.overrideWith(
          (ref) => Future.value(const []),
        ),
      ],
      child: MaterialApp(
        home: MainShellScreen(permissionDenied: permissionDenied),
      ),
    );
  }

  group('4 Rol Menü Görünürlüğü ve Yetki Testleri', () {
    testWidgets('viewer rolünde yasaklı menüler gizlenir ve yetki uyarısı gösterilir',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        buildShellScope(
          uid: 'u_viewer',
          globalRole: GlobalUserRole.user,
          householdRole: HouseholdRole.viewer,
          permissionDenied: true,
        ),
      );
      await tester.pumpAndSettle();

      // Yetki uyarısı SnackBar'ı
      expect(
        find.text('Bu ekrana erişim yetkiniz bulunmuyor.'),
        findsOneWidget,
      );
      // Sistem sekmesi viewer için yok
      expect(find.text('Sistem'), findsNothing);

      // Plan sekmesine geç -> Faturalar & Tekrarlayan Kurallar gizli
      await tester.tap(find.text('Plan'));
      await tester.pumpAndSettle();
      expect(find.text('Bütçeler & Limitler'), findsOneWidget);
      expect(find.text('Birikim Hedefleri'), findsOneWidget);
      expect(find.text('Faturalar & Tekrarlayan Kurallar'), findsNothing);

      // Daha Fazla sekmesine geç -> Onaylar, Üye Yönetimi, Denetim, Finans gizli
      await tester.tap(find.text('Daha Fazla'));
      await tester.pumpAndSettle();
      expect(find.text('Raporlar & İstatistikler'), findsOneWidget);
      expect(find.text('Harcama Onayları'), findsNothing);
      expect(find.text('Bütçe Alanı & Üyeler'), findsNothing);
      expect(find.text('Denetim Kayıtları'), findsNothing);
      expect(find.text('Hesaplar / Cüzdanlar'), findsNothing);
    });

    testWidgets('member rolünde onaylar görünür ama denetim kayıtları gizlidir',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        buildShellScope(
          uid: 'u_member',
          globalRole: GlobalUserRole.user,
          householdRole: HouseholdRole.member,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Daha Fazla'));
      await tester.pumpAndSettle();
      expect(find.text('Harcama Onayları'), findsOneWidget);
      expect(find.text('Bütçe Alanı & Üyeler'), findsOneWidget);
      expect(find.text('Denetim Kayıtları'), findsNothing);
      expect(find.text('Sistem & Rol Yönetimi'), findsNothing);
    });

    testWidgets('owner rolünde denetim kayıtları görünür, sistem sekmesi gizlidir',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        buildShellScope(
          uid: 'u_owner',
          globalRole: GlobalUserRole.user,
          householdRole: HouseholdRole.owner,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sistem'), findsNothing);
      await tester.tap(find.text('Daha Fazla'));
      await tester.pumpAndSettle();
      expect(find.text('Denetim Kayıtları'), findsOneWidget);
      expect(find.text('Sistem & Rol Yönetimi'), findsNothing);
    });

    testWidgets('admin rolünde Sistem sekmesi ve Sistem & Rol Yönetimi görünür',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        buildShellScope(
          uid: 'u_admin',
          globalRole: GlobalUserRole.admin,
          householdRole: HouseholdRole.owner,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sistem'), findsOneWidget);
      await tester.tap(find.text('Daha Fazla'));
      await tester.pumpAndSettle();
      expect(find.text('Sistem & Rol Yönetimi'), findsOneWidget);
    });
  });

  group('Onay Talebi Filtreleme ve İptal Senaryosu', () {
    testWidgets(
        'member yalnızca kendi taleplerini görür ve pending talebini iptal edebilir',
        (tester) async {
      final approvals = <ExpenseApprovalModel>[
        ExpenseApprovalModel(
          id: 'ap_own',
          householdId: 'h_1',
          transactionId: 'tx_1',
          requestedBy: 'u_member',
          amountMinor: 600000,
          status: ApprovalStatus.pending,
          createdAt: now,
        ),
        ExpenseApprovalModel(
          id: 'ap_other',
          householdId: 'h_1',
          transactionId: 'tx_2',
          requestedBy: 'u_other',
          amountMinor: 750000,
          status: ApprovalStatus.pending,
          createdAt: now,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith(
              (ref) => Stream<User?>.value(_FakeUser('u_member')),
            ),
            canWriteTransactionsProvider.overrideWithValue(true),
            canManageStructureProvider.overrideWithValue(false),
            expenseApprovalsProvider.overrideWith(
              (ref) => Stream<List<ExpenseApprovalModel>>.value(approvals),
            ),
          ],
          child: const MaterialApp(home: ExpenseApprovalsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('u_member'), findsOneWidget);
      expect(find.textContaining('u_other'), findsNothing);
      expect(find.text('İptal Et'), findsOneWidget);
      expect(find.text('Onayla'), findsNothing);
      expect(find.text('Reddet'), findsNothing);
    });
  });

  group('Eşik ve Dinamik Bütçe Uyarı Testleri', () {
    test('eşik altı ve eşik üstü harcama kuralları doğru çalışır', () {
      expect(
        requiresApprovalForExpense(
          role: HouseholdRole.member,
          approvalThresholdMinor: 500000,
          type: TransactionType.expense,
          amountMinor: 499999,
          isEditing: false,
        ),
        isFalse,
      );
      expect(
        requiresApprovalForExpense(
          role: HouseholdRole.member,
          approvalThresholdMinor: 500000,
          type: TransactionType.expense,
          amountMinor: 500001,
          isEditing: false,
        ),
        isTrue,
      );
      expect(
        exceedsMemberEditThreshold(
          role: HouseholdRole.member,
          approvalThresholdMinor: 500000,
          type: TransactionType.expense,
          amountMinor: 500001,
          isEditing: true,
        ),
        isTrue,
      );
    });

    testWidgets('BudgetsScreen %85 ve tam %100 uyarı metinlerini gösterir',
        (tester) async {
      final categories = <CategoryModel>[
        CategoryModel(
          id: 'cat_1',
          householdId: 'h_1',
          name: 'Market',
          type: CategoryType.expense,
          colorHex: '#2E7D32',
          createdAt: now,
        ),
        CategoryModel(
          id: 'cat_2',
          householdId: 'h_1',
          name: 'Fatura',
          type: CategoryType.expense,
          colorHex: '#C62828',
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
          spentMinor: 85000,
          createdBy: 'u_owner',
          createdAt: now,
          updatedAt: now,
        ),
        BudgetModel(
          id: 'b_2',
          householdId: 'h_1',
          categoryId: 'cat_2',
          periodMonth: '2026-12',
          limitMinor: 100000,
          spentMinor: 100000,
          createdBy: 'u_owner',
          createdAt: now,
          updatedAt: now,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            canManageStructureProvider.overrideWithValue(false),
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

      expect(
        find.text('Bütçe limitinin %85 seviyesine ulaşıldı.'),
        findsOneWidget,
      );
      expect(
        find.text('Bütçe limitine tam olarak ulaşıldı!'),
        findsOneWidget,
      );
    });
  });
}
