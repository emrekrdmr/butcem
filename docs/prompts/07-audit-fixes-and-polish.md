# Prompt 07 - Denetim Bulgularının Kapatılması ve Son Düzeltmeler

## Uygulanan Prompt Özeti
- **Hedef:** Denetim (audit) raporunda tespit edilen ölü dosya, işlevsel kopukluklar, `firestore.rules` sıkılaştırması ve PDD doküman tutarsızlıklarını tek ve temiz adımda kapatmak.

---

## Uygulanan Değişiklikler Özeti

1. **Ölü Dosya & Rota Temizliği:**
   - Kullanılmayan `lib/screens/home_shell_placeholder_screen.dart` silindi.
   - `lib/core/routing/app_router.dart` içindeki kullanılmayan `AppRoutes.transactions` sabiti kaldırıldı.
2. **İşlevsel Kopuklukların Kapatılması:**
   - `lib/providers/finance_providers.dart` & `lib/screens/dashboard/dashboard_screen.dart`: `hideBalancesProvider` varsayılan değerini `appSettingsProvider` (`app_settings.hideBalancesOnHome`) üzerinden okuyacak şekilde bağlandı.
   - `lib/repositories/household_repository.dart` & `lib/screens/household/household_management_screen.dart`: `member`/`viewer` rolleri için **"Ayrıl"** aksiyonu (`leaveHousehold`) ve `owner`/`admin` için **`approvalThresholdMinor` düzenleme** (`updateApprovalThreshold`) eklendi.
   - `lib/screens/bills/recurring_bills_screen.dart`: Tekrarlayan kural oluşturma dialog'una `nextRunAt` tarih seçicisi eklendi.
   - `lib/screens/transactions/transaction_form_screen.dart`: `member` rolü `approvalThresholdMinor` üzerinde gider girdiğinde işlemin doğrudan yazılması yerine `ExpenseApprovalRepository.createApprovalRequest` üzerinden Harcama Onay Talebi'ne yönlendirilmesi sağlandı.
3. **`firestore.rules` Güvenlik Sıkılaştırması:**
   - `notifications` `allow create` kuralında `viewer` rolünün kendi adına sahte bildirim oluşturması kapatıldı (`householdId != null && canWriteMemberContent(...)`).
   - `transactions` `allow create` kuralına `canCreateApprovedTransaction(...)` eklenerek `member` rolünün onay eşiğini aşan gideri doğrudan `approved` yazması engellendi.
4. **PDD Doküman Eşitleme & Testler:**
   - `docs/01`, `docs/02`, `docs/03`, `docs/06` gerçek kod, rota ve sürümlerle eşitlendi.
   - `test/core/governance_logic_test.dart` ve `test/screens/transaction_form_test.dart` içine `requiresApprovalForExpense` ve `hideBalancesOnHome` testleri eklendi.

---

## Düzeltme Notu (`transactions` `allow create` `permission-denied` Hatası)
- **Kök Neden:** Adım 7'de eklenen `canCreateApprovedTransaction(...)` fonksiyonu hem `canWriteMemberContent` sonrasında tekrar `isOwnerOrAdmin` çağırarak tek doküman kuralı değerlendirmesinde Firestore'un **10 `get()/exists()` çağrı sınırını** (11 çağrıya çıkarak) aşıyor, hem de `let householdData = get(...)` satırını `isOwnerOrAdmin` kısa devresinden önce çalıştırıyordu.
- **Düzeltme:** `firestore.rules` içinde `isOwnerOrAdmin` kısa devresi öne alındı, gereksiz `isOwnerOrAdmin` tekrarı kaldırıldı ve `withinMemberApprovalThreshold(...)` içinde null-safe `.get('approvalThresholdMinor', 0)` kullanıldı.
