# Modules / Transactions — Yetkilendirme ve Harcama Onayı (`authz.md`)

## Modül Özeti
Bu dosya; `approvalThresholdMinor` onay eşiği, `member` düzenleme/silme kilidi, `expense_approvals` onay/ret/iptal (`cancelled`) akışı ve onay kartı kullanıcı çözümlemesinin birebir ham promptlarını içerir.

- **İçerdiği Promptlar:** #11, #20, #23, #26, #27, #28, #35

---

### Prompt #11 — Birebir Ham Metin

## onbir:Az önceki dürüst denetim (audit) raporunda yakaladığın gerçek pürüzleri tek ve temiz bir adımda kapatacağız. Gereksiz yeniden yazma yapma, yalnızca aşağıdaki somut eksikleri düzelt:



1\. Ölü Dosya \& Rota Temizliği:

\- Kullanılmayan `lib/screens/home\_shell\_placeholder\_screen.dart` dosyasını sil (referansı kalmadığını doğrula).

\- `lib/core/routing/app\_router.dart` içinde kullanılmayan `AppRoutes.transactions` sabiti varsa temizle veya gerekli rotaya bağla.



2\. Gerçek İşlevsel Kopuklukların Kapatılması:

\- \*\*`app\_settings.hideBalancesOnHome` bağlantısı:\*\* `DashboardScreen` ve `hideBalancesProvider`, başlangıç değerini `appSettingsProvider` üzerinden gerçek `app\_settings.hideBalancesOnHome` değerinden okusun (kullanıcı Ayarlar'da değiştirip yeniden açtığında korunsun!).

\- \*\*Ortak Çalışma Alanından Ayrılma (`Ayrıl`):\*\* `HouseholdManagementScreen` içinde `member` ve `viewer` rollerine kendi üyeliğinden ayrılma aksiyonu (onay dialog'lu + `audit\_logs`) ekle.

\- \*\*Tekrarlayan Kural Tarih Seçicisi:\*\* `RecurringBillsScreen` içindeki kural ekleme/düzenleme dialog'una `nextRunAt` tarih seçicisi (`showDatePicker`) ekle (varsayılan bugün olabilir ama kullanıcı seçebilsin).

\- \*\*Harcama Onay Eşiği (`approvalThresholdMinor`):\*\*

&#x20; - `HouseholdManagementScreen` içinde `owner`/`admin` için `approvalThresholdMinor` değerini görüntüleme ve düzenleme imkânı ekle.

&#x20; - `TransactionFormScreen` içinde `member` rolü bir \*\*gider\*\* girerken tutar `approvalThresholdMinor` üzerindeyse (`> 0`), doğrudan işlem yazmak yerine kullanıcıya açık Türkçe bilgi verip \*\*Harcama Onay Talebi (`expense\_approvals`)\*\* olarak göndermesini sağla (`firestore.rules` uyumlu şekilde!).



3\. `firestore.rules` Güvenlik Sıkılaştırması:

\- `notifications` `allow create` kuralında `viewer` rolünün sahte bildirim oluşturmasını engelle (yalnızca `owner`/`admin`/`member` veya sistem içi onay/bütçe akışıyla sınırlı).

\- `transactions` `allow create` kuralında `member` rolünün `approvalStatus: 'approved'` yazarak onay eşiği baypasını engelle (örn. `member` doğrudan sadece `not\_required` veya `pending` yazabilir — ya da Spark plan sınırı dahil `docs/06` içinde dürüstçe açıkla!).

\- Yaptığın `firestore.rules` değişikliğini raporda açıkça listele.



4\. PDD Doküman ↔ Kod Eşitleme (Sıfır Drift):

\- `docs/02-functional-requirements.md`: `/savings-goals` → `/goals` rota adını düzelt ve 19 ekranın gerçek dosya adlarıyla uyumlu olduğundan emin ol.

\- `docs/01-project-overview.md` ve `docs/03-technical-architecture.md`:

&#x20; - Gerçek sürüm numaralarını yaz (`firebase\_core: ^3.12.1`, `firebase\_auth: ^5.5.1`, `cloud\_firestore: ^5.6.5`, Kotlin `2.1.0`, AGP `8.7.0`, Gradle `8.10.2`, Flutter `3.29.1`).

&#x20; - Sayfalama konusunda abartılı iddia bırakma; `transactions` sorgusunda şu an `limit(200)` kullanıldığını dürüstçe belirt.

\- `docs/06-authentication-authorization.md`: Spark plan güvenlik sınırlarını (`balanceMinor` istemci transaction doğrulaması, `users` `limit <= 1` e-posta araması riski) "Bilinen Spark Plan Sınırları" başlığı altında dürüstçe belgele.

\- `docs/prompts/07-audit-fixes-and-polish.md`: Denetim bulgularını ve uygulanan düzeltmeleri kaydet.



5\. Ek Testler \& Doğrulama:

\- Yapılan düzeltmeler için ilgili birim/widget testlerini ekle (`hideBalancesOnHome`, `approvalThresholdMinor` yönlendirme mantığı).

\- Terminalde çalıştır: `flutter analyze`, `flutter test`, `git status`.



6\. DÜRÜST ÇIKTI RAPORU:

1\. Kapatılan tüm denetim maddeleri (dosya dosya)

2\. `firestore.rules` içinde değişen satırlar (Firebase Console'da tekrar Publish edilmesi gerekir mi?)

3\. `flutter analyze` ve `flutter test` sonuçları (toplam geçen/kalan test sayısı)

4\. Kalan tek manuel adımlar (Firebase Rules Publish + canlı test)

---

### Prompt #20 — Birebir Ham Metin

## yirmi:Bu görevde yalnızca read-only QA denetiminde tespit edilen aşağıdaki 6 gerçek bulguyu düzelt. Mevcut çalışan mimariye, UI/UX cilasına, `resource == null` düzeltmelerine (`allow get` / `allow list` ayrımı) ve `isOwnerOrAdmin()` kısa devre (call-limit) optimizasyonuna DOKUNMA.



Yapılacak düzeltmeler:



1\. \[YÜKSEK] Onay eşiği (approvalThresholdMinor) update baypasını kapat

\- `firestore.rules` içinde `transactions` `allow update` kuralında: yalnızca `member` rolü `type == 'expense'` olan bir işlemi güncellerken `withinMemberApprovalThreshold(...)` kontrolünü ekle. `isOwnerOrAdmin()` kısa devresi en başta kalsın ki Firestore 10/20 `get()/exists()` limiti aşılmasın.

\- `lib/screens/transaction\_form\_screen.dart` içinde: `member` düzenleme modunda gider tutarını `approvalThresholdMinor` üzerine çıkarırsa `updateTransaction` çağırma; kullanıcıya net bir Türkçe uyarı göster (veya onay talebi oluşturma seçeneği sun).



2\. \[YÜKSEK] Dialog butonlarına double-tap koruması ekle

\- `accounts\_screen.dart`, `budgets\_screen.dart`, `recurring\_bills\_screen.dart`, `savings\_goals\_screen.dart`, `expense\_approvals\_screen.dart` ve `household\_management\_screen.dart` içindeki `showDialog` formlarının `FilledButton` aksiyonlarına `StatefulBuilder` + `isSaving` kilidi (`onPressed: isSaving ? null : ...`) ekle.



3\. \[ORTA] Kritik silme aksiyonlarına onay dialog'u ekle

\- `lib/widgets/` altında (veya mevcut UI yardımcılarında) ortak `showDeleteConfirmDialog(BuildContext context, {required String title, required String message})` yardımcısı oluştur.

\- `household\_management\_screen.dart` (`removeMember`), `budgets\_screen.dart`, `recurring\_bills\_screen.dart`, `accounts\_screen.dart`, `categories\_screen.dart` ve `savings\_goals\_screen.dart` içindeki tüm silme aksiyonlarını bu onay dialog'u arkasından çalıştır.



4\. \[ORTA] Kategori ve hedef silmede yetim kayıt bırakma

\- `category\_repository.dart` (`deleteCategory`): silmeden önce bağlı `transactions` veya `budgets` kaydı var mı kontrol et; varsa açıklayıcı `AppException` fırlatıp kullanıcıya arşivleme öner (AccountRepository mantığıyla tutarlı olsun).

\- `savings\_goal\_repository.dart` (`deleteGoal`): hedefi silerken bağlı `goal\_contributions` dokümanlarını da temizle (aynı `WriteBatch` içinde).



5\. \[ORTA] Oturum değişiminde bakiye gizleme tercihini sıfırla

\- `finance\_providers.dart` içinde `HideBalancesOverrideNotifier.build()` metoduna `ref.watch(authStateProvider); return null;` ekle.



6\. \[DÜŞÜK] Profil adı güncellemesini FirebaseAuth ile senkronla

\- `settings\_profile\_repository.dart` (`updateDisplayName`): Firestore güncellemesine ek olarak `FirebaseAuth.instance.currentUser?.updateDisplayName(...)` çağır.



DOKÜMANTASYON VE TEST:

\- Bu promptu `docs/prompts/10-audit-qa-fixes.md` olarak kaydet.

\- Eklenen düzeltmeler için en az 2 anlamlı test ekle (örn. `member` edit modunda onay eşiği engeli ve `showDeleteConfirmDialog` / `HideBalancesOverrideNotifier` sıfırlama).

\- İş bitince `git diff --stat`, `flutter analyze` ve `flutter test` çalıştırıp ham sonuçlarını + kısa özetini raporla.

\- `firestore.rules` değiştiği için bana Firebase Console'da yeniden Publish etmem gerektiğini açıkça hatırlat.

---

### Prompt #23 — Birebir Ham Metin

## yirmiüç:Mevcut 16 koleksiyonu, 20 ekranı ve Faz 1'de kurulan 4 rollü (admin, owner, member, viewer) mimariyi bozmadan; Faz 2 kapsamında sistemdeki son operasyonel/UX eksiklerini ve uçtan uca rol doğrulama testlerini şu 5 maddede tamamla:



1\. Kayıtlı Olmayan E-posta ile Üye Ekleme Koruması (`household\_management\_screen.dart` \& ilgili repository):

&#x20;  - `owner` çalışma alanına e-posta ile yeni üye eklerken `users` koleksiyonunda ilgili e-posta bulunamazsa genel hata vermek yerine net bir Türkçe uyarı göster: `"Bu e-posta adresiyle kayıtlı bir kullanıcı bulunamadı. Kullanıcının önce uygulamaya kayıt olması gerekir."`

&#x20;  - Aynı çalışma alanında zaten üye olan bir e-posta tekrar eklenmek istenirse `"Bu kullanıcı zaten bu çalışma alanının üyesi."` uyarısı ver ve mükerrer kayıt oluşturma.



2\. `member` Rolünün Bekleyen Onay Talebini İptal Edebilmesi (`expense\_approvals\_screen.dart` \& `firestore.rules`):

&#x20;  - `member` rolü eşik üstü harcama girip `pending` durumundaki bir onay talebi açtığında, yanlış tutar veya kategori girdiyse henüz `owner` tarafından onaylanmadan/reddedilmeden kendi talebini geri çekebilsin (`İptal Et` aksiyonu ile durum `cancelled` olsun ve bakiye etkilenmesin).

&#x20;  - `firestore.rules` içinde `expense\_approvals` update kuralında talebi oluşturan `member`'ın (`resource.data.requestedBy == request.auth.uid`) yalnızca `pending` durumundaki kendi talebini `cancelled` durumuna çekebilmesine izin ver; `approved` veya `rejected` yapmasını kesinlikle engelle.



3\. Kritik Yönetim İşlemlerinin Tam `audit\_logs` Kaydı:

&#x20;  - Üye ekleme (`member` / `viewer`), üye rolü değiştirme, üye çıkarma, çalışma alanı onay eşiği (`approvalThresholdMinor`) güncelleme, harcama onayı/reddi/iptali ve `admin` tarafından `roles` koleksiyonu güncelleme işlemlerinin tamamının `audit\_logs` koleksiyonuna anlamlı `action`, `actorId`, `targetId` ve açıklama ile yazıldığını doğrula ve eksik olanları ekle.



4\. `admin` Üzerinden Global Sistem Yöneticisi Yönetimi (`admin\_audit\_screen.dart` \& `role\_admin\_repository.dart`):

&#x20;  - `globalRole == 'admin'` olan kullanıcı `Sistem \& Rol Yönetimi` ekranında, e-posta adresi üzerinden kayıtlı bir kullanıcının `users.globalRole` alanını (`admin` ↔ `user`) güncelleyebilsin (kendi `admin` yetkisini yanlışlıkla kaldırmasını engelleyen kontrol ile).



5\. 4 Rol Uçtan Uca Senaryo Testleri ve PDD Dokümantasyonu:

&#x20;  - `test/` altında 4 rolün (`admin`, `owner`, `member`, `viewer`) menü görünürlüğü, route koruması, eşik altı/üstü harcama ve onay akışı, `member` talep iptali ve dinamik bütçe uyarılarını doğrulayan kapsamlı widget/unit testleri ekle.

&#x20;  - Tüm bu değişiklikleri PDD standardı gereği `docs/prompts/12-faz2-operational-polish-and-role-tests.md` dosyası olarak kaydet; `docs/06-authentication-authorization.md` ve `docs/modules/governance-and-reporting.md` dosyalarını güncel kurallarla senkronize et.

&#x20;  - Son olarak `flutter analyze` ve `flutter test` çalıştırıp tüm sonuçları raporla.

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

### Prompt #35 — Birebir Ham Metin

## **otuzbeş:Mevcut Bütçem projesinde `ExpenseApprovalsScreen` (`lib/screens/.../expense\_approvals\_screen.dart`) ekranındaki onay kartlarında "Talep Eden:" satırında ham `requestedBy` UID'si (`iMXJ1LDVco...`) yerine kullanıcının adını (`displayName`, yoksa `email`, o da yoksa kısa UID) göster:**



**1. `activeHouseholdMembersUsersProvider` (veya talep listesindeki `requestedBy` / `decidedBy` UID'leri için `fetchUsersByIds`) kullanarak kullanıcı bilgilerini eşleştir ve "Talep Eden: <Ad Soyad veya E-posta>" şeklinde göster (mevcut kullanıcıysa yanına `(Siz)` ekle).**

**2. Aynı zamanda Firebase Console'da yeni oluşturulan `expense\_approvals` (`householdId` ASC, `requestedBy` ASC, `createdAt` DESC) bileşik indeksinin `firestore.indexes.json` dosyasında da tanımlı olduğundan emin ol.**

**3. Değişiklikten sonra `flutter analyze` ve `flutter test` çalıştırıp tüm testlerin geçtiğini doğrula.**

---
