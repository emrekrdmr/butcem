# Screen — Dashboard, Özet, Raporlar ve Bildirimler

## Modül Özeti
Bu dosya; `MainShellScreen`, `DashboardScreen`, `ReportsScreen`, `NotificationsScreen` ve UI/UX tema cilasının birebir ham promptlarını içerir.

- **İçerdiği Promptlar:** #7, #17, #26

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
