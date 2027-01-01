# Modules / Household — Temel Yapı (`base.md`)

## Modül Özeti
Bu dosya; bireysel/ortak çalışma alanı (`households`) oluşturma, üye ekleme/çıkarma, `archiveHousehold`, `leaveHousehold` ve üye kartı düzeninin birebir ham promptlarını içerir.

- **İçerdiği Promptlar:** #9, #11, #22, #23, #30, #31, #34, #36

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

### Prompt #34 — Birebir Ham Metin

## **otuzdört:Mevcut Bütçem projesinde ekran görüntüleri ve debug loglarında tespit edilen şu iki hatayı düzelt:**



**1. Yeni Çalışma Alanı Oluşturma `PERMISSION\_DENIED` Hatası (`firestore.rules` \& `HouseholdRepository`):**

&#x20;  **- `HouseholdRepository.createHousehold` (ve varsa diğer çalışma alanı oluşturma/başlatma) metodunun Firestore batch içinde yazdığı tüm dokümanları (`households`, `household\_members`, `audit\_logs` vb.) ve gönderdiği `entityType` / `action` değerlerini incele.**

&#x20;  **- `firestore.rules` içinde `audit\_logs` `allow create` kuralının yeni oluşturulan bir `householdId` için başarısız olmaması için: yeni oluşturulan çalışma alanı audit kaydında `getAfter(/databases/$(database)/documents/households/$(request.resource.data.householdId)).data.ownerId == request.auth.uid` durumuna izin ver ve `createHousehold` içindeki `entityType` / `action` değerlerinin `firestore.rules` beyaz listesiyle birebir eşleşmesini sağla.**



**2. Aktif Alan Üyeleri Listesinde `userId` Yerine Kullanıcı Adı/E-postası Gösterimi (`HouseholdManagementScreen`):**

&#x20;  **- `HouseholdManagementScreen` içinde \*\*Aktif Alan Üyeleri\*\* listesinde ham `member.userId` (`eWujabCGMG...`) göstermek yerine `users/{member.userId}` dokümanından kullanıcının `displayName` (yoksa `email` veya fallback olarak kısa UID) bilgisini çekip göster (mevcut kullanıcının yanında `(Siz)` etiketi korunsun).**

&#x20;  **- `firestore.rules` içinde `users/{userId}` `allow get` kuralının oturum açmış kullanıcıların kendi çalışma alanlarındaki diğer üyelerin temel profil bilgilerini (`displayName`, `email`) okuyabilmesine izin verdiğini doğrula.**



**3. Doğrulama:**

&#x20;  **- Değişikliklerden sonra `flutter analyze` ve `flutter test` çalıştırıp tüm testlerin geçtiğini doğrula.**

---

### Prompt #36 — Birebir Ham Metin

## **otuzaltı:`household\_management\_screen.dart` içindeki \*\*Aktif Alan Üyeleri\*\* kartında sağdaki rol seçici dropdown (`Üye (member)`) ve üye çıkarma butonu orta sütunu fazla daralttığı için kullanıcı adı ve e-posta harf harf alt satıra kırılıyor:**



**1. Üye kartı düzenini iyileştir: üst satırda avatar + kullanıcı adı (`maxLines: 1, overflow: TextOverflow.ellipsis`) ve alt satırda rol + e-posta yer alsın; başka bir üye için sağdaki rol dropdown ve çıkarma aksiyonu metni sıkıştırmayacak şekilde kompakt veya alt satırda dengeli konumlandırılsın.**

**2. Ardından `flutter analyze` ve `flutter test` çalıştırıp tüm testlerin geçtiğini doğrula.**

---
