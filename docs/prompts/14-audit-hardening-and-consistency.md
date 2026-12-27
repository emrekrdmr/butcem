# Adım 14 — Bağımsız Denetim Güvenlik Sıkılaştırması ve Tutarlılık Düzeltmeleri

## Uygulanan Prompt Özeti
Bağımsız teknik denetimde doğrulanan Firestore Rules, işlem onay tutarlılığı, `member` fatura/tekrarlayan kural sınırları, `DashboardSummary` ve e-posta normalizasyonu düzeltmeleri uygulandı.

## Yapılan Değişiklikler

1. **`firestore.rules` Temizliği ve Sıkılaştırması:**
   - `categories` ve `goal_contributions` `allow update` kurallarında yanlışlıkla yer alan `member` talep iptali bloğu kaldırıldı (`isOwnerOrAdmin(...) && householdUnchanged()`).
   - `household_members` `allow update` kuralında `resource.data.role != 'owner'` ve `request.resource.data.userId == resource.data.userId` kilidi eklendi.
   - `households` `allow update` kuralında `request.resource.data.ownerId == resource.data.ownerId` kilidi eklendi.
   - `expense_approvals` `allow read` kuralında `member` rolünün yalnızca kendi taleplerini (`resource.data.requestedBy == request.auth.uid`) okuyabilmesi zorunlu kılındı; `ExpenseApprovalRepository.watchApprovals` ve `expenseApprovalsProvider` `requestedBy` filtresiyle hizalandı.

2. **İşlem Detay ve Harcama Onayı Tutarlılığı:**
   - `lib/screens/transactions/transaction_detail_screen.dart`: `canModify` kontrolüne `currentTx.approvalStatus == ApprovalStatus.approved` şartı eklendi (`pending`/`rejected`/`cancelled` işlemlerde `Düzenle`/`Sil` gizlendi).
   - `lib/repositories/transaction_repository.dart`: `updateTransaction` ve `deleteTransaction` metodlarına onaylanmamış işlem koruma kontrolü eklendi.

3. **`member` Eşik Üstü Fatura Ödeme & Tekrarlayan Kural Uyumu:**
   - `lib/providers/planning_providers.dart`: `PlanningSyncController.syncNow()` yalnızca `owner` veya `admin` oturumlarında çalışacak şekilde sınırlandı.
   - `lib/repositories/bill_repository.dart` & `lib/screens/bills/recurring_bills_screen.dart`: `validateBillPaymentPermission` ile `member` rolünün `approvalThresholdMinor` üzerindeki faturayı doğrudan ödemesi engellendi.

4. **`DashboardSummary`, E-posta Normalizasyonu ve İndeksler:**
   - `lib/core/utils/balance_calculator.dart`: `DashboardSummary.compute` içinde `recentTransactions` yalnızca `ApprovalStatus.approved` işlemlerden üretildi.
   - `lib/repositories/auth_repository.dart`, `household_repository.dart`, `role_admin_repository.dart`: E-posta kaydı `.toLowerCase()` ile normalize edildi, sorgulara eski kayıtlar için fallback eklendi.
   - `firestore.indexes.json`: `expense_approvals` (`householdId, createdAt` ve `householdId, requestedBy, createdAt`) ve `bills` (`householdId, dueDate`) indeksleri eklendi.
