# Adım 18 — Kalan Denetim Bulgularının Kapatılması ve Teslim Hazırlığı

## Uygulanan Prompt Özeti
Mevcut Bütçem projesinde (16 koleksiyon, 20 ekran, 4 rol: `admin`, `owner`, `member`, `viewer`) mimariyi bozmadan ve yeni harici bağımlılık/Emulator kurmadan, denetim raporundaki kalan tüm açıkların (`N-01`, `N-02`, `R-03`, `R-05`, `R-08`, `R-09`, `R-12`, `R-13`, `R-14`) kapatılması ve temiz teslim arşivinin hazırlanması.

## Yapılan Değişiklikler

1. **`firestore.rules` Güvenlik ve İlişki Sıkılaştırması:**
   - **Global Admin İzolasyonu (`N-01`, `N-02`):** `notifications` okuma/listeleme/oluşturma kurallarından `isGlobalAdmin()` tamamen çıkarıldı; `audit_logs` okuma kuralında global admin yalnızca sistem/yönetişim olaylarıyla (`roles`, `users`, `households`, `household_members`) sınırlandı; `households` ve `household_members` yazma kurallarından `isGlobalAdmin()` kaldırıldı.
   - **Hane Silme Kapatıldı (`R-12`):** `households` `allow delete: if false;` olarak ayarlandı (`isArchived == true` ile arşivleme).
   - **Fatura, Hedef Katkısı, Onay ve Audit İlişki Doğrulaması (`R-05`, `R-08`, `R-09`):**
     - `bills` `allow update` (`member` ödeme geçişinde `resource.data.status in ['unpaid', 'overdue']` ve `existsAfter(.../transactions/$(linkedTransactionId))`).
     - `goal_contributions` `allow create` (hedef ve hesabın varlığı + aynı `householdId` doğrulaması).
     - `expense_approvals` `allow create` (yalnızca `member` rolü ve `existsAfter(.../transactions/$(transactionId))`).
     - `audit_logs` `allow create` (`entityType` ve `action` beyaz listesi).

2. **İstemci Sağlayıcı, Sorgu & Rol Kataloğu (`R-03`, `R-13`):**
   - `lib/providers/auth_providers.dart`: `activeHouseholdIdProvider` üyelik listesi boşsa `null` döndürecek şekilde güncellendi.
   - `lib/repositories/household_repository.dart`: `leaveHousehold` içinde `users/{userId}.activeHouseholdId` `null` olarak temizlendi.
   - `lib/repositories/role_admin_repository.dart` & `firestore.indexes.json`: Global admin `audit_logs` sorgusu sistem `entityType` listesiyle filtrelendi ve `(entityType ASC, createdAt DESC)` indeksi eklendi.
   - `lib/screens/admin/admin_audit_screen.dart`: Rol düzenleme dialog'unda izinler salt okunur **Rol Politika Özeti** olarak gösterildi; yalnızca Ad, Açıklama ve Öncelik (`priority`) düzenlenebilir bırakıldı.

3. **PDD Senkronizasyonu ve Testler (`R-14`, `N-03`):**
   - `docs/04-database-design.md`, `docs/06-authentication-authorization.md` (numaralandırma `1, 2, 3` düzeltmesi ve `globalRole` istisnası), `docs/12-requirement-traceability.md` ve `README.md` güncellendi.
   - `test/screens/role_rbac_e2e_test.dart`: `activeHouseholdIdProvider` boş üyelik dönüşü testi eklendi.

## Doğrulama Çıktıları
- **`flutter analyze`:** `No issues found! (ran in 6.2s)`
- **`flutter test`:** `00:13 +81: All tests passed!`
