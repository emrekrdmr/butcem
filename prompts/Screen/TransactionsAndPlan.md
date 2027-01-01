# Screen — İşlemler ve Planlama Ekranları

## Modül Özeti
Bu dosya; işlem, hesap, kategori, bütçe, fatura/kural, birikim hedefi ve onay ekranları ile fiziksel telefon `DropdownButton` düzeltmelerinin birebir ham promptlarını içerir.

- **İçerdiği Promptlar:** #7, #8, #9, #18

---

### Prompt #7 — Birebir Ham Metin

## yedinci:"Bütçem" projemizin Adım 4 aşamasına geçiyoruz (Modül 2: Çekirdek Finans — Ekran 4'ten 9'a).

Önceki adımlardaki `docs/01-project-overview.md` ... `docs/06-authentication-authorization.md`, `firestore.rules`, `lib/models/`, `lib/core/` ve `lib/providers/auth\_providers.dart` yapısına birebir sadık kal.



KESİN KURALLAR (DÜRÜSTLÜK VE KALİTE):

1\. Hiçbir sahte/mock işlem (gelir/gider) ekleme! Tüm hesaplar, kategoriler ve işlemler gerçek Cloud Firestore'dan okunup yazılacak.

2\. Parasal tüm tutarlar `int` (`amountMinor`, `balanceMinor`) olacak; `double` ile bakiye hesabı yapma.

3\. İşlem ekleme, güncelleme ve silme sırasında hesap bakiyesini (`accounts.balanceMinor`) MUTLAKA `FirebaseFirestore.runTransaction` ile atomik güncelle (gelir +, gider -, transfer kaynak - ve hedef +; güncellemede eski etkiyi geri alıp yenisini uygula; silmede etkiyi geri al). Ayrıca her oluşturma/güncelleme/silme işleminde `audit\_logs` kaydı ekle.

4\. `viewer` rolü için oluşturma/düzenleme/silme aksiyonlarını UI'da kapat/gizle; `firestore.rules` içinde değişiklik gerekirse açıkça belirt ve raporda "Firebase Console'da yeniden Publish edilmeli" uyarısı ver.

5\. `docs/modules/core-finance.md` ve `docs/prompts/04-dashboard-accounts-categories-transactions.md` dosyalarını eksiksiz oluştur.



YAPILACAKLAR:



1\. Repository ve Service Katmanı (`lib/repositories/`):

\- `account\_repository.dart`: Aktif `householdId` için hesapları gerçek zamanlı `watchAccounts()`, oluşturma, güncelleme, silme (bağlı işlem varsa kullanıcıya güvenli uyarı/arşivleme mantığı).

\- `category\_repository.dart`: Aktif `householdId` için kategorileri `watchCategories()`, oluşturma, güncelleme, silme ve `seedDefaultCategoriesIfEmpty()` (yalnızca `owner`/`admin` için ve koleksiyon boşsa gerçek Türkçe kategori tanımları ekler: Maaş, Ek Gelir, Market, Fatura, Ulaşım, Kira, Sağlık, Yemek, Eğlence, Diğer; sahte işlem eklemez).

\- `transaction\_repository.dart`:

&#x20; - `watchTransactions()` (tarihe göre azalan, opsiyonel filtreler: tür, kategori, hesap, arama metni)

&#x20; - `createTransaction(...)` (`runTransaction` ile bakiye + işlem + `audit\_logs`; transferde `accountId != toAccountId` zorunlu!)

&#x20; - `updateTransaction(...)` (`runTransaction` ile eski etkinin geri alınması + yeni etkinin uygulanması + `audit\_logs`)

&#x20; - `deleteTransaction(...)` (`runTransaction` ile bakiye geri alma + silme + `audit\_logs`)

&#x20; - (Not: `firestore.indexes.json` içindeki bileşik indekslerle uyumlu sorgu kullan; eksik indeks çıkarsa açıkça raporla!)



2\. Riverpod Provider Katmanı (`lib/providers/`):

\- `finance\_providers.dart`: Aktif `householdId` değiştiğinde otomatik yenilenen `accountsProvider`, `categoriesProvider`, `transactionsProvider`, `transactionFilterProvider` ve `dashboardSummaryProvider` (toplam bakiye, bu ayki gelir, bu ayki gider, net durum, son 5 işlem — tamamen gerçek veriden hesaplanmış).



3\. Ana Navigasyon Kabuğu + 6 Gerçek Ekran (`lib/screens/`):

Mevcut `home\_shell\_placeholder\_screen.dart` yerine Material 3 `NavigationBar` içeren gerçek bir `MainShellScreen` oluştur (sekmeler: \*\*Özet\*\*, \*\*İşlemler\*\*, \*\*Plan\*\* \[Adım 5'te doldurulacak temiz yer tutucu], \*\*Daha Fazla\*\* \[Hesaplar, Kategoriler, Çıkış Yap vb.]).



Gerçek Ekranlar (4–9):

\- \*\*Ekran 4:\*\* `lib/screens/dashboard/dashboard\_screen.dart`

&#x20; - Aktif bütçe alanı, kullanıcı rol rozeti, gizlenebilir toplam bakiye özeti

&#x20; - Bu ay: Toplam Gelir / Toplam Gider / Net Akış kartları

&#x20; - Hesap özet şeridi \& hızlı aksiyonlar (Yeni İşlem, Hesaplar, Kategoriler)

&#x20; - Son 5 işlem listesi (`LoadingView`, `ErrorView`, `EmptyStateView` tam!)

\- \*\*Ekran 5:\*\* `lib/screens/transactions/transaction\_list\_screen.dart`

&#x20; - Arama kutusu + tür (Tümü / Gelir / Gider / Transfer), kategori ve hesap filtreleri

&#x20; - Gerçek zamanlı liste, detaya gitme ve yeni işlem ekleme FAB (`viewer` için gizli)

\- \*\*Ekran 6:\*\* `lib/screens/transactions/transaction\_form\_screen.dart`

&#x20; - Gelir / Gider / Transfer oluşturma ve mevcut işlemi düzenleme

&#x20; - Tutar (`MoneyUtils.parseToMinor`), hesap (transferde kaynak + hedef), kategori, tarih, not/açıklama validasyonları

\- \*\*Ekran 7:\*\* `lib/screens/transactions/transaction\_detail\_screen.dart`

&#x20; - Tüm işlem detayları, düzenle ve onay dialog'lu silme (role göre kontrollü)

\- \*\*Ekran 8:\*\* `lib/screens/accounts/accounts\_screen.dart`

&#x20; - Nakit, Banka, Kredi Kartı, Birikim hesaplarını listeleme, ekleme, düzenleme, arşivleme/silme (`owner`/`admin`)

\- \*\*Ekran 9:\*\* `lib/screens/categories/categories\_screen.dart`

&#x20; - Gelir ve Gider kategorilerini listeleme, ekleme, düzenleme, silme + boşsa tek dokunuşla "Varsayılan Kategorileri Yükle" butonu (`owner`/`admin`)



4\. Router Güncellemesi (`lib/core/routing/app\_router.dart`):

\- Tüm yeni ekranların route tanımlarını ekle (`viewer` gibi yetkisiz rollerin doğrudan form route'una gitmesini de guard et).



5\. Testler (`test/`):

\- `test/core/balance\_calculation\_test.dart` (veya `test/providers/dashboard\_summary\_test.dart`): Gelir/gider/transfer bakiye delta hesaplaması, güncelleme ve silme geri alma matematiği, aylık özet hesabı birim testleri.

\- `test/screens/transaction\_form\_test.dart`: Form validasyonu, transferde aynı hesap engeli ve `viewer` rolünde aksiyon gizleme widget testleri.



6\. Doğrulama:

Terminalde çalıştır:

\- `flutter analyze`

\- `flutter test`

\- `git status`



7\. ÇIKTI RAPORU (ZORUNLU):

1\. Oluşturulan/güncellenen tüm dosyalar

2\. Eklenen ekranların listesi (19 ekranın kaçıncı ekranları tamamlandı?)

3\. `runTransaction` bakiye tutarlılığı mantığı (ekleme / güncelleme / silme / transfer)

4\. `firestore.rules` veya `firestore.indexes.json` değişti mi? (Firebase Console'da manuel Publish/Index adımı var mı?)

5\. Terminal doğrulama sonuçları (`flutter analyze`, `flutter test` — geçen/kalan toplam test sayısı)

6\. Bilinen eksik/risk veya bir sonraki adım önerisi

---

### Prompt #8 — Birebir Ham Metin

## sekizinci:"Bütçem" projemizin Adım 5 aşamasına geçiyoruz (Modül 3: Planlama — Ekran 10–12).

Önceki adımlardaki `docs/01` ... `docs/06`, `firestore.rules`, `lib/models/`, `lib/repositories/` ve `lib/providers/` yapısına birebir sadık kal.



KESİN KURALLAR (DÜRÜSTLÜK VE KALİTE):

1\. Hiçbir sahte/mock veri üretme. Tüm işlemler gerçek Cloud Firestore'dan okunup yazılacak.

2\. Parasal tüm tutarlar `int` (`limitAmountMinor`, `spentMinor`, `targetAmountMinor`, `currentAmountMinor`, `amountMinor`) olacak.

3\. Cloud Functions (Blaze) kullanılmadığı için `recurring\_rules` ve gecikmiş `bills` kontrollerini Spark plana uygun \*\*on-app-open / lazy sync\*\* servisiyle (`idempotencyKey` ve `runTransaction` kullanarak, mükerrer kayıt üretmeden) gerçekleştir ve bunu `docs/modules/planning.md` içinde dürüstçe belgele.

4\. `viewer` rolü hiçbir planlama/ödeme/katkı yazma aksiyonu görmemeli; `member` rolü `firestore.rules` sınırlarına uygun davranmalı.

5\. `docs/modules/planning.md` ve `docs/prompts/05-budgets-recurring-bills-goals.md` dosyalarını eksiksiz oluştur.



YAPILACAKLAR:



1\. Repository \& Senkronizasyon Katmanı (`lib/repositories/` ve `lib/services/`):

\- `budget\_repository.dart`: Dönem (`yyyy-MM`) ve kategori bazlı bütçe CRUD + gerçek zamanlı `watchBudgets(householdId, period)`.

\- `transaction\_repository.dart` Güncellemesi: Gider işlemi eklendiğinde, güncellendiğinde veya silindiğinde eşleşen `budgets` dokümanı varsa `spentMinor` alanını atomik olarak (`runTransaction` veya güvenli senkronizasyonla) güncelle. (`firestore.rules` ile tam uyumlu olduğundan emin ol!)

\- `recurring\_rule\_repository.dart` \& `bill\_repository.dart`: Tekrarlayan kural CRUD, fatura CRUD ve faturayı "Ödendi İşaretle" (gerçek gider işlemi oluşturma + hesap bakiyesi düşme + faturayı `paid` yapma — tek `runTransaction`!).

\- `lib/services/planning\_sync\_service.dart`: Uygulama açılışında / aktif bütçe alanı yüklendiğinde:

&#x20; - Vadesi gelmiş aktif `recurring\_rules` kayıtlarını `idempotencyKey` ile kontrol edip eksik işlemleri/faturaları üretir ve `lastRunAt`/`nextRunAt` günceller.

&#x20; - Vadesi geçmiş ödenmemiş `bills` kayıtlarını `overdue` olarak işaretler ve ilgili kullanıcıya `notifications` dokümanı oluşturabilir.

&#x20; - Bütçe limitinin `%80` veya `%100`'ünü aşan durumlar için `notifications` uyarısı üretir (aynı dönem/eşik için mükerrer bildirim atmamalı!).

\- `savings\_goal\_repository.dart`: Birikim hedefi CRUD + `addContribution(...)` (`runTransaction` ile `goal\_contributions` kaydı + `savings\_goals.currentAmountMinor` artışı + seçilen `accounts.balanceMinor` düşüşü + hedefe ulaşıldıysa `status: completed` + `audit\_logs`).



2\. Riverpod Provider Katmanı (`lib/providers/planning\_providers.dart`):

\- `selectedBudgetPeriodProvider`, `budgetsProvider`, `recurringRulesProvider`, `billsProvider`, `savingsGoalsProvider`, `goalContributionsProvider`, `planningSyncControllerProvider`.



3\. 3 Gerçek Ekran (Ekran 10–12) ve `MainShellScreen` Entegrasyonu:

`MainShellScreen`'deki \*\*Plan\*\* sekmesini (`\_PlanPlaceholderTab`) kaldırıp gerçek planlama hub'ına bağla (Bütçeler, Faturalar \& Tekrarlayan Kurallar, Birikim Hedefleri geçişleriyle):

\- \*\*Ekran 10:\*\* `lib/screens/budgets/budgets\_screen.dart`

&#x20; - Dönem seçici (`yyyy-MM`), toplam bütçe vs toplam harcanan özet kartı, kategori bazlı ilerleme çubuğu (`LinearProgressIndicator`, %80 sarı / %100 kırmızı uyarı), bütçe ekle/düzenle/sil (`owner`/`admin`).

\- \*\*Ekran 11:\*\* `lib/screens/bills/recurring\_bills\_screen.dart`

&#x20; - İki sekme: \*\*Faturalar\*\* (yaklaşan, gecikmiş, ödenmiş + "Ödendi İşaretle" dialog'u) ve \*\*Tekrarlayan Kurallar\*\* (maaş, kira, abonelik CRUD + "Şimdi Senkronize Et" manuel tetikleme butonu).

\- \*\*Ekran 12:\*\* `lib/screens/goals/savings\_goals\_screen.dart`

&#x20; - Birikim hedefleri kartları, ilerleme yüzdesi, hedef ekle/düzenle/sil (`owner`/`admin`), "Katkı Ekle" dialog'u ve katkı geçmişi (`goal\_contributions`).



4\. Router Güncellemesi (`lib/core/routing/app\_router.dart`):

\- `/budgets`, `/recurring-bills`, `/goals` rotalarını ekle ve bağla.



5\. Testler (`test/`):

\- `test/core/planning\_logic\_test.dart`: Bütçe kullanım yüzdesi ve `%80`/`%100` eşik hesabı, `nextRunAt` hesaplama (aylık/haftalık/yıllık), `idempotencyKey` tekilliği, hedef tamamlama kontrolü birim testleri.

\- `test/screens/planning\_screens\_test.dart`: `BudgetsScreen` (boş/dolu/%100 aşım durumu ve `viewer` rolü yazma gizleme) ve `SavingsGoalsScreen` widget testleri.



6\. Doğrulama:

\- `flutter analyze`

\- `flutter test`

\- `git status`



7\. ÇIKTI RAPORU (ZORUNLU):

1\. Oluşturulan/güncellenen tüm dosyalar

2\. Tamamlanan ekranlar (19 ekranın kaçı tamam?) ve aktif kullanılan koleksiyon sayısı (16 koleksiyonun kaçı aktif?)

3\. `planning\_sync\_service.dart` idempotency ve Spark plan çalışma özeti

4\. `firestore.rules` veya `firestore.indexes.json` değişti mi? (Firebase Console'da manuel Publish/Index adımı var mı?)

5\. Terminal doğrulama sonuçları (`flutter analyze`, `flutter test` — toplam geçen/kalan test sayısı)

6\. Bilinen eksik/risk veya bir sonraki adım önerisi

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

### Prompt #18 — Birebir Ham Metin

## onsekiz:Gerçek telefonda (koyu tema, TECNO CK6n) yaptığım canlı testte 3 somut pürüz yakaladım; sadece bunları temizce düzelt:



1\. \*\*Kırmızı Ekran Hatası (`DropdownButton` Assertion — Kritik!):\*\*

&#x20;  `TransactionListScreen` ekranında şu hata çıktı:

&#x20;  `Failed assertion: line 1732 pos 10 -> There should be exactly one item with \[DropdownButton]'s value: W8iVysCLrDm8J8R4UKml. Either zero or 2 or more \[DropdownButtonMenuItem]s were detected with the same value.`

&#x20;  - `TransactionListScreen` (hesap ve kategori filtre dropdown'ları) içinde `value`, mevcut `items` listesinde yoksa (veya yinelenen ID varsa) güvenli şekilde `null` olarak verilmeli.

&#x20;  - Aynı riskin \*\*`TransactionFormScreen`, `BudgetsScreen`, `RecurringBillsScreen`, `SavingsGoalsScreen` ve `ExpenseApprovalsScreen`\*\* içindeki tüm `DropdownButton` / `DropdownButtonFormField` widget'larında olup olmadığını kontrol edip hepsini güvenli hale getir.

&#x20;  - Ayrıca `activeHouseholdId` değiştiğinde eski hesap/kategori filtresi temizlensin.



2\. \*\*Koyu Tema Görsel Pürüzler:\*\*

&#x20;  - `lib/widgets/loading\_view.dart`: Koyu temada `CircularProgressIndicator` arka planı/rengi çok silik ve küçük görünüyor; yüksek kontrastlı, net görünür bir halka yap.

&#x20;  - `lib/screens/bills/recurring\_bills\_screen.dart`: `AppBar` başlığı küçük telefonda `Faturalar \& Tekrarlayanl...` diye kesiliyor; \*\*`Faturalar \& Kurallar`\*\* gibi taşmayan temiz bir başlık yap.



3\. \*\*Eksik Firestore İndeks Listesi (Kod Değiştirmeden Raporla):\*\*

&#x20;  - `lib/repositories/` içindeki \*\*tüm\*\* `where(...)` + `orderBy(...)` Firestore sorgularını tara ve Firebase Console → Firestore → Indexes sekmesinde oluşturulması gereken her bir bileşik indeksi \*\*Collection ID + Alan 1 (↑/↓) + Alan 2 (↑/↓)\*\* tablosu olarak bana ver ki eksik hiçbir indeks kalmasın.



4\. \*\*Test \& Doğrulama:\*\*

&#x20;  - `TransactionListScreen` için "filtrede listede olmayan `accountId` / `categoryId` varsa çökmez" widget testi ekle.

&#x20;  - `flutter analyze` ve `flutter test` çalıştır.

&#x20;  - `docs/prompts/09-phone-test-fixes.md` dosyasına bu bulguları ve düzeltmeyi kaydet.

---
