# Adım 12 — Faz 2: Operasyonel İyileştirmeler ve 4 Rol Uçtan Uca Testleri

## Uygulanan Prompt Özeti
Mevcut 16 koleksiyon, 20 ekran ve 4 rollü (`admin`, `owner`, `member`, `viewer`) mimari korunarak; üye ekleme e-posta/mükerrer kontrolleri, `member` bekleyen onay talebi iptali (`cancelled`), kritik yönetim işlemlerinin tam `audit_logs` kapsamı, `admin` üzerinden `users.globalRole` yönetimi ve 4 rol uçtan uca doğrulama testleri tamamlandı.

## Yapılan Değişiklikler

1. **Kayıtlı Olmayan E-posta ve Mükerrer Üye Koruması (`household_repository.dart`):**
   - E-posta ile üye eklemede kullanıcı bulunamazsa net uyarı: `"Bu e-posta adresiyle kayıtlı bir kullanıcı bulunamadı. Kullanıcının önce uygulamaya kayıt olması gerekir."`
   - Aynı çalışma alanında zaten aktif üye olan kullanıcı için net uyarı: `"Bu kullanıcı zaten bu çalışma alanının üyesi."`

2. **`member` Rolünün Bekleyen Onay Talebini İptal Etmesi:**
   - `lib/models/transaction_model.dart`: `ApprovalStatus.cancelled` eklendi.
   - `lib/repositories/expense_approval_repository.dart`: `cancelApproval(...)` metodu ile `runTransaction` içinde `expense_approvals.status = 'cancelled'`, `transactions.approvalStatus = 'cancelled'` (bakiye/bütçe etkilenmeden) ve `audit_logs` kaydı yazıldı.
   - `lib/screens/approvals/expense_approvals_screen.dart`: `İptal` sekmesi ve talep sahibinin `pending` talepleri için onay dialog'lu `İptal Et` aksiyonu eklendi.
   - `firestore.rules`: `expense_approvals` ve `transactions` `update` kurallarında `member` rolünün yalnızca kendi `pending` talebini `cancelled` yapabilmesi sağlandı; `approved`/`rejected` yapması engellendi.

3. **Kritik Yönetim İşlemleri `audit_logs` Kaydı ve Global Admin Yönetimi:**
   - `lib/repositories/role_admin_repository.dart`: `updateRole(...)` içine `audit_logs` (`ROLE_CHANGE`) yazımı eklendi; `updateUserGlobalRoleByEmail(...)` ile `admin` ↔ `user` geçişi ve kendi `admin` yetkisini kaldırma engeli eklendi.
   - `lib/screens/admin/admin_audit_screen.dart`: `Rol Tanımları` sekmesine **Global Sistem Yöneticisi (admin) Yönetimi** kartı ve dialog'u eklendi.

4. **4 Rol Uçtan Uca Senaryo Testleri & PDD Senkronizasyonu:**
   - `test/screens/role_rbac_e2e_test.dart`: `admin`, `owner`, `member`, `viewer` rolleri için menü görünürlüğü, route koruması (`?denied=1`), onay/iptal akışı, eşik kontrolü ve dinamik bütçe uyarı testleri eklendi.
   - `docs/06-authentication-authorization.md` ve `docs/modules/governance-and-reporting.md` güncellendi.
