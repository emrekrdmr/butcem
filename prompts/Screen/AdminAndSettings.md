# Screen — Yönetim, Profil, Ayarlar ve Admin Ekranları

## Modül Özeti
Bu dosya; `HouseholdManagementScreen`, `ProfileScreen`, `SettingsScreen` ve `AdminAuditScreen` ekranlarına ait birebir ham promptları içerir.

- **İçerdiği Promptlar:** #9, #17, #36, #37, #38, #39, #40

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

### Prompt #17 — Birebir Ham Metin

## onyedi:"Bütçem" projemizin çalışan mimarisine, veritabanına ve iş kurallarına HİÇ DOKUNMADAN yalnızca görsel tasarım ve kullanıcı deneyimi (UI/UX) cilası yapacağız.



KESİN KURAL (ZERO LOGIC CHANGE):

\- `firestore.rules`, `firestore.indexes.json`, `lib/models/`, `lib/services/`, `lib/repositories/` ve `lib/providers/` dosyalarına KESİNLİKLE dokunma.

\- Mevcut buton aksiyonlarını, validasyonları, rol kontrollerini, route'ları ve test anahtarlarını (Key / tooltip / metin eşleşmeleri dahil) koru.

\- Hiçbir sahte/mock veri veya gereksiz ağır paket ekleme.

\- `docs/prompts/08-ui-ux-polish.md` dosyasını oluşturup yaptığın görsel iyileştirmeleri kaydet.



YAPILACAK GÖRSEL İYİLEŞTİRMELER:



1\. Tema ve Renk Sistemi (`lib/core/theme/app\_theme.dart`):

\- Modern bir kişisel finans uygulaması (fintech) estetiği kur: derin zümrüt/orman yeşili ana renk, yumuşak nötr yüzeyler, yüksek kontrastlı başlıklar ve okunaklı açık/koyu tema uyumu.

\- Kartlar için tutarlı `borderRadius` (16–20px), çok ince kenarlık veya hafif gölge (Material 3 surface tint kirliliği olmadan), ferah iç boşluklar (`padding`).

\- `InputDecorationTheme`, `FilledButtonTheme`, `NavigationBarTheme` ve `ChipTheme` stillerini tek merkezden rafine et.

\- Sayısal tutarlar için `fontFeatures: \[FontFeature.tabularFigures()]` kullanarak rakam hizalamasını profesyonel hale getir.



2\. Ana Ekranlar (Dashboard, İşlemler, Plan, Daha Fazla):

\- \*\*DashboardScreen:\*\* Toplam Net Bakiye kartını daha çarpıcı bir gradient hero kartı yap (gizle/göster göz ikonu ve aktif rol rozeti şık bir şekilde yerleşsin). Gelir/Gider mini kartlarına yumuşak ikon arka planları ekle, hızlı aksiyon butonlarını tek satırda dengeli hizala.

\- \*\*TransactionListScreen \& TransactionDetailScreen:\*\* Gelir (yeşil), Gider (kırmızı), Transfer (mavi/gri) için tutarlı dairesel ikon rozetleri, tarih/kategori hiyerarşisi ve ferah kart satırları.

\- \*\*MainShellScreen:\*\* Alt `NavigationBar` görünümünü (seçili hap/pill vurgusu, net ikonlar) ve \*\*Daha Fazla\*\* menüsünü gruplanmış, şık bölümler halinde düzenle (Finans, Planlama \& Onay, Yönetim \& Hesap).



3\. Auth ve Diğer Ekranlar:

\- \*\*Login / Register / Forgot Password:\*\* Logo/ikon alanını daha zarif bir marka başlığına dönüştür, form alanları arası boşlukları ve klavye açıkken kaydırılabilirliği (`SingleChildScrollView`) mükemmelleştir.

\- \*\*Ortak Durum Bileşenleri (`loading\_view.dart`, `error\_view.dart`, `empty\_state\_view.dart`):\*\* Daha temiz tipografi, dengeli ikon boyutu ve yumuşak renkler.

\- \*\*Budgets, Bills, Goals, Approvals, Reports, Notifications, Household, Profile, Settings, Admin:\*\* Aynı kart, boşluk ve rozet diliyle tutarlılığı sağla (mevcut `RefreshIndicator`, `LinearProgressIndicator` ve grafikler daha okunaklı olsun).



4\. Doğrulama \& Rapor:

\- `flutter analyze` (0 hata/uyarı olmalı)

\- `flutter test` (mevcut 61/61 testin tamamı geçmeye devam etmeli!)

\- Bana sadece hangi UI/tema dosyalarına dokunduğunu, mantık/backend dosyalarına dokunulmadığını (`git diff --stat`) ve test sonucunu dürüstçe raporla.

---

### Prompt #36 — Birebir Ham Metin

## **otuzaltı:`household\_management\_screen.dart` içindeki \*\*Aktif Alan Üyeleri\*\* kartında sağdaki rol seçici dropdown (`Üye (member)`) ve üye çıkarma butonu orta sütunu fazla daralttığı için kullanıcı adı ve e-posta harf harf alt satıra kırılıyor:**



**1. Üye kartı düzenini iyileştir: üst satırda avatar + kullanıcı adı (`maxLines: 1, overflow: TextOverflow.ellipsis`) ve alt satırda rol + e-posta yer alsın; başka bir üye için sağdaki rol dropdown ve çıkarma aksiyonu metni sıkıştırmayacak şekilde kompakt veya alt satırda dengeli konumlandırılsın.**

**2. Ardından `flutter analyze` ve `flutter test` çalıştırıp tüm testlerin geçtiğini doğrula.**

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
