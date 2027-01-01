# Modules / Transactions — Temel Yapı (`base.md`)

## Modül Özeti
Bu dosya; hesaplar, kategoriler, işlemler (`runTransaction`), `int` kuruş hassasiyeti ve `budgets` `resource == null` kök neden çözümünün birebir ham promptlarını içerir.

- **İçerdiği Promptlar:** #7, #12, #13, #14, #15, #16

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

### Prompt #12 — Birebir Ham Metin

## oniki:Az önce yayınladığın Adım 7 `firestore.rules` güncellemesinden sonra emülatörde `owner` hesabıyla (`test@butcem.com`) yeni gider/masraf eklemeye çalıştığımda "Bu işlem için yetkiniz bulunmuyor" (`permission-denied`) hatası aldım.



Hemen kök nedeni bul ve düzelt:

1\. `firestore.rules` içindeki `transactions` `allow create` ve yeni eklediğin `canCreateApprovedTransaction(...)` fonksiyonunu `lib/repositories/transaction\_repository.dart` (`createTransaction`) ile satır satır karşılaştır.

&#x20;  - `owner` / `admin` rolü eşiğe bakılmaksızın işlem oluşturabilmeli.

&#x20;  - `households` dokümanında `approvalThresholdMinor` alanı eksik/null veya `0` ise kural patlamamalı (`.get('approvalThresholdMinor', 0)` / null-safe kontrol!).

&#x20;  - `approvalStatus` değerleri (`approved`, `not\_required`, `pending`) Dart koduyla birebir aynı olmalı.

&#x20;  - Ayrıca `notifications` `allow create` veya `budgets` `allow update` / `audit\_logs` `allow create` kurallarından hangisinin `RunBatch` / `runTransaction` içinde `permission-denied` fırlattığını da kontrol et.

2\. `firestore.rules` dosyasını düzelt ve `docs/prompts/07-audit-fixes-and-polish.md` içine bu düzeltmeyi ekle.

3\. `flutter analyze` ve `flutter test` çalıştır.

4\. Bana tam olarak hangi satırın `permission-denied` verdiğini ve değiştirdiğin `firestore.rules` satırlarını dürüstçe raporla.

---

### Prompt #13 — Birebir Ham Metin

## onüç:Güncel `firestore.rules` dosyasını Firebase Console'a Publish etmeme rağmen `test@butcem.com` (`owner`) ile yeni masraf eklerken hâlâ "Bu işlem için yetkiniz bulunmuyor" (`permission-denied`) hatası alıyorum.



Tahmin yürütme; kesin olarak yakala:

1\. `firestore.rules` dosyasındaki \*\*`transactions` `allow create`\*\*, \*\*`accounts` `allow update`\*\*, \*\*`budgets` `allow update`\*\*, \*\*`audit\_logs` `allow create`\*\* ve \*\*`notifications` `allow create`\*\* kurallarının TAMAMINI `TransactionRepository.createTransaction()` içindeki her bir `transaction.set/update` alanıyla tek tek karşılaştır (özellikle `affectedKeys()`, `isOwnerOrAdmin`, `get()`/`exists()` toplam çağrı sayısı <= 10 ve eksik/null alanlar).

2\. `lib/repositories/transaction\_repository.dart` içinde `FirebaseException` yakalanırken sadece debug modda (`kDebugMode`) `debugPrint('TX ERROR \[${e.code}] ${e.message}');` ekle ki bir daha hangi koleksiyon/kural reddettiyse konsolda direkt görelim.

3\. Gerçek hatayı bulursan düzelt, `flutter analyze` ve `flutter test` çalıştır; bana exact bulguyu dürüstçe raporla.

---

### Prompt #14 — Birebir Ham Metin

## ondört:Hiçbir tahmin yürütme ve `firestore.rules` değiştirme.

`lib/repositories/transaction\_repository.dart` içindeki `createTransaction()` metoduna (sadece `kDebugMode` için) her bir yazma adımını numaralandıran (`STEP 1 accounts`, `STEP 2 transactions`, `STEP 3 budgets`, `STEP 4 audit\_logs`) ve tam `FirebaseException` öncesi hangi alanların yazıldığını (`householdId`, `approvalStatus`, `affectedKeys`, `uid`) yazdıran kısa debug log ekle; AYRICA `firestore.rules` dosyasının `transactions`, `accounts`, `budgets`, `audit\_logs` ve `hasHouseholdRole` bloklarını bana burada ham olarak göster.

---

### Prompt #15 — Birebir Ham Metin

## onbeş:Yeni Android Studio derlemesinde (PID 3693) `TX ERROR \[permission-denied]` basıldı ama HİÇ `STEP 1–4` satırı basılmadı! Yani hata `STEP 1` öncesinde veya başka bir repository içindeki `runTransaction` çağrısında oluyor.



1\. `lib/services/firestore\_service.dart` içinde `TX ERROR` yazdırdığın catch bloğuna (sadece `kDebugMode` için) `debugPrint('TX STACK:\\n$st');` ve `TransactionRepository.createTransaction()` metodunun en başına (`STEP 0 ENTER createTransaction`) log ekle.

2\. `createTransaction()` içinde `STEP 1`'den önce yapılan tüm Firestore okuma/yazma satırlarını (`budgets` sorgusu dahil) ve `TransactionFormScreen`'in "Kaydet" butonunun hangi metodu çağırdığını bana burada ham olarak göster.

3\. Henüz `firestore.rules` değiştirme; sadece kesin kanıtı çıkaralım.

---

### Prompt #16 — Birebir Ham Metin

## onaltı:Kök neden %100 bulundu! `TransactionRepository` henüz var olmayan bir `budgets/{budgetId}` dokümanında `transaction.get(ref)` çağırıyor. `firestore.rules` içindeki `budgets` `allow read` kuralı `resource == null` kontrolü olmadan `resource.data.householdId` okuduğu için Firestore kuralı `permission-denied` fırlatıyor!



Yapılacaklar:

1\. `firestore.rules` içindeki `budgets` kuralında `allow read` yerine güvenli şekilde ayır:

&#x20;  - `allow get: if isSignedIn() \&\& (resource == null || isGlobalAdmin() || isHouseholdMember(resource.data.householdId));`

&#x20;  - `allow list: if isGlobalAdmin() || isHouseholdMember(resource.data.householdId);`

&#x20;  (Aynı `resource == null` riski `transaction.get()` veya `doc().get()` yapılan başka koleksiyonlarda — ör. `recurring\_rules` / `notifications` / `users` / `expense\_approvals` — var mı hızlıca kontrol et!)

2\. `STEP 0`, `STEP 0.5`, `STEP 1–4` geçici debug loglarını temizle (isteğe bağlı olarak `kDebugMode` içindeki kısa `TX ERROR` logu kalabilir).

3\. `flutter analyze` ve `flutter test` çalıştır.

4\. `docs/prompts/07-audit-fixes-and-polish.md` içine bu kesin kök nedeni ve düzeltmeyi kaydet.

---
