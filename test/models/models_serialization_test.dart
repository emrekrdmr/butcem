import 'package:butcem/models/models.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 21, 19, 0);

  group('16 Model Serileştirme ve Round-Trip Testleri', () {
    test('UserModel toMap/fromMap ve varsayılan alanlar', () {
      final user = UserModel(
        uid: 'u1',
        email: 'emre@example.com',
        displayName: 'Emre Karademir',
        activeHouseholdId: 'h1',
        globalRole: GlobalUserRole.user,
        createdAt: now,
        updatedAt: now,
      );

      final map = user.toMap();
      expect(map['createdAt'], isA<Timestamp>());
      final restored = UserModel.fromMap(map, 'u1');
      expect(restored, user);

      final fallback = UserModel.fromMap(const <String, dynamic>{}, 'u2');
      expect(fallback.uid, 'u2');
      expect(fallback.defaultCurrency, 'TRY');
      expect(fallback.globalRole, GlobalUserRole.user);
    });

    test('RoleModel round-trip', () {
      const role = RoleModel(
        id: 'owner',
        name: 'Alan Sahibi',
        description: 'Tam yetki',
        permissions: <String>['read', 'write'],
        priority: 80,
      );
      expect(RoleModel.fromMap(role.toMap(), 'owner'), role);
    });

    test('HouseholdModel round-trip ve int approvalThresholdMinor', () {
      final household = HouseholdModel(
        id: 'h1',
        name: 'Aile Bütçesi',
        type: HouseholdType.shared,
        currency: 'TRY',
        ownerId: 'u1',
        approvalThresholdMinor: 500000,
        createdAt: now,
        updatedAt: now,
      );
      final restored = HouseholdModel.fromMap(household.toMap(), 'h1');
      expect(restored, household);
      expect(restored.approvalThresholdMinor, isA<int>());
    });

    test('HouseholdMemberModel buildDocId ve round-trip', () {
      expect(HouseholdMemberModel.buildDocId('h1', 'u1'), 'h1_u1');
      final member = HouseholdMemberModel(
        id: 'h1_u1',
        householdId: 'h1',
        userId: 'u1',
        role: HouseholdRole.owner,
        status: MembershipStatus.active,
        joinedAt: now,
      );
      expect(HouseholdMemberModel.fromMap(member.toMap(), 'h1_u1'), member);

      // Bilinmeyen rol/durum güvenli fallback
      final unknown = HouseholdMemberModel.fromMap(
        const <String, dynamic>{'role': 'superman', 'status': 'unknown'},
        'id1',
      );
      expect(unknown.role, HouseholdRole.viewer);
      expect(unknown.status, MembershipStatus.removed);
    });

    test('AccountModel int bakiye alanları ve round-trip', () {
      final account = AccountModel(
        id: 'acc1',
        householdId: 'h1',
        name: 'Banka Hesabı',
        type: AccountType.bank,
        balanceMinor: 125050,
        initialBalanceMinor: 100000,
        createdBy: 'u1',
        createdAt: now,
        updatedAt: now,
      );
      final restored = AccountModel.fromMap(account.toMap(), 'acc1');
      expect(restored, account);
      expect(restored.balanceMinor, isA<int>());
      expect(restored.initialBalanceMinor, isA<int>());
    });

    test('CategoryModel round-trip', () {
      final category = CategoryModel(
        id: 'cat1',
        householdId: 'h1',
        name: 'Market',
        type: CategoryType.expense,
        iconName: 'shopping_cart',
        colorHex: '#2E7D32',
        isDefault: true,
        createdAt: now,
      );
      expect(CategoryModel.fromMap(category.toMap(), 'cat1'), category);
    });

    test('TransactionModel int amountMinor ve round-trip', () {
      final tx = TransactionModel(
        id: 'tx1',
        householdId: 'h1',
        accountId: 'acc1',
        categoryId: 'cat1',
        type: TransactionType.expense,
        amountMinor: 4590,
        title: 'Market Alışverişi',
        note: 'Haftalık',
        transactionDate: now,
        approvalStatus: ApprovalStatus.approved,
        createdBy: 'u1',
        createdAt: now,
        updatedAt: now,
      );
      final restored = TransactionModel.fromMap(tx.toMap(), 'tx1');
      expect(restored, tx);
      expect(restored.amountMinor, isA<int>());
    });

    test('BudgetModel int limitMinor/spentMinor ve round-trip', () {
      final budget = BudgetModel(
        id: 'b1',
        householdId: 'h1',
        categoryId: 'cat1',
        periodMonth: '2026-12',
        limitMinor: 300000,
        spentMinor: 120000,
        createdBy: 'u1',
        createdAt: now,
        updatedAt: now,
      );
      final restored = BudgetModel.fromMap(budget.toMap(), 'b1');
      expect(restored, budget);
      expect(restored.limitMinor, isA<int>());
      expect(restored.spentMinor, isA<int>());
    });

    test('ExpenseApprovalModel round-trip', () {
      final approval = ExpenseApprovalModel(
        id: 'ap1',
        householdId: 'h1',
        transactionId: 'tx1',
        requestedBy: 'u2',
        amountMinor: 750000,
        status: ApprovalStatus.pending,
        createdAt: now,
      );
      expect(ExpenseApprovalModel.fromMap(approval.toMap(), 'ap1'), approval);
    });

    test('SavingsGoalModel round-trip', () {
      final goal = SavingsGoalModel(
        id: 'g1',
        householdId: 'h1',
        title: 'Acil Durum Fonu',
        targetAmountMinor: 5000000,
        currentAmountMinor: 1500000,
        targetDate: now,
        status: SavingsGoalStatus.active,
        createdBy: 'u1',
        createdAt: now,
        updatedAt: now,
      );
      expect(SavingsGoalModel.fromMap(goal.toMap(), 'g1'), goal);
    });

    test('AuditLogModel ve AppSettingsModel round-trip', () {
      final log = AuditLogModel(
        id: 'log1',
        householdId: 'h1',
        actorId: 'u1',
        action: AuditAction.create,
        entityType: 'households',
        entityId: 'h1',
        summary: 'Alan oluşturuldu',
        metadata: const <String, dynamic>{'amountMinor': 1000},
        createdAt: now,
      );
      expect(AuditLogModel.fromMap(log.toMap(), 'log1'), log);

      final settings = AppSettingsModel(
        userId: 'u1',
        themeMode: AppThemePreference.light,
        language: 'tr',
        enableInAppAlerts: true,
        hideBalancesOnHome: false,
        updatedAt: now,
      );
      expect(AppSettingsModel.fromMap(settings.toMap(), 'u1'), settings);
    });
  });
}
