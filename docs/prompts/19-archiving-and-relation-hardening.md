# Adım 19 — Hane Arşivleme, Çoklu Hane Ayrılma, İlişki Eşleştirme ve Teslim Arşivi

## Uygulanan Prompt Özeti
Mevcut Bütçem projesinde (16 koleksiyon, 20 ekran, 4 rol: `admin`, `owner`, `member`, `viewer`) mimariyi bozmadan, son denetim raporundaki kalan somut kod, kural ve dokümantasyon eksikleri (`R-08`, `R-09`, `R-12`, `R-13`, `R-14`) kapatıldı ve temiz teslim ZIP arşivi üretildi.

## Yapılan Değişiklikler

1. **Hane Arşivleme Yaşam Döngüsü (`R-12`):**
   - `lib/repositories/household_repository.dart`: `archiveHousehold({required String householdId, required String actorId})` eklendi (`isArchived: true`, `updatedAt`, `audit_logs`).
   - `lib/providers/finance_providers.dart`: `isArchivedHouseholdProvider` eklendi; `canWriteTransactionsProvider` ve `canManageStructureProvider` arşivlenmiş hanelerde `false` döndürecek şekilde güncellendi.
   - `lib/screens/household/household_management_screen.dart` & `lib/screens/dashboard/dashboard_screen.dart`: Yalnızca `owner` rolü için onay dialog'lu **"Çalışma Alanını Arşivle"** aksiyonu, `"Arşivli"` rozeti ve salt okunur bilgi uyarısı eklendi.
   - `firestore.rules`: `isHouseholdNotArchived(householdId)` yardımcısı eklenerek arşivli hanelerde finansal koleksiyonlara ve üye eklemeye yazma kapatıldı; `households` `allow update` kuralına `['name', 'currency', 'approvalThresholdMinor', 'isArchived', 'updatedAt']` alan beyaz listesi eklendi.

2. **Çoklu Hane Ayrılma Düzeltmesi (`R-13`):**
   - `lib/repositories/household_repository.dart`: `leaveHousehold` içinde `users/{userId}` profili okunarak yalnızca `currentActiveHouseholdId == householdId` ise başka bir aktif üyeliğe geçiş yapıldı (yoksa `null`); başka hanede çalışılıyorsa mevcut `activeHouseholdId` korundu.

3. **`firestore.rules` İlişki Eşleştirme Güçlendirmesi (`R-08`, `R-09`, `R-03`):**
   - `bills` `allow update`: `member` ödeme geçişinde (`status == 'paid'`) `getAfter(.../transactions/$(linkedTransactionId)).data` üzerinden `householdId`, `type == 'expense'` ve `amountMinor` eşleşmesi doğrulandı (`status != 'paid'` için yalnızca `'overdue'`).
   - `expense_approvals` `allow create`: `getAfter(.../transactions/$(transactionId)).data` üzerinden `householdId`, `createdBy == auth.uid`, `type == 'expense'` ve `amountMinor` eşleşmesi zorunlu kılındı.
   - `lib/providers/finance_providers.dart` & `lib/repositories/role_admin_repository.dart`: `roles.permissions` alanının yalnızca UI/arayüz politikası olduğu, backend yetkisinin sabit `firestore.rules` kurallarıyla zorlandığı netleştirildi.

4. **PDD Senkronizasyonu ve Doğrulama (`R-14`):**
   - `README.md`, `docs/06-authentication-authorization.md` ve `docs/04-database-design.md` güncellendi (admin sistem/yönetişim audit kapsamı ve Spark plan `R-04`, `R-05`, `R-06` kararları).
   - `test/screens/role_rbac_e2e_test.dart`: Arşivli hane yazma kilidi ve çoklu hane `leaveHousehold` testleri eklendi.

## Gerçek Test ve Analiz Çıktıları
- **`flutter analyze`:** `No issues found! (ran in 8.9s)`
- **`flutter test`:** `00:13 +82: All tests passed!`
