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
| **Dashboard & Reports** | R | R | R | R |
| **Transactions** | C, R, U, D | C, R, U, D | C, R, U*(Sadece Kendi)* | R |
| **Accounts / Wallets** | C, R, U, D | C, R, U, D | R *(İşlemde bakiye günceller)* | Menüde Gizli |
| **Categories** | C, R, U, D | C, R, U, D | R | Menüde Gizli |
| **Budgets & Limits** | C, R, U, D | C, R, U, D | R | R *(Salt okunur)* |
| **Recurring Rules** | C, R, U, D | C, R, U, D | R *(Sync güncellemesi)* | Erişim Yok *(Route korumalı)* |
| **Bills (Faturalar)** | C, R, U, D | C, R, U, D | R, U *(Ödendi işaretleme)* | Erişim Yok *(Route korumalı)* |
| **Savings Goals** | C, R, U, D | C, R, U, D | R | R *(Salt okunur)* |
| **Goal Contributions** | C, R, U, D | C, R, U, D | C, R | R *(Salt okunur)* |
| **Expense Approvals** | R, U *(Onay/Ret)* | R, U *(Onay/Ret)* | C, R, U *(Sadece kendi `pending` talebini `cancelled` yapabilir)* | Erişim Yok *(Route korumalı)* |
| **Household & Members/Roles** | C, R, U, D | C, R, U, D *(Kendi alanı, üye eklemede member/viewer)* | R *(Ayrılabilir)* | Erişim Yok *(Route korumalı)* |
| **Notifications** | R, U *(Kendi)* | R, U *(Kendi)* | R, U *(Kendi)* | R, U *(Kendi)* |
| **Profile & Settings** | R, U *(Kendi)* | R, U *(Kendi)* | R, U *(Kendi)* | R, U *(Kendi)* |
| **Audit Logs & System Roles** | R *(Tüm alanlar)* + `roles` C, U + Tüm `households` özeti | R *(Sadece kendi alanı)* | Erişim Yok *(Route korumalı)* | Erişim Yok *(Route korumalı)* |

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
8. **Global Admin Yönetimi:** `users.globalRole` (`admin` ↔ `user`) güncellemesi yalnızca `isGlobalAdmin()` tarafından yapılabilir; UI ve repository katmanında yöneticinin kendi `admin` yetkisini kaldırması engellenir.

---

## 5. Bilinen Spark Plan Sınırları (Dürüst Güvenlik Notu)
Bu proje Cloud Functions olmadan ücretsiz **Firebase Spark** planında çalıştığı için iki mimari sınır bilinçli olarak dokümante edilmiştir:
1. **İstemci Tarafı `runTransaction` Güveni:** `member` rolü işlem eklerken, fatura öderken veya hedefe katkı yaparken `accounts.balanceMinor`, `budgets.spentMinor` ve `savings_goals.currentAmountMinor` alanlarını istemci SDK üzerinden atomik olarak günceller. Cloud Functions olmadığı için `firestore.rules` güncellenen bakiye farkının arkasındaki işlemin matematiksel doğruluğunu sunucuda yeniden hesaplayamaz; yalnızca alan beyaz listesi (`affectedKeys().hasOnly(...)`) ve rol kontrolü uygular.
2. **E-posta ile Üye Daveti (`users` `limit <= 1`):** `owner` rolünün çalışma alanına e-posta ile üye ekleyebilmesi için `users` koleksiyonunda `allow list: if isSignedIn() && (isGlobalAdmin() || request.query.limit <= 1);` kuralı tanımlanmıştır. Toplu liste çekimi engellenmiş olsa da, oturum açmış bir kullanıcının tekil sorgularla e-posta kontrolü yapabilmesi Spark plan kapsamında bir tasarım ödünüdür.
