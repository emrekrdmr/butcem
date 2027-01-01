# Modules / Household — Yetkilendirme (`authz.md`)

## Modül Özeti
Bu dosya; tek kurucu `owner` sınırı, üye eklemede `member`/`viewer` kısıtı, `owner` üyelik silme kilidi ve arşivlenmiş alan yazma yasağının birebir ham promptlarını içerir.

- **İçerdiği Promptlar:** #22, #26, #29, #31

---

### Prompt #22 — Birebir Ham Metin

## yirmiiki:Mevcut Flutter + Firebase mimarisini, çalışan 16 koleksiyonu ve 20 ekranı bozmadan; proje gereksinimlerindeki çoklu rol, menü ayrımı, iş kuralları ve PDD senkronizasyonu için şu 5 güncellemeyi eksiksiz uygula:



1\. Rol Bazlı Dinamik Menü ve Ekran Erişim Ayrımı (`main\_shell\_screen.dart` ve ilgili ekranlar):

&#x20;  - Kullanıcının aktif rolüne (`admin`, `owner`, `member`, `viewer`) göre görünür menü öğelerini, alt/yan navigasyonu ve hızlı işlem butonlarını (`+`) gerçekten ayrıştır:

&#x20;    - `viewer` (İzleyici): Yalnızca Dashboard, İşlemler (salt okunur — `+ İşlem Ekle` ve düzenleme/silme aksiyonları gizli), Bütçeler \& Limitler (salt okunur), Tasarruf Hedefleri (salt okunur) ve Raporlar ekranlarını görsün. Harcama Onayları, Denetim Kayıtları ve Üye Yönetimi ekranları menüden tamamen gizlensin; doğrudan route ile açılmaya çalışılırsa yetki uyarısı gösterip Dashboard'a yönlendirsin.

&#x20;    - `member` (Katkıcı Üye): Dashboard, İşlemler (ekleme/kendi işlemini düzenleme), Bütçeler \& Limitler (salt okunur), Faturalar \& Tekrarlayan Kurallar (fatura ödeme aktif, yeni kural/fatura oluşturma gizli), Tasarruf Hedefleri (katkı ekleme aktif, hedef oluşturma/silme gizli), Raporlar ve Harcama Onayları (yalnızca \*\*kendi gönderdiği onay taleplerini\*\* durumlarıyla görüntüleme; onaylama/reddetme butonları gizli) ekranlarını görsün. Denetim Kayıtları menüsü gizli olsun.

&#x20;    - `owner` (Alan Sahibi): Çalışma alanındaki tüm modüllere, `+` oluşturma butonlarına, Harcama Onayları onay/ret aksiyonlarına, Bütçe Alanı \& Üyeler yönetimine ve Denetim Kayıtları (`admin\_audit\_screen.dart`) ekranına tam erişime sahip olsun.

&#x20;    - `admin` (Global Sistem Yöneticisi — `users.globalRole == 'admin'`): Üst/yan menüde ek olarak \*\*"Sistem \& Rol Yönetimi"\*\* sekmesine erişebilsin.



2\. `admin` Rolü ve `roles` Koleksiyonunun Aktif Kullanımı (`admin\_audit\_screen.dart` \& ilgili repository/service):

&#x20;  - `roles` koleksiyonunu uygulama açılışında veya `admin` ekranında yoksa varsayılan 4 rol tanımıyla (`admin`, `owner`, `member`, `viewer` — başlık, açıklama, yetki özeti) seed et ve ekranda listele.

&#x20;  - `globalRole == 'admin'` olan kullanıcı `Sistem \& Rol Yönetimi` sekmesinden:

&#x20;    a) `roles` koleksiyonundaki rol açıklamalarını/yetki özetlerini güncelleyebilsin (Firestore `roles` koleksiyonuna gerçek okuma/yazma),

&#x20;    b) Sistemdeki tüm çalışma alanlarının (`households`) özet listesini ve toplam üye/işlem sayılarını görüntüleyebilsin,

&#x20;    c) Tüm denetim kayıtlarını (`audit\_logs`) inceleyebilsin.

&#x20;  - `owner` rolü aynı ekrana girdiğinde yalnızca kendi çalışma alanının (`householdId`) denetim kayıtlarını görsün; `roles` düzenleme ve diğer çalışma alanları sekmeleri gizli olsun.



3\. Üye Ekleme Kısıtı ve Çoklu Hesap Alan Geçişi (`household\_management\_screen.dart` \& `firestore.rules`):

&#x20;  - `Üye Ekle` dialogunda yeni eklenen kullanıcıya yalnızca `Üye (member)` ve `İzleyici (viewer)` rolleri atanabilsin; `Alan Sahibi (owner)` seçeneği listeden kaldırılsın (bir çalışma alanının tek kurucu `owner`'ı olmalıdır).

&#x20;  - `firestore.rules` içinde `household\_members` create kuralında, yeni çalışma alanı kurucusu (`households.ownerId == request.auth.uid`) dışındaki üye eklemelerinde `request.resource.data.role in \['member', 'viewer']` şartını zorunlu kıl.

&#x20;  - Çalışma alanına e-posta ile üye eklendiğinde, eklenen kullanıcı kendi hesabıyla giriş yaptığında üst/yan alandaki \*\*Çalışma Alanı Seçici\*\* üzerinden davet edildiği ortak bütçe alanını anında görüp geçiş yapabilsin.

&#x20;  - `owner` için çalışma alanının \*\*Onay Eşiği (`approvalThresholdMinor`)\*\* tutarı `Bütçe Alanı \& Üyeler` ekranında açıkça görüntülensin ve kolayca düzenlenebilsin.



4\. Dinamik Bütçe Uyarı Metni ve Tekrarlayan Kural Çift Çalışma Koruması:

&#x20;  - `budgets\_screen.dart` içinde harcama oranına (`ratio = spentMinor / limitMinor`) göre uyarı metnini netleştir:

&#x20;    - `ratio >= 0.80 \&\& ratio < 1.0`: `"Bütçe limitinin %${(ratio \* 100).round()} seviyesine ulaşıldı."`

&#x20;    - `ratio == 1.0`: `"Bütçe limitine tam olarak ulaşıldı!"`

&#x20;    - `ratio > 1.0`: `"Bütçe limiti %${((ratio - 1.0) \* 100).round()} (${formattedOverAmount}) aşıldı!"`

&#x20;  - `recurring\_rules` otomatik tetikleme servisinde, aynı gün iki farklı kullanıcının uygulamayı açması durumunda mükerrer işlem oluşmaması için oluşturulacak işlem dokümanının ID'sini deterministik (`"${rule.id}\_${runDateKey}"`) olarak belirle ve mevcutsa tekrar yazma.



5\. PDD Dokümantasyonu Senkronizasyonu (`docs/`):

&#x20;  - PDD standardı gereği bu değişikliklerin tamamını `docs/prompts/11-role-architecture-and-final-polish.md` dosyası olarak kaydet.

&#x20;  - `docs/04-database-design.md`, `docs/05-ui-ux-guidelines.md`, `docs/06-authentication-authorization.md` ve `docs/modules/governance-and-reporting.md` dosyalarını bu güncel rol matrisi, `roles` koleksiyonu kullanımı, bütçe uyarı eşikleri ve Firestore güvenlik kurallarıyla birebir güncelle.

&#x20;  - Güncellenen `firestore.rules` dosyasını da proje kökünde hazır hale getir ki `firebase deploy --only firestore:rules` ile yayına alabilelim.

---

### Prompt #26 — Birebir Ham Metin

## **yirmialtı:Mevcut Bütçem projesinde (16 koleksiyon, 20 ekran, 4 rol: admin, owner, member, viewer) mimariyi bozmadan ve yeni harici bağımlılık/Emulator kurmadan, gerçek kod denetiminde doğrulanan şu kritik güvenlik ve tutarlılık düzeltmelerini uygula:**



**1. `firestore.rules` Temizliği ve Sıkılaştırması:**

&#x20;  **- `categories` ve `goal\_contributions` koleksiyonlarının `allow update` kurallarında yanlışlıkla yer alan `member` talep iptali (`resource.data.requestedBy == request.auth.uid ...`) bloğunu kaldır; yalnızca `isOwnerOrAdmin(resource.data.householdId) \&\& householdUnchanged()` bırak.**

&#x20;  **- `household\_members` `allow update` kuralında `owner` rolünün değiştirilemeyeceğini (`resource.data.role != 'owner'`) ve `userId` ile `householdId` alanlarının değişmez (`immutable`) olduğunu açıkça kilitle.**

&#x20;  **- `expense\_approvals` `allow read` kuralında `member` rolünün yalnızca kendi açtığı talepleri okuyabilmesini (`isGlobalAdmin() || isOwnerOrAdmin(resource.data.householdId) || resource.data.requestedBy == request.auth.uid`) zorunlu kıl (`watchApprovals` sorgusunu da `member` rolü için `.where('requestedBy', isEqualTo: uid)` ile uyumlu hale getir).**

&#x20;  **- `households` `allow update` kuralında `ownerId` alanının normal güncellemelerle değiştirilmesini engelle (`request.resource.data.ownerId == resource.data.ownerId`).**



**2. İşlem Detay ve Harcama Onayı Tutarlılığı (`transaction\_detail\_screen.dart` \& `TransactionRepository`):**

&#x20;  **- `TransactionDetailScreen` içindeki `canModify` kontrolüne `currentTx.approvalStatus == ApprovalStatus.approved` şartını ekle; `pending`, `rejected` veya `cancelled` durumundaki işlemler için `Düzenle` ve `Sil` butonlarını gizle (`pending` talepler yalnızca Harcama Onayları ekranından iptal/onay/ret ile yönetilsin).**

&#x20;  **- `TransactionRepository.updateTransaction` ve `deleteTransaction` metodlarına da `approvalStatus != ApprovalStatus.approved` ise işlemi reddeden koruma kontrolü ekle.**



**3. `member` Eşik Üstü Fatura Ödeme \& Tekrarlayan Kural Uyumu (`planning\_providers.dart` \& `bill\_repository.dart`):**

&#x20;  **- `PlanningSyncController.syncNow()` içinde `recurring\_rules` senkronizasyonunu yalnızca `owner` veya `admin` yetkisine sahip oturumlarda çalıştır (`member` veya `viewer` açılışında eşik üstü tekrarlayan kural `permission-denied` üretmesin).**

&#x20;  **- `BillRepository.markBillAsPaid` içinde işlem yapan kullanıcı `member` ise ve fatura tutarı çalışma alanının `approvalThresholdMinor` değerini aşıyorsa doğrudan `approved` işlem yazmaya çalışmak yerine `"Fatura tutarı çalışma alanı onay eşiğini aştığı için yalnızca Alan Sahibi (owner) tarafından ödenebilir."` hatası fırlat.**



**4. `DashboardSummary.recentTransactions` \& E-posta Normalizasyonu (`balance\_calculator.dart`, `auth\_repository.dart`, `household\_repository.dart`, `role\_admin\_repository.dart`, `firestore.indexes.json`):**

&#x20;  **- `DashboardSummary.compute` içinde `recentTransactions` listesini yalnızca `ApprovalStatus.approved` olan işlemler arasından `take(5)` ile oluştur.**

&#x20;  **- `register` sırasında e-postayı `email.trim().toLowerCase()` olarak kaydet; üye ekleme ve global admin atama sorgularını `trimmed.toLowerCase()` ile yap (eski kayıtlar için fallback kontrolü koru).**

&#x20;  **- `firestore.indexes.json` içine `expense\_approvals` `(householdId ASC, createdAt DESC)` ve `(householdId ASC, requestedBy ASC, createdAt DESC)` ile `bills` `(householdId ASC, dueDate ASC)` indekslerini ekle.**



**5. Doğrulama ve PDD Kaydı:**

&#x20;  **- Yukarıdaki düzeltmeler için ilgili unit/widget testlerini ekle (`TransactionDetailScreen` pending kilidi, `recentTransactions` approved filtresi, e-posta `.toLowerCase()` ve eşik üstü fatura kontrolü).**

&#x20;  **- `flutter analyze` ve `flutter test` çalıştırıp önceki 73 test dahil tüm testlerin geçtiğini doğrula.**

&#x20;  **- Değişiklikleri `docs/prompts/14-audit-hardening-and-consistency.md` dosyasına kaydet ve `docs/06-authentication-authorization.md` ile `docs/12-requirement-traceability.md` dosyalarını senkronize et.**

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

### Prompt #31 — Birebir Ham Metin

## **otuzbir:Mevcut Bütçem projesinde (16 koleksiyon, 20 ekran, 4 rol: admin, owner, member, viewer) mimariyi bozmadan, son denetim raporundaki kalan somut kod, kural ve dokümantasyon eksiklerini (R-08, R-09, R-12, R-13, R-14) kapat ve temiz teslim ZIP'ini üret:**



**1. Hane Arşivleme Yaşam Döngüsü (`R-12` — `HouseholdRepository`, `HouseholdManagementScreen`, `firestore.rules`):**

&#x20;  **- `HouseholdRepository` içine `archiveHousehold({required String householdId, required String actorId})` metodunu ekle: `households/{householdId}` dokümanında `isArchived: true` ve `updatedAt` güncellesin, aynı zamanda `audit\_logs` kaydı oluştursun.**

&#x20;  **- `HouseholdManagementScreen` içinde yalnızca `owner` rolü için \*\*"Çalışma Alanını Arşivle"\*\* butonu ve onay iletişim kutusu ekle; arşivlenen hanede yeni işlem/fatura/hedef oluşturma butonlarını devre dışı bırak ve bilgi uyarısı göster.**

&#x20;  **- `firestore.rules` içinde arşivlenmiş haneler (`get(/databases/$(database)/documents/households/$(householdId)).data.isArchived != true`) için finansal koleksiyonlarda (`transactions`, `accounts`, `budgets`, `bills`, `recurring\_rules`, `savings\_goals`, `goal\_contributions`, `expense\_approvals`) ve `household\_members` eklemesinde yazmayı engelle (`households` update kuralında `affectedKeys().hasOnly(\['name', 'currency', 'approvalThresholdMinor', 'isArchived', 'updatedAt'])` beyaz listesini uygula).**



**2. Çoklu Hane Ayrılma Düzeltmesi (`R-13` — `HouseholdRepository`):**

&#x20;  **- `HouseholdRepository.leaveHousehold` içinde kullanıcının `users/{userId}` profilini oku; yalnızca `currentActiveHouseholdId == householdId` ise `activeHouseholdId` alanını temizle (veya varsa başka bir aktif üyeliğinin `householdId` değerine geçir), kullanıcı başka bir aktif hanede çalışıyorsa mevcut `activeHouseholdId` tercihine dokunma.**



**3. `firestore.rules` İlişki Eşleştirme Güçlendirmesi (`R-08`, `R-09`, `R-03`):**

&#x20;  **- `bills` `allow update` kuralında `member` ödeme geçişinde (`status == 'paid'`) `resource.data.status in \['unpaid', 'overdue']` yanında `getAfter(/databases/$(database)/documents/transactions/$(request.resource.data.linkedTransactionId)).data` üzerinden `householdId == resource.data.householdId`, `type == 'expense'` ve `amountMinor == resource.data.amountMinor` eşleşmesini doğrula (`status != 'paid'` geçişinde ise yalnızca `status == 'overdue'` izni ver).**

&#x20;  **- `expense\_approvals` `allow create` kuralında `getAfter(/databases/$(database)/documents/transactions/$(request.resource.data.transactionId)).data` üzerinden `householdId == request.resource.data.householdId`, `createdBy == request.auth.uid`, `type == 'expense'` ve `amountMinor == request.resource.data.amountMinor` eşleşmesini zorunlu kıl.**

&#x20;  **- `finance\_providers.dart` içindeki `hasPermissionProvider` ve `role\_admin\_repository.dart` yorumlarını güncelleyerek `roles.permissions` alanının yalnızca UI/arayüz politikası olduğunu, backend yetkisinin sabit `firestore.rules` politikasıyla zorlandığını netleştir.**



**4. PDD \& Doküman Senkronizasyonu (`R-14`):**

&#x20;  **- `README.md` ve `docs/06-authentication-authorization.md` rol tablolarındaki "tüm audit\_logs" ifadelerini \*\*"yalnızca sistem/yönetişim audit kayıtları (roles, users, households, household\_members)"\*\* olarak düzelt (belge içi çelişkiyi tamamen gider).**

&#x20;  **- `docs/04-database-design.md` ve `docs/06-authentication-authorization.md` içinde Firebase Spark planı kısıtı nedeniyle kalan teorik sınırları (`R-04` bakiye matematik doğrulaması, `R-05` audit event kaynağı, `R-06` tekil kullanıcı araması) açık mimari kararlar olarak belgele.**

&#x20;  **- Bu adımı `docs/prompts/19-archiving-and-relation-hardening.md` dosyasına tam prompt ve test çıktılarıyla kaydet.**



**5. Doğrulama ve Temiz Teslim ZIP Oluşturma:**

&#x20;  **- Hane arşivleme (`archiveHousehold`) ve çoklu hane `leaveHousehold` davranışları için birim testlerini ekleyip `flutter analyze` ve `flutter test` çalıştır.**

&#x20;  **- Ardından terminalde `.dart\_tool`, `build`, `.git` ve `android/app/.cxx` klasörlerini dışarıda bırakarak proje üst dizininde temiz `..\\butcem\_teslim.zip` dosyasını bizzat oluştur ve ZIP dosya boyutunu (MB) raporla.**

---
