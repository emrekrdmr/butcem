# Modules / Admin — Yetkilendirme (`authz.md`)

## Modül Özeti
Bu dosya; global `admin` rolünün özel finansal verilerden izolasyonu, `audit_logs` sistem olayları filtresi ve `owner` vs `admin` erişim sınırlarının birebir ham promptlarını içerir.

- **İçerdiği Promptlar:** #27, #28, #29, #30

---

### Prompt #27 — Birebir Ham Metin

## **yirmiyedi:Mevcut Bütçem projesinde (16 koleksiyon, 20 ekran, 4 rol: admin, owner, member, viewer) mimariyi bozmadan ve yeni harici bağımlılık/Emulator kurmadan, rol tutarlılığı ve güvenlik sınırlarını netleştiren şu 3 adımı sırayla uygula:**



**1. `member` Düzenlemede Onay Eşiği Koruması (`TransactionRepository`, `TransactionFormScreen`, `firestore.rules`):**

&#x20;  **- `TransactionRepository.updateTransaction` içinde güncelleme yapan kullanıcı `member` ise ve güncellenen işlem bir gider (`TransactionType.expense`) olup yeni tutarı çalışma alanının `approvalThresholdMinor` değerini aşıyorsa `ValidationException` fırlat: `"Güncellenen tutar çalışma alanı onay eşiğini aştığı için işlem düzenlenemez. Mevcut işlemi silip yeni onay talebi oluşturabilirsiniz."`**

&#x20;  **- `TransactionFormScreen` içinde de kullanıcıya aynı kuralı açıkça göster ve eşik üstü düzenleme kaydını engelle.**

&#x20;  **- `firestore.rules` içinde `transactions` `allow update` kuralında `member` rolü için gider tutarının çalışma alanı onay eşiğini aşmamasını (`request.resource.data.type != 'expense' || !exceedsApprovalThreshold(resource.data.householdId, request.resource.data.amountMinor)`) güvence altına al.**



**2. Tekrarlayan Kuralların (`recurring\_rules`) Sadece `owner` Yetkisine Alınması (`RecurringBillsScreen`, `firestore.rules`):**

&#x20;  **- `RecurringBillsScreen` içinde tekrarlayan işlem kuralı (`recurring\_rules`) oluşturma, düzenleme, aktif/pasif yapma ve silme kontrollerini yalnızca `owner` rolüne açık bırak (`member` ve `viewer` yalnızca mevcut kuralları salt okunur görüntülesin; fatura ödemesi mevcut eşik kuralıyla çalışmaya devam etsin).**

&#x20;  **- `firestore.rules` içinde `recurring\_rules` `allow create, update, delete` kurallarını `isOwnerOrAdmin(householdId)` ile sınırla (`member` yazma yetkisini kaldır).**



**3. `roles` Koleksiyonu \& `admin` / `viewer` Sınırlarının Netleştirilmesi (`AdminAuditScreen`, `firestore.rules`, `docs/`):**

&#x20;  **- `AdminAuditScreen` içindeki `Rol Tanımları` sekmesinin başlık ve açıklama metnini \*\*"Rol Tanımları \& Metadata Kataloğu"\*\* olarak güncelle; uygulamada sabit 4 rol (`admin`, `owner`, `member`, `viewer`) bulunduğunu ve bu ekranın rol açıklamaları ile öncelik metadata yönetimini sağladığını açıkça belirt.**

&#x20;  **- `firestore.rules` içinde `isGlobalAdmin()` yetkisini kullanıcıların özel finansal kayıtlarından (`accounts`, `transactions`, `budgets`, `budget\_items`, `categories`, `bills`, `recurring\_rules`, `savings\_goals`, `goal\_contributions`, `expense\_approvals`) çıkar; `isGlobalAdmin()` yalnızca sistem yönetimi ve denetim koleksiyonlarında (`users`, `roles`, `households`, `household\_members`, `audit\_logs`, `notifications`) yetkili kalsın.**

&#x20;  **- `AndroidManifest.xml` içinde uygulama etiketinin (`android:label`) `"Bütçem"` olduğundan emin ol.**



**4. Testler, Analiz ve PDD Kaydı:**

&#x20;  **- `member` rolünün onaylı bir gideri düzenlerken tutarı eşik üstüne çıkarmasının engellendiğini ve `recurring\_rules` yazma kontrollerinin `member` için gizlendiğini doğrulayan unit/widget testlerini (`role\_rbac\_e2e\_test.dart`) ekle.**

&#x20;  **- Bu adımı `docs/prompts/15-role-consistency-and-admin-boundaries.md` dosyasına kaydet; `docs/06-authentication-authorization.md` (özellikle `admin` özel veri izolasyonu ve `viewer` bildirim üretimi notu), `docs/12-requirement-traceability.md` ve `README.md` (ekran sayımı: 19 içerik ekranı + 1 ana navigasyon kabuğu = 20 ekran ve paket sürümleri) dosyalarını senkronize et.**

&#x20;  **- Son olarak `flutter analyze` ve `flutter test` çalıştırıp önceki 76 test dahil tüm testlerin geçtiğini raporla.**

---

### Prompt #28 — Birebir Ham Metin

## **yirmisekiz:Mevcut Bütçem projesinde (16 koleksiyon, 20 ekran, 4 rol: admin, owner, member, viewer) mimariyi bozmadan ve yeni harici bağımlılık kurmadan, kod incelemesinde tespit edilen şu gerçek rol, güvenlik ve tutarlılık açıklarını kapat:**



**1. Global `admin` ve Hane Rolü Ayrımının Eşitlenmesi (R-02, R-05, R-12):**

&#x20;  **- `finance\_providers.dart` içindeki `canWriteTransactionsProvider` ve yazma yetkisi provider'larında global `admin` için `false` döndür (global admin yalnızca sistem/yönetişim yöneticisidir).**

&#x20;  **- `role\_admin\_repository.dart` içindeki `fetchAllHouseholdsSummary()` metodundan `transactions` koleksiyonunu sayan sorguyu kaldır (global admin'in `transactions` okuma izni olmadığı için canlıda `permission-denied` hatasını önle; yalnızca `households` ve `household\_members` üzerinden üye sayısını ve sistem metadatasını göster).**

&#x20;  **- `firestore.rules` içinde `isOwnerOrAdmin` ve `hasHouseholdRole` yardımcılarından kullanılmayan hane içi `'admin'` rol kontrolünü temizle (`household\_members.role` yalnızca `owner`, `member`, `viewer` değerlerini taşısın).**



**2. Merkezi İzin Kontrolü (`roles` Koleksiyonu Bağlantısı — R-01):**

&#x20;  **- `roles` koleksiyonundaki `permissions` listesini (`transactions.create`, `bills.pay`, `goals.contribute`, `structure.manage` vb.) değerlendiren merkezi bir yetki provider'ı (`hasPermissionProvider(String permission)`) oluştur ve `finance\_providers.dart` / `governance\_providers.dart` içindeki yetki kontrollerini hem sabit rol sınırlarına hem de `roles` koleksiyonundaki aktif izin tanımına bağla.**



**3. `firestore.rules` İşlem, Fatura ve Bildirim Sıkılaştırması (R-03, R-04, R-09):**

&#x20;  **- `transactions` `allow update` kuralında `member` rolü için `resource.data.approvalStatus == 'approved'` şartını ve `request.resource.data.diff(resource.data).affectedKeys().hasOnly(\['title', 'amountMinor', 'accountId', 'toAccountId', 'categoryId', 'date', 'note', 'updatedAt'])` alan kilidini ekle. `transactions` `allow delete` kuralında da `member` için `resource.data.approvalStatus == 'approved'` şartını zorunlu kıl.**

&#x20;  **- `bills` `allow update` kuralında `member` ödeme geçişinde (`request.resource.data.status == 'paid'`) `request.resource.data.linkedTransactionId != null` ve `request.resource.data.paidAt != null` koşulunu zorunlu kıl.**

&#x20;  **- `notifications` `allow create` kuralında `request.resource.data.userId == request.auth.uid` şartını ekle (kullanıcı başka bir kullanıcıya bildirim enjekte edemesin).**



**4. PDD Dokümanları ve Test Senkronizasyonu:**

&#x20;  **- `README.md`, `docs/01-project-overview.md`, `docs/06-authentication-authorization.md` ve `docs/12-requirement-traceability.md` dosyalarındaki tüm çelişkileri (global admin'in finansal kayıtlara erişemediği, recurring\_rules senkronizasyonunun owner/admin yetkisinde olduğu ve güncel test sayısı) kodla birebir eşitle.**

&#x20;  **- Bu adımı `docs/prompts/16-final-consistency-and-permission-sync.md` olarak kaydet (içine verilen promptu, değiştirilen dosyaları ve test sonuçlarını ekle).**

&#x20;  **- `canWriteTransactionsProvider` global admin dönüşü, `hasPermissionProvider` ve `fetchAllHouseholdsSummary` için testleri ekleyip `flutter analyze` ve `flutter test` sonuçlarını raporla.**

---

### Prompt #29 — Birebir Ham Metin

## **yirmidokuz:Mevcut Bütçem projesinde (16 koleksiyon, 20 ekran, 4 rol: admin, owner, member, viewer) mimariyi bozmadan ve harici bağımlılık eklemeden, son teknik denetim raporundaki gerçek güvenlik, iş akışı ve doküman tutarsızlıklarını (R-01, R-02, R-03, R-07, R-10, R-11, R-13, R-14, R-15) tek seferde kapat:**



**1. `firestore.rules` Güvenlik Sıkılaştırması:**

&#x20;  **- \*\*Global Admin Finansal İzolasyonu (R-01):\*\* Finansal erişim kontrollerinde (`isHouseholdMember` veya finansal koleksiyonların `read`/`write` kurallarında) `!isGlobalAdmin()` şartını zorunlu kıl. `household\_members` `allow create` kuralında global admin'in kendi UID'sini (`request.resource.data.userId == request.auth.uid`) herhangi bir haneye üye olarak eklemesini engelle.**

&#x20;  **- \*\*Owner Üyelik Silme Kilidi (R-02):\*\* `household\_members` `allow delete` kuralına `resource.data.role != 'owner'` şartını ekle (hiçbir kullanıcı kendi veya başkasının `owner` üyelik kaydını doğrudan silemesin).**

&#x20;  **- \*\*Onay Bildirimi İzni (R-07):\*\* `notifications` `allow create` kuralında kullanıcının kendi bildirimine ek olarak, çalışma alanı `owner` rolünün ilgili çalışma alanındaki bir üye adına onay/ret kararı bildirimi (`request.resource.data.type in \['approval\_approved', 'approval\_rejected']` ve hedef kullanıcının o hanenin aktif üyesi olması şartıyla) oluşturabilmesine izin ver.**

&#x20;  **- \*\*Users Alan \& Aktif Hane Kilidi (R-13):\*\* `users` `allow update` kuralında `uid`, `email`, `globalRole`, `createdAt` alanlarının değiştirilmesini engelle; `activeHouseholdId` alanı değişiyor ve `null` değilse `exists(/databases/$(database)/documents/household\_members/$(request.resource.data.activeHouseholdId + '\_' + userId))` ile aktif üyeliği doğrula.**



**2. Uygulama Mantığı \& Rol Sınırları Düzeltmesi:**

&#x20;  **- \*\*Harcama Onay Bildirimi (R-07):\*\* `expense\_approval\_repository.dart` içindeki `decideApproval()` metodunda ters yazılmış olan `latestApproval.requestedBy == reviewerId` koşulunu düzelt; karar verildiğinde talep sahibi `member` kullanıcısına (`latestApproval.requestedBy`) onay/ret bildirimi oluşturulmasını sağla.**

&#x20;  **- \*\*Global Admin Shell \& Sync İzolasyonu (R-10, R-11):\*\* `main\_shell\_screen.dart` ve `app\_router.dart` içinde `isGlobalAdmin` oturumunda finans sekmelerini/rotalarını gizle (global admin yalnızca Sistem/Denetim yönetim ekranına erişsin). `planning\_providers.dart` içindeki `PlanningSyncController.syncNow()` metodundan global admin'i çıkar; senkronizasyon yalnızca aktif hanenin `owner` rolü tarafından çalıştırılsın.**

&#x20;  **- \*\*İzin Kataloğu Eşitlemesi (R-03):\*\* `role\_admin\_repository.dart` (`seedDefaultRoles`) içindeki `member` izin listesine `'finance.read'` ekle ve `finance\_providers.dart` içindeki `\_defaultRolePermissions` ile birebir eşitle; `hasPermissionProvider` içinde boş izin listesi (`\[]`) ile doküman yüklenmemiş durumunu birbirinden ayır. `AdminAuditScreen` içindeki rol izinleri görünümünün uygulama içi arayüz politikasını yönettiğini, backend sınırlarının ise `firestore.rules` tarafından korunduğunu açıkça belirt.**



**3. PDD \& Doküman Eşitlemesi (R-14, R-15, R-16):**

&#x20;  **- `docs/04-database-design.md` dosyasını gerçek modeller ve `firestore.rules` ile birebir eşitle (`transactions.approvalStatus` ve `expense\_approvals.status` içine `cancelled` ekle; `expense\_approvals` okuma kuralını owner + talep sahibi member olarak düzelt; finansal koleksiyonların CRUD yetkilerini hane `owner` ve `member` olarak güncelle; `notifications.householdId` ve `create` koşulunu düzelt).**

&#x20;  **- `docs/modules/authentication.md` dosyasındaki eski `HomeShellPlaceholderScreen` ifadesini `MainShellScreen` olarak güncelle ve diğer modül dokümanlarında eski sınıf adı kalmadığını kontrol et.**

&#x20;  **- `docs/06-authentication-authorization.md` ve `README.md` içinde Firebase Spark planı (Cloud Functions bulunmaması) kapsamındaki güvenlik sınırlarını netleştir.**

&#x20;  **- Bu adımı `docs/prompts/17-final-security-and-doc-alignment.md` dosyasına standart PDD formatında (verilen tam prompt, değiştirilen dosyalar, test senaryoları ve gerçek test çıktılarıyla) kaydet.**



**4. Testler ve Doğrulama:**

&#x20;  **- `expense\_approval\_repository.dart` onay/ret sonrası talep sahibine bildirim üretimi, `hasPermissionProvider` boş liste davranışı ve global admin shell/sync izolasyonu için birim/widget testlerini ekle.**

&#x20;  **- `flutter analyze` ve `flutter test` çalıştırıp tüm testlerin geçtiğini raporla.**

---

### Prompt #30 — Birebir Ham Metin

## **otuz:Mevcut Bütçem projesinde (16 koleksiyon, 20 ekran, 4 rol: admin, owner, member, viewer) mimariyi bozmadan ve yeni harici bağımlılık/Emulator kurmadan, son denetim raporundaki kalan tüm açıkları (N-01, N-02, R-03, R-05, R-08, R-09, R-12, R-13, R-14) tek seferde kapat:**



**1. `firestore.rules` Güvenlik ve İlişki Sıkılaştırması:**

&#x20;  **- \*\*Global Admin Dolaylı Veri İzolasyonu (`N-01`, `N-02`):\*\***

&#x20;    **- `notifications` okuma/yazma kurallarından `isGlobalAdmin()` yetkisini tamamen kaldır; global admin başka kullanıcıların bildirimlerini okuyamasın.**

&#x20;    **- `audit\_logs` okuma kuralında global admin yalnızca sistem/yönetişim olaylarını (`resource.data.entityType in \['role', 'user', 'household', 'member']`) okuyabilsin; finansal işlem/bütçe/hesap audit kayıtlarını yalnızca o hanenin `owner` rolü okuyabilsin.**

&#x20;    **- `households` `allow delete` ve `household\_members` yazma kurallarından `isGlobalAdmin()` yetkisini çıkar (`global admin` yalnızca `households` list/get özetini okur; hane silemez ve hane üyesi ekleyemez).**

&#x20;  **- \*\*Hane Silme Yerine Arşivleme / Güvenli Yaşam Döngüsü (`R-12`):\*\***

&#x20;    **- `households` `allow delete` kuralını `false` yap (sahipsiz alt koleksiyon oluşmasını engelle). Bunun yerine `owner` haneyi pasif/arşivlenmiş (`isArchived == true`) olarak güncelleyebilsin veya dokümantasyonda "sahiplik devri ve fiziksel silme veri bütünlüğü nedeniyle kapalıdır" olarak netleştir.**

&#x20;  **- \*\*Fatura, Hedef Katkısı, Onay ve Audit İlişki Doğrulaması (`R-05`, `R-08`, `R-09`):\*\***

&#x20;    **- `bills` `allow update` kuralında `member` için `status == 'paid'` geçişinde `resource.data.status in \['unpaid', 'overdue']` şartını ve `existsAfter(/databases/$(database)/documents/transactions/$(request.resource.data.linkedTransactionId))` ile bağlı işlemin varlığını doğrula.**

&#x20;    **- `goal\_contributions` `allow create` kuralında `exists(/databases/$(database)/documents/savings\_goals/$(request.resource.data.goalId))` ve `exists(/databases/$(database)/documents/accounts/$(request.resource.data.accountId))` ile hedef ve hesabın aynı `householdId`'ye ait olduğunu doğrula.**

&#x20;    **- `expense\_approvals` `allow create` kuralında yalnızca `member` rolünün (`!isOwnerOrAdmin(request.resource.data.householdId)`) kendi gider işlemi (`existsAfter(/databases/$(database)/documents/transactions/$(request.resource.data.transactionId))`) için talep açabilmesini zorunlu kıl.**

&#x20;    **- `audit\_logs` `allow create` kuralında `request.resource.data.entityType in \['transaction', 'account', 'category', 'budget', 'bill', 'recurring\_rule', 'savings\_goal', 'goal\_contribution', 'expense\_approval', 'household', 'member', 'role', 'user']` ve `request.resource.data.action in \['create', 'update', 'delete', 'approve', 'reject', 'cancel', 'pay', 'contribute', 'role\_change']` beyaz listelerini zorunlu kıl.**



**2. İstemci Sağlayıcı \& Rol Kataloğu Düzeltmesi (`R-03`, `R-13`):**

&#x20;  **- `auth\_providers.dart` içindeki `activeHouseholdIdProvider` içinde üyelik listesi boşsa `profile.activeHouseholdId` fallback dönüşünü kaldır; aktif üyelik bulunamazsa `null` döndür (yetkisiz veya silinmiş hane ID'si taşınmasın). Üyelikten çıkarılma/ayrılma işlemlerinde `activeHouseholdId` temizlensin.**

&#x20;  **- `AdminAuditScreen` içindeki rol izinleri düzenleme bölümünü salt okunur \*\*Rol Politika Özeti\*\* + \*\*Açıklama/Öncelik Düzenleme\*\* olarak netleştir (kullanıcı panelde izin kutusu işaretleyip backend'in farklı davranması çelişkisini tamamen ortadan kaldır).**



**3. PDD \& Doküman Senkronizasyonu (`R-14`, `N-03`):**

&#x20;  **- `docs/04-database-design.md` içindeki tüm koleksiyonların CRUD satırlarını güncel `firestore.rules` ile birebir eşitle (global admin'in yalnızca `users`, `roles`, `households` (read), `audit\_logs` (sistem olayları) erişimi olduğunu ve finansal koleksiyonlarda yalnızca hane `owner` / `member` yetkisi bulunduğunu net yaz).**

&#x20;  **- `docs/06-authentication-authorization.md` içindeki numaralandırma hatasını (`1, 2, 2` -> `1, 2, 3`) düzelt, `users.globalRole` istisnasını açıkla ve Spark plan sınırlarını netleştir.**

&#x20;  **- `docs/12-requirement-traceability.md` içinde testlerin birim, widget ve rol senaryo testleri olduğunu açıkça belirt; bu adımı `docs/prompts/18-final-audit-closure.md` dosyasına tam prompt ve test çıktılarıyla kaydet.**



**4. Doğrulama ve Temiz ZIP Hazırlığı:**

&#x20;  **- `activeHouseholdIdProvider` boş üyelik dönüşü ve `audit\_logs` / rol politika testlerini ekleyip `flutter analyze` ve `flutter test` çalıştır.**

&#x20;  **- İşlem bitince teslim için `.dart\_tool`, `build`, `.git` ve `android/app/.cxx` klasörlerini dışarıda bırakarak temiz bir `butcem\_teslim.zip` oluşturma komutunu paylaş.**

---
