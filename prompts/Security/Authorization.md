# Security — Authorization (Yetkilendirme ve RBAC)

## Modül Özeti
Bu dosya; 4 katmanlı rol mimarisi (`admin`, `owner`, `member`, `viewer`), `roles` koleksiyonu bağlantısı, `hasPermissionProvider`, `GoRouter` guard ve dinamik menü yetkilendirmesinin birebir ham promptlarını içerir.

- **İçerdiği Promptlar:** #2, #22, #23, #27, #28, #29

---

### Prompt #2 — Birebir Ham Metin

## ikinci:"Bütçem" projemizin Adım 2 aşamasına geçiyoruz.

Önceki adımdaki `docs/01-project-overview.md` ... `docs/06-authentication-authorization.md` dokümanlarını referans al ve onlarla birebir uyumlu ilerle.



KESİN KURALLAR (DÜRÜSTLÜK VE KALİTE):

1\. `docs/04-database-design.md` ve `docs/06-authentication-authorization.md` dosyalarındaki koleksiyon ve rol isimlerine birebir sadık kal (`admin`, `owner`, `member`, `viewer`).

2\. Sahte/dummy `firebase\_options.dart` veya sahte `google-services.json` OLUŞTURMA. Firebase bağlantısı henüz yapılmadığı için `lib/main.dart` içinde Firebase yoksa uygulamanın çökmeden dürüst bir "Firebase yapılandırması bekleniyor" durumu veya temiz bir yapılandırma ayrımı olsun; sahte mock login ile "giriş yapıldı" gibi davranma.

3\. Bu adımda `docs/prompts/02-core-and-security-rules.md` dosyasına bu prompt'u ve sonunda uyguladığın değişiklik özetini kaydet.



YAPILACAKLAR:



1\. `pubspec.yaml` Paketleri (Flutter 3.29.1 / Dart 3.7.0 uyumlu kararlı sürümler):

\- `flutter\_riverpod`

\- `go\_router`

\- `firebase\_core`

\- `firebase\_auth`

\- `cloud\_firestore`

\- `intl`

\- `equatable` (veya freezed kullanmayacaksan sade, bakımı kolay model eşitliği)

Paketleri ekle ve `flutter pub get` çalıştır. (Sürüm çakışması çıkarsa çöz ve raporla.)



2\. `lib/core/` Çekirdek Katmanı:

\- `lib/core/constants/app\_constants.dart`: Uygulama adı, desteklenen roller (`admin`, `owner`, `member`, `viewer`), 16 Firestore koleksiyon adı sabiti, varsayılan para birimi (`TRY`) ve onay eşiği gibi sabitler.

\- `lib/core/errors/app\_exception.dart`: Uygulama genelinde kullanılacak anlaşılır hata sınıfları (Auth, Permission, Validation, Network, NotFound, Transaction, Configuration) ve Firebase hata kodlarını Türkçe kullanıcı dostu mesaja çeviren yardımcı.

\- `lib/core/utils/money\_utils.dart`: Kuruş (`int amountMinor`) <-> `TL` formatlama ve kullanıcı girdisinden güvenli `amountMinor` parse etme fonksiyonları (`double` yuvarlama hatası olmadan, negatif/geçersiz girdi kontrolüyle).

\- `lib/core/utils/validators.dart`: E-posta, şifre, zorunlu alan, tutar, tarih/dönem validasyon fonksiyonları (Türkçe net hata mesajları).

\- `lib/core/theme/app\_theme.dart`: Material 3 uyumlu açık/koyu tema (`docs/05-ui-ux-guidelines.md` ile tutarlı renkler, tipografi, input ve buton stilleri).

\- `lib/core/routing/app\_router.dart`: `go\_router` ile temel route path sabitleri ve başlangıç iskeleti (henüz gerçek ekranlar yazılmadı; sadece temiz placeholder route yapısı ve açık TODO/durum mesajları).



3\. Ortak Durum Bileşenleri (`lib/widgets/`):

\- `loading\_view.dart`

\- `error\_view.dart` (yeniden dene butonlu)

\- `empty\_state\_view.dart`

\- `responsive\_scaffold.dart` (telefon/tablet ekran genişliklerine uyumlu basit sarmalayıcı)



4\. Backend Güvenlik Kuralları ve İndeksler (Proje Kökü):

\- `firestore.rules`: 16 koleksiyonun tamamı için GERÇEK rol ve `household\_members` tabanlı Cloud Firestore Security Rules (`rules\_version = '2';`).

&#x20; - Kimliği doğrulanmamış (`request.auth == null`) erişimlerin tümü reddedilmeli.

&#x20; - `viewer` rolü HİÇBİR finansal/yapılandırma koleksiyonuna yazamamalı/silememeli.

&#x20; - `member`, kendi kaydını/onay talebini oluşturabilmeli ama `owner`/`admin` yetkisi isteyen rol/üye/onaylama/silme işlemlerini yapamamalı.

&#x20; - `audit\_logs` yalnızca eklenebilir (append-only) olmalı; güncelleme ve silme kesinlikle engellenmeli.

&#x20; - Hiçbir koleksiyonda `allow read, write: if true;` gibi güvensiz açık kural OLMAMALI.

\- `firestore.indexes.json`: `docs/04-database-design.md` içinde belirttiğin bileşik indekslerin tamamını JSON formatında oluştur.

\- `firebase.json`: `firestore.rules` ve `firestore.indexes.json` yollarını gösteren temiz yapılandırma dosyası.



5\. Gerçek Birim Testleri (`test/`):

\- `test/core/money\_utils\_test.dart`: `amountMinor` formatlama, Türkçe virgüllü/noktalı tutar parse etme, 0/negatif/geçersiz girdi, taşma/hassasiyet testleri.

\- `test/core/validators\_test.dart`: E-posta, şifre, tutar ve zorunlu alan validasyonlarının pozitif ve negatif senaryo testleri.

\- `test/core/app\_exception\_test.dart`: Firebase hata kodu eşlemeleri ve varsayılan fallback mesajı testleri.



6\. Doğrulama ve Testler:

İşin bitince terminalde çalıştır:

\- `flutter pub get`

\- `flutter analyze`

\- `flutter test`

\- `git status`



7\. ÇIKTI RAPORU (ZORUNLU):

1\. Oluşturulan/güncellenen tüm dosyalar

2\. `pubspec.yaml`'a eklenen paketler ve kesin sürümleri

3\. `firestore.rules` içinde korunan 16 koleksiyonun kısa özeti (hangi rol ne yapabiliyor, `allow read, write: if true` var mı?)

4\. Terminal doğrulama sonuçları (`flutter analyze`, `flutter test` — geçen/kalan test sayıları ve varsa uyarılar birebir)

5\. Eksik kalan / bir sonraki adımda manuel yapılacak şeyler (Firebase Console, `flutterfire configure` vb.)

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
