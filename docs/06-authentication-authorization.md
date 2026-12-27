# 06 - Kimlik Doğrulama ve Yetkilendirme (Auth & RBAC)

Bu doküman, **Bütçem** uygulamasının kimlik doğrulama akışını, 4 kullanıcı rolünü (`admin`, `owner`, `member`, `viewer`), ekran/modül/CRUD yetki matrisini ve `firestore.rules` tarafında güvenlik zorlama kurallarını tanımlar.

---

## 1. Rol Tanımları (4 Rol)

| Rol | Kapsam | Tanım |
| :--- | :--- | :--- |
| **`admin`** | Sistem / Alan Yöneticisi | Tüm çalışma alanlarını ve denetim günlüklerini (`audit_logs`) denetleyebilen, sistem rollerini ve yüksek yetkili işlemleri yönetebilen yönetici rolü. |
| **`owner`** | Çalışma Alanı Sahibi | Bir `household` oluşturan veya sahipliği devralan kullanıcı. Üye ekleme/çıkarma, rol atama, hesap/kategori/bütçe yönetimi ve harcama onay/ret yetkisine sahiptir. |
| **`member`** | Aktif Üye | Ortak bütçeye günlük gelir/gider işlemi ekleyebilen, kendi işlemlerini düzenleyebilen, fatura ödeyebilen ve birikim hedefine katkı yapabilen üye. |
| **`viewer`** | Salt Okunur İzleyici | Çalışma alanındaki bakiyeleri, işlemleri, bütçeleri ve raporları görüntüleyebilir; ancak hiçbir finansal veri oluşturamaz, değiştiremez veya silemez. |

---

## 2. Ekran, Modül ve CRUD Yetki Matrisi

> Kısaltmalar: **C** = Create (Oluştur), **R** = Read (Oku), **U** = Update (Güncelle), **D** = Delete (Sil), **Sadece Kendi** = `createdBy == auth.uid`

| Modül / Ekran | `admin` | `owner` | `member` | `viewer` |
| :--- | :--- | :--- | :--- | :--- |
| **Dashboard & Reports** | Erişim Yok *(Özel finansal veri izole)* | R | R | R |
| **Transactions** | Erişim Yok *(Özel finansal veri izole)* | C, R, U, D | C, R, U *(Sadece kendi + approved + eşik altı)*, D *(Sadece kendi + approved)* | R |
| **Accounts / Wallets** | Erişim Yok *(Özel finansal veri izole)* | C, R, U, D | R *(İşlemde bakiye günceller)* | Menüde Gizli |
| **Categories** | Erişim Yok *(Özel finansal veri izole)* | C, R, U, D | R | Menüde Gizli |
| **Budgets & Limits** | Erişim Yok *(Özel finansal veri izole)* | C, R, U, D | R | R *(Salt okunur)* |
| **Recurring Rules** | Erişim Yok *(Özel finansal veri izole)* | C, R, U, D | R *(Salt okunur)* | Erişim Yok *(Route korumalı)* |
| **Bills (Faturalar)** | Erişim Yok *(Özel finansal veri izole)* | C, R, U, D | R, U *(Eşik altıysa `paid` + `linkedTransactionId` + `paidAt` zorunlu)* | Erişim Yok *(Route korumalı)* |
| **Savings Goals** | Erişim Yok *(Özel finansal veri izole)* | C, R, U, D | R | R *(Salt okunur)* |
| **Goal Contributions** | Erişim Yok *(Özel finansal veri izole)* | C, R, U, D | C, R | R *(Salt okunur)* |
| **Expense Approvals** | Erişim Yok *(Özel finansal veri izole)* | R, U *(Onay/Ret)* | C, R, U *(Yalnızca kendi talebini okur; `pending` ise `cancelled` yapabilir)* | Erişim Yok *(Route korumalı)* |
| **Household & Members/Roles** | C, R, U, D + `roles` C, U, D | C, R, U, D *(Kendi alanı, üye eklemede member/viewer)* | R *(Ayrılabilir)* | Erişim Yok *(Route korumalı)* |
| **Notifications** | R, U, D *(Kendi)* + C *(Kendi `userId`)* | R, U, D *(Kendi)* + C *(Kendi `userId` veya onay kararında aktif üyeye)* | R, U, D *(Kendi)* + C *(Kendi `userId`)* | R, U, D *(Kendi — yeni bildirim üretemez)* |
| **Profile & Settings** | R, U *(Kendi)* | R, U *(Kendi)* | R, U *(Kendi)* | R, U *(Kendi)* |
| **Audit Logs & System Roles** | R *(Yalnızca sistem/yönetişim audit kayıtları: `roles`, `users`, `households`, `household_members`)* + `roles` C, U + `households` R *(özet)* | R *(Sadece kendi alanı)* | Erişim Yok *(Route korumalı)* | Erişim Yok *(Route korumalı)* |

---

## 3. Güvenlik Prensibi: Neden UI Gizleme Yeterli Değildir?

Flutter arayüzünde bir butonu (ör. `viewer` rolü için "İşlem Ekle" veya "Hesap Sil" butonunu) gizlemek yalnızca **kullanıcı deneyimi (UX)** içindir; **güvenlik sağlamaz**.
- Kötü niyetli bir kullanıcı veya tersine mühendislik yapan biri, uygulamanın Firebase API anahtarını ve kendi kimlik token'ını kullanarak doğrudan Cloud Firestore REST/SDK uç noktalarına yazma isteği gönderebilir.
- Bu nedenle **her yetkilendirme kuralı `firestore.rules` içinde sunucu tarafında zorlanmalıdır.** UI gizleme ile `firestore.rules` birbirini tamamlar, biri diğerinin yerini tutmaz.

---

## 4. `firestore.rules` Zorlama Stratejisi

Firestore güvenlik kurallarında aşağıdaki yardımcı fonksiyonlar temel alınacaktır:

```javascript
// 1. Oturum kontrolü
function isSignedIn() {
  return request.auth != null;
}

// 2. Sistem admin kontrolü
function isGlobalAdmin() {
  return isSignedIn() &&
    get(/databases/$(database)/documents/users/$(request.auth.uid)).data.globalRole == 'admin';
}

// 3. Çalışma alanı aktif üyelik ve rol kontrolü (O(1) get/exists)
function memberDoc(householdId) {
  return get(/databases/$(database)/documents/household_members/$(householdId + '_' + request.auth.uid));
}

function isHouseholdMember(householdId) {
  return isSignedIn() &&
    exists(/databases/$(database)/documents/household_members/$(householdId + '_' + request.auth.uid)) &&
    memberDoc(householdId).data.status == 'active';
}

function hasRole(householdId, allowedRoles) {
  return isGlobalAdmin() || (
    isHouseholdMember(householdId) &&
    memberDoc(householdId).data.role in allowedRoles
  );
}
```

### Kritik Kural Uygulamaları
1. **`householdId` Değiştirilemezliği:** Güncelleme (`update`) isteklerinde `request.resource.data.householdId == resource.data.householdId` şartı zorunlu tutulur; böylece bir kaydın başka bir çalışma alanına kaçırılması engellenir.
2. **Alan Bazlı Kısıtlama:** `member` rolü bir `transactions` kaydını güncellerken `createdBy == request.auth.uid` kontrolü yapılır ve `approvalStatus` alanını kendi başına `approved` yapması (eğer onay eşiği üstündeyse) engellenir.
3. **`audit_logs` Değiştirilemezliği:** `allow update, delete: if false;` kuralı ile denetim kayıtlarının sonradan silinmesi veya değiştirilmesi tamamen kapatılır.
4. **Kişisel Veri İzolasyonu:** `users/{userId}` ve `app_settings/{userId}` dokümanlarına yalnızca `request.auth.uid == userId` (veya okuma için `isGlobalAdmin()`) erişebilir.
5. **Veri Tipi ve Değer Doğrulama:** `transactions` oluşturma ve güncellemede `isPositiveInt(request.resource.data.amountMinor)` ve `withinMemberApprovalThreshold(...)` ile onay eşiği kontrolleri `firestore.rules` içinde doğrulanır.
6. **Tek Kurucu `owner` Kısıtı:** `household_members` `create` ve `update` kurallarında, yeni çalışma alanı kurucusu (`households.ownerId == request.auth.uid`) dışındaki üye eklemelerinde ve rol değişikliklerinde yalnızca `['member', 'viewer']` rollerine izin verilir.
7. **`member` Onay Talebi İptali:** `expense_approvals` ve `transactions` `update` kurallarında, talebi oluşturan `member` kullanıcısının yalnızca kendi `pending` durumundaki talebini `cancelled` durumuna çekebilmesine izin verilir; `approved` veya `rejected` yapması kesinlikle engellenir.
8. **Global Admin Yönetimi ve Özel Veri İzolasyonu:** `users.globalRole` (`admin` ↔ `user`) güncellemesi yalnızca `isGlobalAdmin()` tarafından yapılabilen tek sistem istisnasıdır; UI ve repository katmanında yöneticinin kendi `admin` yetkisini kaldırması engellenir. `isGlobalAdmin()` yetkisi kullanıcıların özel finansal kayıtlarından (`accounts`, `transactions`, `budgets`, `categories`, `bills`, `recurring_rules`, `savings_goals`, `goal_contributions`, `expense_approvals`, `notifications`), hane üyesi ekleme/silme işlemlerinden ve hane içi finansal `audit_logs` kayıtlarından çıkarılmıştır; yalnızca `users`, `roles`, `households` (read) ve sistem/yönetişim `audit_logs` kayıtlarında geçerlidir.
9. **Alan Değişmezliği ve Onaylı İşlem Koruması:** `households.ownerId` ve `household_members.userId` güncellemelerde değiştirilemez; `expense_approvals` okumaları `member` için `requestedBy == auth.uid` ile sınırlıdır. Onaylanmamış (`pending`/`rejected`/`cancelled`) işlemler `TransactionDetailScreen` veya `TransactionRepository` üzerinden doğrudan düzenlenip silinemez; `member` onaylı gideri düzenlerken yeni tutarı `approvalThresholdMinor` üzerine çıkaramaz.
10. **`viewer` Bildirim Kısıtı ve `recurring_rules` `owner`-Only Kuralı:** `viewer` rolü `notifications` koleksiyonunda yalnızca kendi bildirimlerini okuyup `isRead`/silme işlemi yapabilir, yeni bildirim oluşturamaz (`canWriteMemberContent` şartı). `notifications` `allow create` kuralı kendi `userId`'sine ek olarak yalnızca hane `owner` rolünün onay/ret kararında aktif üye adına bildirim oluşturmasına izin verir. `recurring_rules` oluşturma/güncelleme/silme işlemleri yalnızca `owner` rolüne aittir.
11. **Merkezi İzin Kontrolü (`hasPermissionProvider`):** `roles` koleksiyonundaki `permissions` listesi ile sabit rol sınırları `hasPermissionProvider` üzerinden birleştirilmiştir; `canWriteTransactionsProvider` ve `canManageStructureProvider` global `admin` için `false` döndürür. Açık boş izin listesi (`[]`) ile henüz yüklenmemiş/seed edilmemiş rol dokümanı birbirinden ayrılır.
12. **Owner Üyelik Kilidi & `users` Güncelleme Koruması:** `household_members` `allow delete` kuralında `resource.data.role != 'owner'` şartı zorunludur. `users` `allow update` kuralında `uid`, `email`, `globalRole` ve `createdAt` değişmez; `activeHouseholdId` değişikliğinde aktif `household_members` üyeliği doğrulanır.

---

## 5. Bilinen Spark Plan Sınırları ve Açık Mimari Kararlar (Dürüst Güvenlik Notu)
Bu proje Cloud Functions olmadan ücretsiz **Firebase Spark** planında çalıştığı için aşağıdaki mimari kararlar bilinçli olarak dokümante edilmiştir:
1. **`R-04` İstemci Tarafı `runTransaction` Güveni:** `member` rolü işlem eklerken, fatura öderken veya hedefe katkı yaparken `accounts.balanceMinor`, `budgets.spentMinor` ve `savings_goals.currentAmountMinor` alanlarını istemci SDK üzerinden atomik olarak günceller. Cloud Functions olmadığı için `firestore.rules` güncellenen bakiye farkının arkasındaki işlemin matematiksel doğruluğunu sunucuda yeniden hesaplayamaz; yalnızca alan beyaz listesi (`affectedKeys().hasOnly(...)`) ve rol kontrolü uygular.
2. **`R-05` İstemci Kaynaklı `audit_logs` Yazımı:** Sunucu tetikleyicisi olmadığı için `audit_logs` kayıtları işlem yapan istemcinin `WriteBatch`/`runTransaction` akışı içinde yazılır; `firestore.rules` `actorId == auth.uid`, `entityType`/`action` beyaz listesi ve `update/delete: false` ile bütünlüğü korur.
3. **`R-06` E-posta ile Üye Daveti (`users` `limit <= 1`):** `owner` rolünün çalışma alanına e-posta ile üye ekleyebilmesi için `users` koleksiyonunda `allow list: if isSignedIn() && (isGlobalAdmin() || request.query.limit <= 1);` kuralı tanımlanmıştır. Toplu liste çekimi engellenmiş olsa da, oturum açmış bir kullanıcının tekil sorgularla e-posta kontrolü yapabilmesi Spark plan kapsamında bir tasarım ödünüdür.
4. **İstemci Tarafı Lazy Sync:** `PlanningSyncService` sunucu cron job'ı yerine yalnızca hane `owner` oturum açtığında çalışır; `globalRole == 'admin'`, `member` ve `viewer` oturumlarında tetiklenmez.
