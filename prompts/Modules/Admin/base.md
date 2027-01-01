# Modules / Admin — Temel Yapı (`base.md`)

## Modül Özeti
Bu dosya; `RoleAdminRepository`, `roles` kataloğu, `globalRole` yönetimi, çalışma alanları özeti, `audit_logs` listeleme ve Admin Paneli sunum iyileştirmelerinin birebir ham promptlarını içerir.

- **İçerdiği Promptlar:** #9, #22, #23, #27, #37, #38, #39, #40

---

### Prompt #9 — Birebir Ham Metin

## dokuzuncu:"Bütçem" projemizin Adım 6 aşamasına geçiyoruz (Modül 4: Onaylar, Bildirimler, Raporlar ve Çoklu Rol Yönetimi — Ekran 13–19).

Bu adımla birlikte 19/19 ekranın ve 16/16 Firestore koleksiyonunun tamamı gerçek olarak çalışır hale gelecektir.



Önceki adımlardaki `docs/01` ... `docs/06`, `firestore.rules`, `lib/models/`, `lib/repositories/` ve `lib/providers/` yapısına birebir sadık kal.



KESİN KURALLAR (DÜRÜSTLÜK VE KALİTE):

1\. Hiçbir sahte/mock veri üretme. Tüm veriler gerçek Cloud Firestore'dan okunup yazılacak.

2\. Parasal tüm tutarlar `int` (`amountMinor`, `balanceMinor`, vb.) olacak.

3\. Rapor ekranındaki grafikler gerçek `transactions` verisinden hesaplanacak (ekstra ağır paket eklemene gerek yok; istersen temiz `fl\_chart` veya sade, performanslı native Flutter `CustomPainter`/bar bileşenleri kullan — `pubspec.yaml` eklemesi yaparsan sürüm çakışması olmadığını `flutter pub get` + `flutter analyze` ile kanıtla).

4\. Rol ve yetki kontrolleri hem UI'da hem `firestore.rules` ile tam uyumlu olacak. Özellikle `expense\_approvals` onay/ret, `household\_members` rol değiştirme ve `roles` / `audit\_logs` erişimi yetkisiz rollerde kesinlikle engellenmeli.

5\. `docs/modules/governance-and-reporting.md` ve `docs/prompts/06-approvals-reports-notifications-roles-admin.md` dosyalarını eksiksiz oluştur.



YAPILACAKLAR:



1\. Repository \& Provider Katmanı (`lib/repositories/` \& `lib/providers/`):

\- `expense\_approval\_repository.dart`:

&#x20; - `watchApprovals(householdId)` (tümü veya `pending`)

&#x20; - `createApprovalRequest(...)` (`member`/`owner`/`admin`, `status: 'pending'`)

&#x20; - `decideApproval(...)` (`owner`/`admin` — \*\*onaylandıysa\*\* `runTransaction` içinde `expense\_approvals` durumunu `approved` yap, ilgili işlemi `transactions` olarak oluştur veya mevcut işlemin `approvalStatus` alanını `approved` yap, hesap bakiyesi ve bütçe `spentMinor` güncelle, hedef kullanıcıya `notifications` ve `audit\_logs` yaz! \*\*Reddedildiyse\*\* `rejected`, red nedeni, bildirim ve `audit\_logs` yaz.)

\- `notification\_repository.dart`: Kullanıcıya ait `notifications` listesini `watchNotifications(userId)`, tekil okundu işaretleme (`isRead: true`), tümünü okundu işaretleme ve silme.

\- `household\_repository.dart`:

&#x20; - Kullanıcının üyesi olduğu `households` listesi, yeni ortak/aile bütçe alanı oluşturma (`owner` kaydıyla atomik `WriteBatch`), bütçe alanı seçme/değiştirme (`activeHouseholdIdProvider`).

&#x20; - `household\_members`: üye listeleme, \*\*e-posta veya kullanıcı ID ile üye ekleme\*\* (mevcut `users` dokümanından bularak; kullanıcı yoksa açık Türkçe hata ver), rol değiştirme (`owner` / `member` / `viewer`) ve üye çıkarma / alandan ayrılma + `audit\_logs`.

\- `role\_admin\_repository.dart`:

&#x20; - `roles` koleksiyonunu okuma + `admin` için varsayılan 4 rol tanımını (`admin`, `owner`, `member`, `viewer`) seed etme / güncelleme.

&#x20; - `audit\_logs` koleksiyonunu (aktif bütçe alanı için `owner`/`admin`, sistem geneli için `admin`) filtreleyerek okuma.

\- `settings\_profile\_repository.dart`:

&#x20; - `users/{uid}` profil adı güncelleme.

&#x20; - `app\_settings/{uid}` tema (`light`/`dark`), ana ekranda bakiye gizleme (`hideBalancesOnHome`), uygulama içi uyarı (`enableInAppAlerts`) ve dil tercihlerini okuma/yazma.

&#x20; - `lib/providers/governance\_providers.dart` oluştur; `app\_settings.themeMode` değerini `main.dart` / `MaterialApp.router` temasına gerçek zamanlı bağla!



2\. 7 Gerçek Ekran (Ekran 13–19 — Tamamı Gerçek Firestore Bağlı):

\- \*\*Ekran 13:\*\* `lib/screens/approvals/expense\_approvals\_screen.dart`

&#x20; - Bekleyen / Onaylanan / Reddedilen sekmeleri, `member`/`owner`/`admin` için onay talebi oluşturma dialog'u, `owner`/`admin` için \*\*Onayla / Reddet\*\* aksiyonları.

\- \*\*Ekran 14:\*\* `lib/screens/reports/reports\_screen.dart`

&#x20; - Dönem seçici (`yyyy-MM`), Gelir vs Gider karşılaştırmalı bar görseli, kategori bazlı gider dağılımı (tutar + yüzde + renkli çubuk), son 6 ay nakit akışı özeti ve boş durum (`EmptyStateView`).

\- \*\*Ekran 15:\*\* `lib/screens/notifications/notifications\_screen.dart`

&#x20; - Gerçek bildirim listesi (okunmamış vurgulu), "Tümünü Okundu İşaretle", tekil okundu/silme.

\- \*\*Ekran 16:\*\* `lib/screens/household/household\_management\_screen.dart`

&#x20; - Aktif bütçe alanı seçici \& yeni çalışma alanı oluşturma dialog'u

&#x20; - Üye listesi, üye ekleme (`owner`/`admin`), rol değiştirme dropdown (`owner`/`member`/`viewer`), üye çıkarma.

\- \*\*Ekran 17:\*\* `lib/screens/profile/profile\_screen.dart`

&#x20; - Ad soyad düzenleme, e-posta ve global rol görüntüleme, aktif bütçe alanındaki rol rozeti, şifre sıfırlama e-postası gönderme ve güvenli çıkış.

\- \*\*Ekran 18:\*\* `lib/screens/settings/settings\_screen.dart`

&#x20; - Tema seçimi (Açık / Koyu — uygulamayı anında değiştirsin!), bakiye gizleme varsayılanı, uygulama içi uyarı tercihi (`app\_settings` ile gerçek zamanlı kayıt).

\- \*\*Ekran 19:\*\* `lib/screens/admin/admin\_audit\_screen.dart`

&#x20; - İki sekme: \*\*Denetim Kayıtları (`audit\_logs`)\*\* (`owner`/`admin` erişimli, aksiyon filtresi) ve \*\*Rol Tanımları (`roles`)\*\* (okuma herkese/giriş yapmışlara, düzenleme/seed sadece `admin`).



3\. Navigasyon ve Kabuk Bağlantıları:

\- `MainShellScreen`'deki \*\*Daha Fazla\*\* sekmesini tüm bu ekranlara (Hesaplar, Kategoriler, Harcama Onayları, Raporlar, Bildirimler \[okunmamış rozetli!], Bütçe Alanı \& Üyeler, Profil, Ayarlar, Denetim \& Roller, Çıkış Yap) temiz bir liste olarak bağla.

\- `app\_router.dart` içine 7 yeni ekranın tamamının rotalarını ve rol guard'larını ekle.



4\. Testler (`test/`):

\- `test/core/governance\_logic\_test.dart`: Rapor kategori yüzdesi/toplam hesabı, rol izin matrisi doğrulaması, onay/ret durum geçiş testleri.

\- `test/screens/governance\_screens\_test.dart`: `ExpenseApprovalsScreen` (`viewer` yazma gizleme, `owner` onay/ret butonları), `NotificationsScreen` (boş/okunmamış durumu), `ReportsScreen` (boş/dolu veri) widget testleri.



5\. Doğrulama:

\- `flutter analyze`

\- `flutter test`

\- `git status`



6\. ÇIKTI RAPORU (ZORUNLU):

1\. Oluşturulan/güncellenen tüm dosyalar

2\. \*\*Final Tamlık Kontrolü:\*\* 19/19 ekran listesi + 16/16 Firestore koleksiyonu kullanım tablosu

3\. `firestore.rules` veya `firestore.indexes.json` değişti mi? (Firebase Console'da manuel Publish/Index adımı var mı?)

4\. Terminal doğrulama sonuçları (`flutter analyze`, `flutter test` — toplam geçen/kalan test sayısı)

5\. Kalan eksik/risk veya final canlı test önerileri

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

### Prompt #37 — Birebir Ham Metin

## **otuzyedi:Mevcut Bütçem projesinde YALNIZCA Admin Paneli (`Sistem \& Rol Yönetimi` ekranı dosyası) üzerinde aşağıdaki 3 kozmetik yerleşim iyileştirmesini yap; `firestore.rules`, veritabanı sorguları, provider'lar veya diğer hiçbir ekrana kesinlikle dokunma:**



**1. Üstteki `TabBar` sekme başlığını `"Rol Tanımları \& Metadata Kataloğu"` yerine `"Rol Kataloğu"` yap (böylece `"Denetim Kayıtları"` ve `"Rol Kataloğu"` başlıkları soldan/sağdan kırpılmadan ekrana tam sığsın).**

**2. Rol kartlarında (`Sistem Yöneticisi`, `Alan Sahibi`, `Aktif Üye`, `İzleyici`) üst satırda rol adı + sağda `P:100` etiketi ve düzenleme kalem ikonu yer alsın; rol açıklaması ve `İzinler:` metni ise sağdaki rozetlere sıkışmadan kartın tam genişliğinde alt satırda aksın.**

**3. Sağ alttaki `Varsayılanları Yükle` FAB butonunun en alttaki kartın yazılarını örtmemesi için `Rol Kataloğu` listesinin altına `padding: EdgeInsets.only(bottom: 88)` boşluğu ekle.**



**Değişiklikten sonra `flutter analyze` ve `flutter test` çalıştırıp tüm testlerin geçtiğini doğrula.**

---

### Prompt #38 — Birebir Ham Metin

## **otuzsekiz:YALNIZCA `lib/features/admin/presentation/admin\_audit\_screen.dart` (veya `Sistem \& Rol Yönetimi` ekranının bulunduğu tek dosya) üzerinde aşağıdaki 2 görsel düzenlemeyi yap. Diğer hiçbir dosyaya, provider'a, veritabanı sorgusuna veya `firestore.rules` kurallarına KESİNLİKLE dokunma:**



**1. \*\*Üst Sekme (`TabBar`) Yerleşimi:\*\* Mevcut 3 sekmenin (`Denetim Kayıtları`, `Rol Kataloğu`, `Çalışma Alanları`) ekranda kırpılmadan tam görünmesi için `TabBar` üzerindeki sağ/sol boşlukları (`labelPadding: EdgeInsets.symmetric(horizontal: 10)`) daralt veya sekme başlıklarını `Denetim Kayıtları`, `Rol Kataloğu`, `Alanlar` şeklinde kısaltarak 3 sekmenin de tek satırda kesilmeden görünmesini sağla.**

**2. \*\*Denetim Kayıtları Kartlarındaki Ham ID Metinleri:\*\* `Denetim Kayıtları` listesindeki kartlarda açıklama veya alt bilgide geçen uzun Firestore ID'lerini (20+ karakterlik alfanümerik UID / `householdId` dizilerini) ham haliyle basmak yerine kullanıcı dostu şekilde kısalt (`abc123...xyz9` formatında maskele veya `Alan ID: oDthTv...TdbW` şeklinde göster) ki kartlarda anlamsız uzun karakter yığınları görünmesin.**



**Değişiklikten sonra `flutter analyze` ve `flutter test` çalıştırıp tüm testlerin geçtiğini doğrula.**

---

### Prompt #39 — Birebir Ham Metin

## **otuzdokuz:YALNIZCA `lib/features/admin/presentation/admin\_audit\_screen.dart` dosyası üzerinde aşağıdaki 3 görsel/metin iyileştirmesini yap. Diğer HİÇBİR dosyaya, `firestore.rules` kurallarına, provider'lara veya diğer ekranlara KESİNLİKLE dokunma:**



**1. \*\*Üst Sekme Başlığı:\*\* `TabBar` üzerindeki 3 sekme başlığının hiç kesilmeden tam görünmesi için ilk sekme adını `"Denetim Kayıtları"` yerine `"Kayıtlar"` yap (`Kayıtlar`, `Rol Kataloğu`, `Alanlar`).**

**2. \*\*Denetim Kayıtlarındaki Ham ID'leri İsimlerle Değiştir:\*\* `admin\_audit\_screen.dart` içinde zaten çekilen veya mevcut koleksiyonlardan okunan kullanıcı (`users`: `displayName` / `email`) ve çalışma alanı (`households`: `name`) eşleştirme haritasını (`Map<String, String>`) kullanarak, `Denetim Kayıtları` kartlarında geçen uzun UID ve `householdId` dizilerini (`oDthTv...`, `qTpaDJ...` gibi harf yığınlarını) gerçek \*\*kullanıcı adı/e-postası\*\* ve \*\*çalışma alanı adı\*\* ile değiştir; eşleşme bulunamazsa anlamsız harf dizisi yerine `"Kullanıcı"` veya `"Çalışma Alanı"` yaz (hiçbir ham Firestore ID metni gösterme).**

**3. \*\*Alanlar Sekmesine Detay Ekle:\*\* `Alanlar` sekmesindeki her çalışma alanı kartında yalnızca `"Kişisel Bütçem"` yazması yerine; alt satırlarda \*\*Sahibi\*\* (owner'ın `displayName` veya `email` bilgisi), \*\*Tür \& Üye Sayısı\*\* (`Bireysel` / `Ortak` • `Üye: X`), \*\*Durum\*\* (`Aktif` veya `Arşivli` rozeti) ve \*\*Para Birimi\*\* (`defaultCurrency`) bilgilerini göster.**



**Değişiklikten sonra `flutter analyze` ve `flutter test` çalıştırıp yalnızca `admin\_audit\_screen.dart` dosyasının değiştiğini ve tüm testlerin geçtiğini doğrula.**

---

### Prompt #40 — Birebir Ham Metin

## **kırk:YALNIZCA `lib/screens/admin/admin\_audit\_screen.dart` dosyası üzerinde aşağıdaki 2 sunum iyileştirmesini yap. Diğer HİÇBİR dosyaya, `firestore.rules` kurallarına, provider'lara veya diğer ekranlara KESİNLİKLE dokunma:**



**1. \*\*Alanlar Sekmesinde Sahip E-postası:\*\* `\_HouseholdsSummaryTab` içindeki her çalışma alanı kartında `Sahibi:` satırını yalnızca `displayName` yerine `Ad Soyad (e-posta)` biçiminde (ör. `emre karademir (emre@gmail.com)`) göster ki aynı isimli "Kişisel Bütçem" alanlarının kime ait olduğu tek bakışta net görünsün.**

**2. \*\*Kayıtlar Sekmesinde Düzenli Kart Yerleşimi ve E-posta Gösterimi:\*\* `\_AuditLogsTab` içindeki denetim kaydı kartlarında:**

&#x20;  **- Özet metninde ve `actorId` alanında geçen kullanıcıları isim yerine doğrudan \*\*e-posta adresleriyle\*\* (ör. `ismail@gmail.com`) çözümle.**

&#x20;  **- Alt bilgiyi tek satırda karmaşık metin (`UPDATE • households • mf • ...`) olarak basmak yerine düzenli ve okunaklı satırlar halinde göster:**

&#x20;    **- \*\*Yapan:\*\* `<actorEmail>` (bulunamazsa `Sistem`)**

&#x20;    **- \*\*Alan:\*\* `<householdName>` • \*\*İşlem:\*\* `<CREATE / UPDATE / DELETE>` • `<Tarih Saat>`**



**Değişiklikten sonra `git status --short`, `flutter analyze` ve `flutter test` çalıştırıp yalnızca `admin\_audit\_screen.dart` dosyasının değiştiğini ve 82 testin tamamının geçtiğini doğrula.**

---
