# 04 - Veritabanı Tasarımı (Cloud Firestore)

Bu doküman, **Bütçem** uygulamasının Cloud Firestore NoSQL veri modelini, 16 koleksiyonun tamamının şemasını, ilişkilerini, CRUD izinlerini, bileşik indeks (composite index) gereksinimlerini ve finansal tutarlılık kurallarını tanımlar.

> **Önemli Not (Para Birimi ve Tutar Temsili):** Kayan nokta (`double`) yuvarlama hatalarını önlemek amacıyla tüm parasal tutarlar kuruş/alt birim cinsinden `int` (`amountMinor`, `balanceMinor`, `limitMinor` vb.) olarak saklanır. Örneğin `125,50 TRY` değeri `12550` olarak tutulur.

---

## 1. Koleksiyonlar ve Şema Tanımları (16 Koleksiyon)

### 1.1 `users`
Kullanıcı profil bilgilerini tutar. Doküman ID = Firebase Auth `uid`.

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `uid` | `string` | Evet | Firebase Auth kullanıcı ID'si |
| `email` | `string` | Evet | Kullanıcı e-posta adresi |
| `displayName` | `string` | Evet | Görünen ad-soyad |
| `photoUrl` | `string?` | Hayır | Profil fotoğrafı URL'si |
| `defaultCurrency` | `string` | Evet | Varsayılan para birimi (`TRY`, `USD`, `EUR`) |
| `activeHouseholdId` | `string?` | Hayır | FK -> `households.id` (Son seçilen çalışma alanı) |
| `globalRole` | `string` | Evet | `user` veya `admin` (Varsayılan: `user`) |
| `createdAt` | `timestamp` | Evet | Oluşturulma zamanı |
| `updatedAt` | `timestamp` | Evet | Son güncelleme zamanı |

- **CRUD İzinleri:** Kendi profilini okuma/güncelleme (`uid == auth.uid`); yeni kayıt sırasında oluşturma; silme kapalı. `admin` okuyabilir.
- **Bileşik İndeks:** `email` tekil sorgu (tek alan indeksi yeterli).

---

### 1.2 `roles`
Sistem ve çalışma alanı rollerinin tanımlarını ve meta verilerini tutar. Doküman ID = Rol kodu (`admin`, `owner`, `member`, `viewer`).

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `id` | `string` | Evet | `admin`, `owner`, `member`, `viewer` |
| `name` | `string` | Evet | Görünen rol adı (Türkçe) |
| `description` | `string` | Evet | Rol yetki özeti |
| `permissions` | `array<string>` | Evet | İzin anahtarları listesi |
| `priority` | `int` | Evet | Yetki hiyerarşi düzeyi (`100` admin, `80` owner, `50` member, `10` viewer) |

- **CRUD İzinleri:** Oturum açmış tüm kullanıcılar okuyabilir (`read: true`). Yazma, varsayılan 4 rolü seed etme ve rol açıklamalarını/izin özetlerini düzenleme yalnızca `globalRole == 'admin'` kullanıcısı tarafından yapılabilir.
- **Bileşik İndeks:** Gerekli değil.

---

### 1.3 `households`
Bireysel ve ortak/aile bütçe çalışma alanlarını temsil eder.

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `id` | `string` | Evet | Doküman ID |
| `name` | `string` | Evet | Çalışma alanı adı (ör. "Kişisel Bütçem", "Aile Bütçesi") |
| `type` | `string` | Evet | `personal` veya `shared` |
| `currency` | `string` | Evet | Çalışma alanı ana para birimi (`TRY`) |
| `ownerId` | `string` | Evet | FK -> `users.uid` |
| `approvalThresholdMinor` | `int?` | Hayır | Ortak alanda bu tutar üzerindeki giderler onaya düşer |
| `isArchived` | `bool` | Evet | Arşiv durumu (Varsayılan: `false`) |
| `createdAt` | `timestamp` | Evet | Oluşturulma zamanı |
| `updatedAt` | `timestamp` | Evet | Son güncelleme zamanı |

- **CRUD İzinleri:** Aktif üyeler ve global `admin` (özet listesi için) okuyabilir; oturum açmış (global `admin` olmayan) kullanıcı oluşturabilir (`ownerId == auth.uid`); güncelleme (`ownerId` değişmez, `isArchived` ile arşivleme dahil) yalnızca hane `owner` rolü; fiziksel silme (`delete: false`) veri bütünlüğü nedeniyle kapalıdır.
- **Bileşik İndeks:** `ownerId ASC, isArchived ASC, createdAt DESC`.

---

### 1.4 `household_members`
Kullanıcılar ile `households` arasındaki çoka-çok (N:M) ilişkiyi ve çalışma alanı bazlı rolü tutar. Önerilen Doküman ID: `{householdId}_{userId}` (Rules içinde `exists()` / `get()` ile O(1) doğrulama sağlar).

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `id` | `string` | Evet | `{householdId}_{userId}` |
| `householdId` | `string` | Evet | FK -> `households.id` |
| `userId` | `string` | Evet | FK -> `users.uid` |
| `role` | `string` | Evet | `owner`, `member`, `viewer` |
| `status` | `string` | Evet | `active`, `invited`, `removed` |
| `invitedBy` | `string?` | Hayır | FK -> `users.uid` |
| `joinedAt` | `timestamp` | Evet | Katılım zamanı |

- **CRUD İzinleri:** Aynı `householdId` aktif üyeleri ve global `admin` okuyabilir; üye ekleme (`member`/`viewer`), rol değiştirme ve çıkarma yalnızca o alanın `owner` rolü tarafından yapılabilir (global `admin` hane üyesi ekleyemez/düzenleyemez). Yeni çalışma alanı kurucusu (`households.ownerId == auth.uid`) dışındaki üye eklemelerinde ve rol güncellemelerinde yalnızca `member` veya `viewer` rolleri atanabilir (`owner` rolü atanamaz ve `owner` üyelik kaydı doğrudan silinemez). `member` ve `viewer` rolleri kendi üyeliklerinden ayrılabilir (`delete`).
- **Bileşik İndeks:** `userId ASC, status ASC, joinedAt DESC` (Kullanıcının aktif alanlarını listelemek için); `householdId ASC, role ASC`.

---

### 1.5 `accounts`
Nakit, banka hesabı, kredi kartı veya dijital cüzdanları tutar.

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `id` | `string` | Evet | Doküman ID |
| `householdId` | `string` | Evet | FK -> `households.id` |
| `name` | `string` | Evet | Hesap adı (ör. "Ziraat Vadesiz", "Nakit Cüzdan") |
| `type` | `string` | Evet | `cash`, `bank`, `credit_card`, `investment`, `other` |
| `currency` | `string` | Evet | Para birimi kodu (`TRY`) |
| `balanceMinor` | `int` | Evet | Güncel bakiye (kuruş cinsinden) |
| `initialBalanceMinor` | `int` | Evet | Açılış bakiyesi |
| `isArchived` | `bool` | Evet | Arşiv durumu |
| `createdBy` | `string` | Evet | FK -> `users.uid` |
| `createdAt` | `timestamp` | Evet | Oluşturulma zamanı |
| `updatedAt` | `timestamp` | Evet | Son güncelleme zamanı |

- **CRUD İzinleri:** Tüm aktif üyeler okuyabilir; oluşturma/güncelleme/arşivleme `owner` ve `admin`. (`member` işlem eklerken bakiye güncellemesini atomik transaction ile yapar.)
- **Bileşik İndeks:** `householdId ASC, isArchived ASC, name ASC`.

---

### 1.6 `categories`
Gelir ve gider kategorilerini tutar.

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `id` | `string` | Evet | Doküman ID |
| `householdId` | `string` | Evet | FK -> `households.id` |
| `name` | `string` | Evet | Kategori adı (ör. "Market", "Maaş", "Fatura") |
| `type` | `string` | Evet | `income` veya `expense` |
| `iconName` | `string` | Evet | Material icon anahtarı |
| `colorHex` | `string` | Evet | Renk kodu (ör. `#2E7D32`) |
| `isDefault` | `bool` | Evet | Sistem varsayılanı mı |
| `isArchived` | `bool` | Evet | Pasif/arşiv durumu |
| `createdAt` | `timestamp` | Evet | Oluşturulma zamanı |

- **CRUD İzinleri:** Tüm aktif üyeler okuyabilir; ekleme/düzenleme/silme `owner` ve `admin`.
- **Bileşik İndeks:** `householdId ASC, type ASC, isArchived ASC, name ASC`.

---

### 1.7 `transactions`
Tüm gelir, gider ve hesaplar arası transfer işlemlerini tutar.

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `id` | `string` | Evet | Doküman ID |
| `householdId` | `string` | Evet | FK -> `households.id` |
| `accountId` | `string` | Evet | FK -> `accounts.id` (Kaynak hesap) |
| `toAccountId` | `string?` | Hayır | FK -> `accounts.id` (Yalnızca `transfer` türünde hedef hesap) |
| `categoryId` | `string?` | Hayır | FK -> `categories.id` (`transfer` dışında zorunlu) |
| `type` | `string` | Evet | `income`, `expense`, `transfer` |
| `amountMinor` | `int` | Evet | Pozitif işlem tutarı (kuruş cinsinden, `> 0`) |
| `currency` | `string` | Evet | Para birimi |
| `title` | `string` | Evet | Kısa işlem başlığı |
| `note` | `string?` | Hayır | Açıklama / detay notu |
| `transactionDate` | `timestamp` | Evet | İşlemin gerçekleştiği tarih |
| `approvalStatus` | `string` | Evet | `approved`, `pending`, `rejected`, `cancelled` |
| `recurringRuleId` | `string?` | Hayır | FK -> `recurring_rules.id` (Otomatik üretildiyse) |
| `idempotencyKey` | `string?` | Hayır | Tekrarlayan kural mükerrer kayıt önleme anahtarı |
| `createdBy` | `string` | Evet | FK -> `users.uid` |
| `createdAt` | `timestamp` | Evet | Kayıt zamanı |
| `updatedAt` | `timestamp` | Evet | Güncelleme zamanı |

- **CRUD İzinleri:** Tüm aktif üyeler okuyabilir. `owner`, `admin` ve `member` oluşturabilir. Güncelleme/silme: `owner` ve `admin` tümünü; `member` yalnızca kendi oluşturduğu (`createdBy == auth.uid`) kayıtları düzenleyebilir. `viewer` yazamaz.
- **Bileşik İndeks:**
  - `householdId ASC, transactionDate DESC`
  - `householdId ASC, type ASC, transactionDate DESC`
  - `householdId ASC, categoryId ASC, transactionDate DESC`
  - `householdId ASC, accountId ASC, transactionDate DESC`

---

### 1.8 `budgets`
Kategori bazlı aylık veya belirli dönemlik harcama limitlerini tutar.

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `id` | `string` | Evet | Doküman ID |
| `householdId` | `string` | Evet | FK -> `households.id` |
| `categoryId` | `string` | Evet | FK -> `categories.id` |
| `periodMonth` | `string` | Evet | `YYYY-MM` formatında dönem (ör. `2026-12`) |
| `limitMinor` | `int` | Evet | Belirlenen limit tutarı (`> 0`) |
| `spentMinor` | `int` | Evet | Dönem içinde harcanan tutar (atomik güncellenir) |
| `alertThresholdPercent` | `int` | Evet | Uyarı yüzdesi (Varsayılan: `80`) |
| `createdBy` | `string` | Evet | FK -> `users.uid` |
| `createdAt` | `timestamp` | Evet | Oluşturulma zamanı |
| `updatedAt` | `timestamp` | Evet | Güncelleme zamanı |

- **CRUD İzinleri:** Tüm aktif üyeler okuyabilir; bütçe oluşturma/güncelleme/silme `owner` ve `admin`.
- **Bileşik İndeks:** `householdId ASC, periodMonth ASC, categoryId ASC`.

---

### 1.9 `recurring_rules`
Düzenli tekrarlayan gelir/gider kurallarını tutar (ör. aylık maaş, kira).

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `id` | `string` | Evet | Doküman ID |
| `householdId` | `string` | Evet | FK -> `households.id` |
| `accountId` | `string` | Evet | FK -> `accounts.id` |
| `categoryId` | `string` | Evet | FK -> `categories.id` |
| `type` | `string` | Evet | `income` veya `expense` |
| `title` | `string` | Evet | Kural adı (ör. "Ev Kirası") |
| `amountMinor` | `int` | Evet | Tutar (`> 0`) |
| `frequency` | `string` | Evet | `daily`, `weekly`, `monthly`, `yearly` |
| `nextRunAt` | `timestamp` | Evet | Bir sonraki çalışma tarihi |
| `lastRunAt` | `timestamp?` | Hayır | Son çalışma tarihi |
| `isActive` | `bool` | Evet | Kural aktif mi |
| `createdBy` | `string` | Evet | FK -> `users.uid` |
| `createdAt` | `timestamp` | Evet | Oluşturulma zamanı |

- **CRUD İzinleri:** Tüm aktif üyeler okuyabilir; oluşturma/düzenleme/silme `owner` ve `admin` (uygulama açılışında senkronizasyon sırasında `nextRunAt` güncellemesi `member` dahil tetiklenebilir veya yetkili kullanıcıya kısıtlanır).
- **Bileşik İndeks:** `householdId ASC, isActive ASC, nextRunAt ASC`.

---

### 1.10 `bills`
Tek seferlik veya dönemsel faturaları ve son ödeme tarihlerini tutar.

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `id` | `string` | Evet | Doküman ID |
| `householdId` | `string` | Evet | FK -> `households.id` |
| `accountId` | `string?` | Hayır | FK -> `accounts.id` (Ödenen hesap) |
| `categoryId` | `string` | Evet | FK -> `categories.id` |
| `title` | `string` | Evet | Fatura adı (ör. "Elektrik Faturası") |
| `amountMinor` | `int` | Evet | Fatura tutarı (`> 0`) |
| `dueDate` | `timestamp` | Evet | Son ödeme tarihi |
| `status` | `string` | Evet | `unpaid`, `paid`, `overdue` |
| `paidAt` | `timestamp?` | Hayır | Ödendiği tarih |
| `linkedTransactionId` | `string?` | Hayır | FK -> `transactions.id` |
| `createdBy` | `string` | Evet | FK -> `users.uid` |
| `createdAt` | `timestamp` | Evet | Oluşturulma zamanı |

- **CRUD İzinleri:** Tüm aktif üyeler okuyabilir; oluşturma/silme `owner` ve `admin`; ödeme işaretleme `owner`, `admin`, `member`.
- **Bileşik İndeks:** `householdId ASC, status ASC, dueDate ASC`.

---

### 1.11 `savings_goals`
Birikim hedeflerini tutar.

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `id` | `string` | Evet | Doküman ID |
| `householdId` | `string` | Evet | FK -> `households.id` |
| `title` | `string` | Evet | Hedef adı (ör. "Acil Durum Fonu") |
| `targetAmountMinor` | `int` | Evet | Hedeflenen tutar (`> 0`) |
| `currentAmountMinor` | `int` | Evet | Şu ana kadar biriken tutar |
| `targetDate` | `timestamp?` | Hayır | Hedeflenen tamamlanma tarihi |
| `status` | `string` | Evet | `active`, `completed`, `cancelled` |
| `createdBy` | `string` | Evet | FK -> `users.uid` |
| `createdAt` | `timestamp` | Evet | Oluşturulma zamanı |
| `updatedAt` | `timestamp` | Evet | Son güncelleme zamanı |

- **CRUD İzinleri:** Tüm aktif üyeler okuyabilir; hedef oluşturma/düzenleme/silme `owner` ve `admin`.
- **Bileşik İndeks:** `householdId ASC, status ASC, createdAt DESC`.

---

### 1.12 `goal_contributions`
Birikim hedeflerine yapılan her bir para aktarımını/katkıyı tutar.

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `id` | `string` | Evet | Doküman ID |
| `householdId` | `string` | Evet | FK -> `households.id` |
| `goalId` | `string` | Evet | FK -> `savings_goals.id` |
| `accountId` | `string` | Evet | FK -> `accounts.id` (Katkının çıktığı hesap) |
| `amountMinor` | `int` | Evet | Katkı tutarı (`> 0`) |
| `contributedBy` | `string` | Evet | FK -> `users.uid` |
| `note` | `string?` | Hayır | Açıklama |
| `contributedAt` | `timestamp` | Evet | Katkı tarihi |

- **CRUD İzinleri:** Tüm aktif üyeler okuyabilir; `owner`, `admin`, `member` katkı ekleyebilir; silme yalnızca `owner` ve `admin`.
- **Bileşik İndeks:** `householdId ASC, goalId ASC, contributedAt DESC`.

---

### 1.13 `expense_approvals`
Ortak bütçelerde onay eşiği üzerindeki harcamalar için onay taleplerini tutar.

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `id` | `string` | Evet | Doküman ID |
| `householdId` | `string` | Evet | FK -> `households.id` |
| `transactionId` | `string` | Evet | FK -> `transactions.id` |
| `requestedBy` | `string` | Evet | FK -> `users.uid` |
| `amountMinor` | `int` | Evet | Talep edilen tutar |
| `status` | `string` | Evet | `pending`, `approved`, `rejected`, `cancelled` |
| `reviewedBy` | `string?` | Hayır | FK -> `users.uid` |
| `reviewNote` | `string?` | Hayır | Onay/ret açıklaması |
| `createdAt` | `timestamp` | Evet | Talep tarihi |
| `reviewedAt` | `timestamp?` | Hayır | Karar tarihi |

- **CRUD İzinleri:** Okuma yalnızca hane `owner` rolü ve talebi oluşturan `member` (`requestedBy == auth.uid`); talep oluşturma hane `owner` ve `member`; onay/ret kararı (`approved`/`rejected`) yalnızca hane `owner`; talep sahibi `member` yalnızca kendi `pending` talebini `cancelled` durumuna çekebilir (global `admin` özel finansal kayıtlara erişemez).
- **Bileşik İndeks:** `householdId ASC, createdAt DESC`, `householdId ASC, requestedBy ASC, createdAt DESC`, `householdId ASC, status ASC, createdAt DESC`.

---

### 1.14 `notifications`
Uygulama içi bildirimleri (bütçe aşımı, yaklaşan fatura, onay durumu) tutar.

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `id` | `string` | Evet | Doküman ID |
| `userId` | `string` | Evet | FK -> `users.uid` (Hedef kullanıcı) |
| `householdId` | `string?` | Hayır | FK -> `households.id` |
| `type` | `string` | Evet | `budget_alert`, `bill_due`, `approval_update`, `system` |
| `title` | `string` | Evet | Bildirim başlığı |
| `body` | `string` | Evet | Bildirim metni |
| `isRead` | `bool` | Evet | Okundu bilgisi |
| `relatedEntityId` | `string?` | Hayır | İlgili kayıt ID'si |
| `createdAt` | `timestamp` | Evet | Oluşturulma zamanı |

- **CRUD İzinleri:** Yalnızca hedef kullanıcı (`userId == auth.uid`) okuyabilir, `isRead` alanını güncelleyebilir ve silebilir (global `admin` başka kullanıcıların bildirimlerini okuyamaz). Oluşturma (`householdId != null` şartıyla) kullanıcının kendi `userId`'si için (`owner`/`member`) veya onay/ret kararı sonrasında hane `owner` rolü tarafından ilgili hanenin aktif üyesi adına (`approval_update`, `approval_approved`, `approval_rejected`) yapılabilir (`viewer` bildirim oluşturamaz).
- **Bileşik İndeks:** `userId ASC, isRead ASC, createdAt DESC`.

---

### 1.15 `audit_logs`
Kritik finansal ve yönetimsel işlemlerin değiştirilemez denetim kayıtlarını tutar.

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `id` | `string` | Evet | Doküman ID |
| `householdId` | `string` | Evet | FK -> `households.id` |
| `actorId` | `string` | Evet | FK -> `users.uid` (İşlemi yapan) |
| `action` | `string` | Evet | `CREATE`, `UPDATE`, `DELETE`, `APPROVE`, `REJECT`, `ROLE_CHANGE` |
| `entityType` | `string` | Evet | İlgili koleksiyon adı (ör. `transactions`, `household_members`) |
| `entityId` | `string` | Evet | İlgili doküman ID'si |
| `summary` | `string` | Evet | İnsan tarafından okunabilir özet |
| `metadata` | `map?` | Hayır | Eski/yeni değer özeti (ör. tutar farkı) |
| `createdAt` | `timestamp` | Evet | Olay zamanı |

- **CRUD İzinleri:** Hane `owner` rolü kendi hanesinin tüm olaylarını, global `admin` ise yalnızca sistem/yönetişim olaylarını (`roles`, `users`, `households`, `household_members`) okuyabilir. Oluşturma yalnızca ekleme (`append-only`, `actorId == auth.uid`, `entityType` ve `action` beyaz listeli; Spark plan gereği istemci `runTransaction`/`WriteBatch` içinden yazılır); güncelleme ve silme kesinlikle yasaktır (`update: false, delete: false`). Arşivlenmiş hanelerde (`isArchived == true`) finansal koleksiyonlara ve üye eklemeye yazma kapalıdır.
- **Bileşik İndeks:** `entityType ASC, createdAt DESC`; `householdId ASC, createdAt DESC`; `householdId ASC, entityType ASC, createdAt DESC`.

---

### 1.16 `app_settings`
Kullanıcının uygulama tercihlerini tutar. Doküman ID = `userId`.

| Alan Adı | Veri Tipi | Zorunlu | Açıklama / İlişki |
| :--- | :--- | :--- | :--- |
| `userId` | `string` | Evet | FK -> `users.uid` |
| `themeMode` | `string` | Evet | `system`, `light`, `dark` |
| `language` | `string` | Evet | `tr`, `en` |
| `enableInAppAlerts` | `bool` | Evet | Bütçe/fatura uygulama içi uyarıları |
| `hideBalancesOnHome` | `bool` | Evet | Ana ekranda bakiyeleri gizleme (gizlilik) |
| `updatedAt` | `timestamp` | Evet | Son güncelleme zamanı |

- **CRUD İzinleri:** Yalnızca sahibi (`userId == auth.uid`) okuyabilir ve yazabilir.
- **Bileşik İndeks:** Gerekli değil.

---

## 2. Para Birimi ve Bakiye Tutarlılığı: `runTransaction` ve `WriteBatch` Kuralları

Cloud Firestore istemci SDK'sı üzerinden birden fazla dokümanın aynı anda tutarlı kalması gereken tüm finansal operasyonlarda **atomik işlemler** zorunludur:

### 2.1 `FirebaseFirestore.runTransaction` Kullanım Zorunluluğu
Mevcut bir değeri okuyup üzerine ekleme/çıkarma yapan tüm işlemlerde (Read-Modify-Write) `runTransaction` kullanılır:
1. **İşlem Ekleme / Düzenleme / Silme (`transactions` + `accounts` + `budgets`):**
   - İşlem türü `expense` ise: `account.balanceMinor -= amountMinor` ve ilgili dönem bütçesi varsa `budget.spentMinor += amountMinor`.
   - İşlem türü `income` ise: `account.balanceMinor += amountMinor`.
   - İşlem türü `transfer` ise: `fromAccount.balanceMinor -= amountMinor` ve `toAccount.balanceMinor += amountMinor`.
   - İşlem düzenlendiğinde veya silindiğinde önceki tutarın etkisi geri alınıp yeni etki aynı transaction içinde uygulanır.
2. **Onaylı Harcamalar (`expense_approvals`):**
   - Onay eşiği üzerindeki bir harcama `pending` olarak kaydedildiğinde hesap bakiyesi **henüz düşülmez**.
   - `owner` veya `admin` talebi onayladığında `runTransaction` içinde: `expense_approvals.status = 'approved'`, `transactions.approvalStatus = 'approved'`, `account.balanceMinor -= amountMinor` ve `budget.spentMinor += amountMinor` tek adımda gerçekleştirilir.
3. **Birikim Hedefine Katkı (`goal_contributions` + `savings_goals` + `accounts`):**
   - Katkı eklendiğinde kaynak hesabın bakiyesi azaltılır (`balanceMinor -= amountMinor`) ve hedefin `currentAmountMinor` değeri artırılır.
4. **Tekrarlayan Kural Çalıştırma (`recurring_rules` + `transactions`):**
   - Kural dokümanı transaction içinde okunur; `nextRunAt <= now` şartı doğrulanır, işlem oluşturulur ve `nextRunAt` bir sonraki döneme ilerletilir. Böylece iki cihaz uygulamayı aynı anda açsa bile çift kayıt oluşmaz.

### 2.2 `WriteBatch` Kullanım Alanları
Önceki sayısal değeri okumaya ihtiyaç duymayan, ancak birden fazla dokümanın "ya hep ya hiç" mantığıyla yazılması gereken durumlarda `WriteBatch` kullanılır:
1. **Yeni Çalışma Alanı Kurulumu:** `households` dokümanı + ilk `household_members` (`owner`) dokümanı + varsayılan `categories` dokümanları + ilk `audit_logs` kaydı tek `WriteBatch` ile yazılır.
2. **Toplu Bildirim Okundu İşaretleme:** Kullanıcının tüm okunmamış `notifications` kayıtlarının `isRead: true` yapılması.
3. **Fatura Ödeme Dışındaki Metadata Güncellemeleri:** Bir işlemin yanında `audit_logs` kaydının eşzamanlı eklenmesi.
