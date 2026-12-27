# Adım 15 — Rol Tutarlılığı, `admin` Veri İzolasyonu ve Güvenlik Sınırları

## Uygulanan Prompt Özeti
Mevcut Bütçem projesinin 16 koleksiyon, 20 ekran ve 4 rollü mimarisi korunarak; `member` düzenleme onay eşiği, `recurring_rules` `owner`-only yetkisi, `globalRole == 'admin'` özel finansal veri izolasyonu, `roles` metadata kataloğu başlığı, `AndroidManifest.xml` uygulama etiketi ve PDD/README senkronizasyonu tamamlandı.

## Yapılan Değişiklikler

1. **`member` Düzenlemede Onay Eşiği Koruması:**
   - `lib/repositories/transaction_repository.dart`: `validateMemberUpdateThreshold(...)` eklendi ve `updateTransaction` içinde `member` rolünün onaylı bir gideri `approvalThresholdMinor` üzerine çıkarması `ValidationException` ile engellendi.
   - `lib/screens/transactions/transaction_form_screen.dart`: Kullanıcıya aynı kural Türkçe `SnackBar` ile gösterildi ve `updateTransaction` çağrısına `actorRole` ile `approvalThresholdMinor` iletildi.
   - `firestore.rules`: `transactions` `allow update` kuralında `member` rolü için `request.resource.data.type != 'expense' || !exceedsApprovalThreshold(resource.data.householdId, request.resource.data.amountMinor)` kontrolü eklendi.

2. **`recurring_rules` Sadece `owner` Yetkisine Alındı:**
   - `lib/screens/bills/recurring_bills_screen.dart`: `Şimdi Senkronize Et` aksiyonu `canManage` (`owner`/`admin`) ile sınırlandı; `member` ve `viewer` kuralları salt okunur görüntüler.
   - `firestore.rules`: `recurring_rules` `allow create, update, delete` kuralları yalnızca `isOwnerOrAdmin(...)` ile sınırlandı (`member` yazma yetkisi kaldırıldı).

3. **`roles` Kataloğu, `admin` Veri İzolasyonu ve `AndroidManifest.xml`:**
   - `lib/screens/admin/admin_audit_screen.dart`: Sekme ve kart başlığı **"Rol Tanımları & Metadata Kataloğu"** olarak güncellendi.
   - `firestore.rules`: `isGlobalAdmin()` yetkisi kullanıcıların özel finansal kayıtlarından (`accounts`, `transactions`, `budgets`, `categories`, `bills`, `recurring_rules`, `savings_goals`, `goal_contributions`, `expense_approvals`) tamamen çıkarıldı; yalnızca sistem/yönetişim koleksiyonlarında (`users`, `roles`, `households`, `household_members`, `audit_logs`, `notifications`) yetkili bırakıldı.
   - `android/app/src/main/AndroidManifest.xml`: `android:label="Bütçem"` olarak güncellendi.

4. **Testler ve PDD Senkronizasyonu:**
   - `test/screens/role_rbac_e2e_test.dart`: `validateMemberUpdateThreshold` ve `RecurringBillsScreen` `member` salt okunur kural testleri eklendi.
   - `docs/06-authentication-authorization.md`, `docs/12-requirement-traceability.md` ve `README.md` güncellendi.
