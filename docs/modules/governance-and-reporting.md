# Modül 4: Onaylar, Bildirimler, Raporlar ve Çoklu Rol Yönetimi

## 1. Modülün Amacı
Ortak/aile bütçe çalışma alanlarında harcama onay akışını (`expense_approvals`), uygulama içi bildirim merkezini (`notifications`), gerçek veriye dayalı dönem/kategori/6 aylık nakit akışı raporlarını, çalışma alanı ve üye/rol yönetimini (`households`, `household_members`), kullanıcı profil/ayarlarını (`users`, `app_settings`) ve denetim/sistem rol yönetimini (`audit_logs`, `roles`) sağlar.

---

## 2. Kapsanan Ekranlar (19 Ekranın 13–19'u)
13. `ExpenseApprovalsScreen` (`/approvals`): Bekleyen, onaylanan, reddedilen ve iptal edilen talepler; `member` yalnızca kendi gönderdiği talepleri görür ve `pending` talebini `İptal Et` ile `cancelled` durumuna çekebilir, `owner`/`admin` onay/ret kararı verir (`viewer` için gizli ve route korumalı).
14. `ReportsScreen` (`/reports`): Dönem seçici (`yyyy-MM`), Gelir/Gider bar karşılaştırması, kategori bazlı dağılım ve son 6 ay nakit akışı.
15. `NotificationsScreen` (`/notifications`): Okunmamış vurgulu bildirim listesi, tümünü okundu yapma ve silme.
16. `HouseholdManagementScreen` (`/households`): Çalışma alanı seçme/oluşturma, onay eşiği (`approvalThresholdMinor`) düzenleme, e-posta veya UID ile `member`/`viewer` üye ekleme (kayıtsız e-posta ve mükerrer üye engeli ile), rol değiştirme ve üye çıkarma (`viewer` için gizli ve route korumalı).
17. `ProfileScreen` (`/profile`): Ad soyad düzenleme, rol/e-posta görüntüleme, şifre sıfırlama e-postası ve çıkış.
18. `SettingsScreen` (`/settings`): `app_settings` üzerinden canlı tema (`system`/`light`/`dark`), bakiye gizleme ve uyarı tercihleri.
19. `AdminAuditScreen` (`/audit-logs`): `owner` için yalnızca kendi çalışma alanının `audit_logs` kayıtları; `globalRole == 'admin'` için ek olarak **"Sistem & Rol Yönetimi"** sekmesi altında tüm sistem `audit_logs` kayıtları, düzenlenebilir `roles` tanımları, e-posta ile `users.globalRole` (`admin` ↔ `user`) yönetimi ve tüm `households` özet listesi (üye/işlem sayıları).

---

## 3. Onay Akışı ve Atomik Tutarlılık
- `ExpenseApprovalRepository.createApprovalRequest`, `transactions` içine `approvalStatus: 'pending'` ile bir işlem ve `expense_approvals` içine `status: 'pending'` ile bir talep yazar. Bekleyen işlem hesap bakiyesini ve bütçeyi **etkilemez**.
- `ExpenseApprovalRepository.decideApproval` (`owner`/`admin`) tek `runTransaction` içinde:
  - Onaylandıysa: `expense_approvals.status = 'approved'`, `transactions.approvalStatus = 'approved'`, `accounts.balanceMinor -= amountMinor`, eşleşen `budgets.spentMinor += amountMinor`, hedef kullanıcıya `notifications` ve `audit_logs` (`APPROVE`) yazar.
  - Reddedildiyse: `rejected`, red nedeni, bildirim ve `audit_logs` (`REJECT`) yazar.

---

## 4. Güvenlik ve `firestore.rules` Uyumu
- Üye daveti sırasında `owner` rolünün hedef kullanıcıyı e-posta ile bulabilmesi için `firestore.rules` içinde `users` koleksiyonuna `allow list: if isSignedIn() && (isGlobalAdmin() || request.query.limit <= 1);` kuralı eklenmiştir; toplu kullanıcı listelemesi hâlâ kapalıdır.
- `household_members` `create` ve `update` kurallarında, yeni çalışma alanı kurucusu (`households.ownerId == request.auth.uid`) dışında `owner` rolü atanması engellenmiştir (`role in ['member', 'viewer']`).
- `audit_logs` okuma yalnızca `owner` ve `admin` rollerine açıktır; `app_router.dart` içinde `/audit-logs` ve `viewer` için yasaklı rotalar yetki uyarısıyla Dashboard'a yönlendirilir.
- Davet edilen kullanıcıların `DashboardScreen` ve `_MoreTab` içindeki **Çalışma Alanı Seçici** ile ortak bütçe alanına anında geçiş yapabilmesi sağlanmıştır.
