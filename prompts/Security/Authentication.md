# Security — Authentication (Kimlik Doğrulama)

## Modül Özeti
Bu dosya; proje kurulumu, Android Firebase/Gradle/Kotlin 2.1.0 entegrasyonu, atomik `WriteBatch` kayıt akışı, `getAfter()` batch kural düzeltmesi ve `FirebaseAuth` doğrulama adımlarının birebir ham promptlarını içerir.

- **İçerdiği Promptlar:** #1, #3, #4, #5, #6

---

### Prompt #1 — Birebir Ham Metin

## birinci:Sen kıdemli bir Flutter ve Firebase yazılım mimarısın. "Bütçem" isimli üniversite dönem projemizi PDD (Prompt Driven Development) yaklaşımıyla sıfırdan kuracağız.



PROJE BİLGİLERİ:

\- Proje Adı: Bütçem

\- Açıklama: Kullanıcıların gelir ve giderlerini takip etmelerini, bütçelerini planlamalarını ve harcamalarını kontrol etmelerini sağlayan mobil uygulamadır. (Hem bireysel hem ortak/aile bütçe çalışma alanı destekli.)

\- Geliştirici: Emre Karademir (02230224075)

\- GitHub Repo: https://github.com/emrekrdmr/butcem

\- Backend: Firebase (Firebase Authentication + Cloud Firestore + Firestore Security Rules, ücretsiz Spark plan; Cloud Functions kullanılmayacak.)

\- Platform: Flutter + Dart (öncelik Android, Android Studio uyumlu; iOS klasörü korunabilir.)



KESİN ÇALIŞMA KURALLARI (DÜRÜSTLÜK VE KALİTE):

1\. Şu an SADECE proje iskeletini, klasör yapısını ve temel PDD dokümanlarını oluştur. Henüz uygulama ekranlarını veya Firebase bağlantısını kodlama.

2\. Sahte/mock veriyi "gerçek backend entegrasyonu" gibi gösterme. Eksik kalan veya manuel yapılması gereken her adımı açıkça raporla.

3\. Mevcut `.git` klasörüne ve uzak repo bağlantısına kesinlikle zarar verme.

4\. Mevcut klasörde Flutter projesi yoksa `flutter create . --project-name butcem --org com.emrekarademir` komutuyla iskeleti oluştur.



YAPILACAKLAR:



1\. Klasör Yapısı:

Aşağıdaki yapıyı oluştur (boş klasörlerin Git'te görünmesi gerekirse `.gitkeep` koyabilirsin):

\- `docs/`

&#x20; - `01-project-overview.md`

&#x20; - `02-functional-requirements.md`

&#x20; - `03-technical-architecture.md`

&#x20; - `04-database-design.md`

&#x20; - `05-ui-ux-guidelines.md`

&#x20; - `06-authentication-authorization.md`

&#x20; - `modules/` (modül dokümanları için)

&#x20; - `prompts/` (uygulanan prompt ve çıktı kayıtları için)

\- `lib/`

&#x20; - `core/` (`constants/`, `theme/`, `utils/`, `errors/`, `routing/`)

&#x20; - `models/`

&#x20; - `services/`

&#x20; - `repositories/`

&#x20; - `providers/`

&#x20; - `screens/`

&#x20; - `widgets/`

\- `test/`



2\. Temel PDD Dokümanlarını Gerçek İçerikle Doldur (placeholder veya tek cümlelik taslak bırakma):

\- `docs/01-project-overview.md`: Proje amacı, kapsamı, bireysel + ortak bütçe (`household`) yaklaşımı, kullanılan teknolojiler, Spark plan sınırı ve tekrarlayan işlemler/bildirimlerin nasıl yönetileceği (dürüst teknik not).

\- `docs/02-functional-requirements.md`: En az 18 gerçek ekranın listesi, her ekranın amacı, erişebilen roller, Loading/Error/Empty durumları ve navigasyon akışı.

&#x20; Ekran listesi:

&#x20; 1. Login, 2. Register, 3. Forgot Password, 4. Dashboard, 5. Transaction List, 6. Transaction Form (Create/Edit), 7. Transaction Detail, 8. Accounts/Wallets, 9. Categories, 10. Budgets \& Limits, 11. Recurring Rules \& Bills, 12. Savings Goals, 13. Expense Approvals, 14. Reports \& Statistics, 15. Notifications, 16. Household \& Member/Role Management, 17. Profile, 18. Settings (+ Admin/Audit Log ekranı veya modülü dahil olmak üzere rol bazlı erişim tablosu).

\- `docs/03-technical-architecture.md`: Katmanlı mimari (Screen -> Provider/State -> Repository -> Service -> Firebase), klasör sorumlulukları, hata yönetimi, kodlama standartları ve isimlendirme kuralları. State management olarak Riverpod veya Provider'dan birini net seçip gerekçesini yaz.

\- `docs/04-database-design.md`: Aşağıdaki 16 Firestore koleksiyonunun HER BİRİ için alan adları, veri tipleri, zorunluluk durumu, ilişkiler (yabancı anahtar mantığı), CRUD izinleri ve bileşik indeks (composite index) ihtiyaçları:

&#x20; 1. `users`

&#x20; 2. `roles`

&#x20; 3. `households`

&#x20; 4. `household\_members`

&#x20; 5. `accounts`

&#x20; 6. `categories`

&#x20; 7. `transactions`

&#x20; 8. `budgets`

&#x20; 9. `recurring\_rules`

&#x20; 10. `bills`

&#x20; 11. `savings\_goals`

&#x20; 12. `goal\_contributions`

&#x20; 13. `expense\_approvals`

&#x20; 14. `notifications`

&#x20; 15. `audit\_logs`

&#x20; 16. `app\_settings`

&#x20; Ayrıca para birimi/bakiye tutarlılığı için `runTransaction` ve `WriteBatch` kurallarını açıkla.

\- `docs/05-ui-ux-guidelines.md`: Responsive tasarım prensipleri, renk/tipografi sistemi, Material 3 yaklaşımı, form validasyon mesajları, Loading/Error/Empty State bileşen standartları.

\- `docs/06-authentication-authorization.md`: 4 rolün (`admin`, `owner`, `member`, `viewer`) ekran, modül ve CRUD yetki matrisi; sadece UI gizlemenin yeterli olmadığı ve her kuralın `firestore.rules` tarafında nasıl zorlanacağı.

\- `docs/prompts/01-project-setup.md`: Bu ilk adımın prompt'unu ve sonunda uygulanacak değişiklik özetini kayıt altına al.



3\. `README.md` Dosyası:

Proje tanıtımı, klasör yapısı, teknoloji yığını ve yerel çalıştırma adımlarını net şekilde güncelle.



4\. Doğrulama ve Testler:

İşin bitince terminalde şu komutları çalıştır ve çıktılarını bana özetle:

\- `flutter --version`

\- `flutter doctor` (kısa özet; eksik/uyarı varsa saklama)

\- `flutter analyze`

\- `flutter test`

\- `git status` (sadece mevcut değişiklikleri listele, kendin `git push` yapma.)



5\. ÇIKTI RAPORU (ZORUNLU):

Bana şu başlıklarla dürüst ve net bir rapor ver:

1\. Oluşturulan/güncellenen tüm dosya ve klasörler

2\. Seçilen state management ve mimari kararlar (neden?)

3\. Dokümante edilen 16 koleksiyon ve 18 ekran kontrol listesi

4\. Terminal doğrulama sonuçları (`flutter analyze`, `flutter test`, `flutter doctor` özeti — hata/uyarı varsa birebir yaz)

5\. Eksik kalan veya benim manuel yapmam gereken adımlar

6\. Bir sonraki adım önerisi

---

### Prompt #3 — Birebir Ham Metin

## üçüncü:"Bütçem" projemizin Adım 3 aşamasına geçiyoruz.

Önceki adımlardaki `docs/01-project-overview.md` ... `docs/06-authentication-authorization.md`, `firestore.rules` ve `lib/core/` yapısına birebir sadık kal.



DURUM BİLGİSİ:

\- Gerçek `android/app/google-services.json` dosyası yerleştirildi (Firebase Project ID: `butcem-94512`, paket adı: `com.emrekarademir.butcem`, ücretsiz Spark plan, Auth Email/Password ve Firestore Database oluşturuldu).

\- Android Gradle dosyaları Kotlin DSL (`.kts`) kullanmaktadır.



KESİN KURALLAR (DÜRÜSTLÜK VE KALİTE):

1\. Sahte/dummy `firebase\_options.dart` OLUŞTURMA. Android tarafında `google-services.json` ile native `Firebase.initializeApp()` kullan (başlatma hatası olursa dürüstçe hata ekranında göster).

2\. Mock login veya sahte kullanıcı verisiyle "giriş yapıldı" gibi davranma; tüm giriş/kayıt/çıkış/şifre sıfırlama işlemleri gerçek `FirebaseAuth` ve `Cloud Firestore` ile çalışacak.

3\. Parasal alanların tamamı `int` (`amountMinor`, `balanceMinor`, vb.) olacak, `double` kullanma.

4\. `docs/modules/authentication.md` ve `docs/prompts/03-firebase-models-and-auth.md` dosyalarını eksiksiz oluştur.



YAPILACAKLAR:



1\. Android Firebase Gradle Entegrasyonu (`.kts` uyumlu):

\- `android/app/google-services.json` içindeki `package\_name` ile `android/app/build.gradle.kts` içindeki `applicationId` değerinin `com.emrekarademir.butcem` olduğunu doğrula.

\- `android/settings.gradle.kts` (veya `android/build.gradle.kts`) ve `android/app/build.gradle.kts` dosyalarına `com.google.gms.google-services` eklentisini Flutter 3.29 / Kotlin DSL uyumlu şekilde ekle.

\- `minSdk` değerinin Firebase paketleriyle uyumlu (en az `23`) olduğundan emin ol.

\- `lib/main.dart` dosyasını gerçek `Firebase.initializeApp()` ile çalışacak şekilde güncelle; hata durumunda `ErrorView` benzeri anlaşılır ekran göster.



2\. 16 Veri Modeli (`lib/models/`):

`docs/04-database-design.md` ile birebir uyumlu, `Equatable`, `toMap()`, `fromMap(Map<String, dynamic> map, String id)` ve `copyWith()` içeren 16 model dosyası + `lib/models/models.dart` barrel dosyası oluştur:

1\. `user\_model.dart`

2\. `role\_model.dart`

3\. `household\_model.dart`

4\. `household\_member\_model.dart`

5\. `account\_model.dart`

6\. `category\_model.dart`

7\. `transaction\_model.dart`

8\. `budget\_model.dart`

9\. `recurring\_rule\_model.dart`

10\. `bill\_model.dart`

11\. `savings\_goal\_model.dart`

12\. `goal\_contribution\_model.dart`

13\. `expense\_approval\_model.dart`

14\. `notification\_model.dart`

15\. `audit\_log\_model.dart`

16\. `app\_settings\_model.dart`

(Timestamp <-> DateTime dönüşümleri güvenli ve null-safe olmalı; bilinmeyen enum değerleri için güvenli fallback içermeli.)



3\. Auth Servis, Repository ve Riverpod Provider Katmanı:

\- `lib/services/auth\_service.dart`: Gerçek `FirebaseAuth` (signInWithEmailAndPassword, createUserWithEmailAndPassword, signOut, sendPasswordResetEmail, authStateChanges).

\- `lib/services/firestore\_service.dart`: `FirebaseFirestore` erişim katmanı.

\- `lib/repositories/auth\_repository.dart`:

&#x20; - Kayıt (Register) sırasında `FirebaseAuth` hesabı açıldıktan sonra `WriteBatch` ile atomik olarak:

&#x20;   - `users/{uid}` (`globalRole: 'user'`)

&#x20;   - `app\_settings/{uid}` (varsayılan `TRY`, açık tema)

&#x20;   - `households/{autoId}` (kullanıcının kişisel bütçe alanı, `ownerId: uid`)

&#x20;   - `household\_members/{householdId}\_{uid}` (`role: 'owner'`, `status: 'active'`)

&#x20;   - `audit\_logs/{autoId}` (kayıt ve bütçe alanı oluşturma olayı)

&#x20;   oluşturulmalı.

&#x20;   (DİKKAT: `household\_members` doküman ID formatı `firestore.rules` içindeki lookup mantığıyla BİREBİR uyuşmalı; uyuşmazlık varsa `firestore.rules` ile birlikte düzelt ve raporda belirt!)

\- `lib/providers/auth\_providers.dart`: `authStateProvider`, `currentUserProfileProvider`, `userMembershipsProvider`, `activeHouseholdIdProvider`, `activeMembershipRoleProvider` ve `authControllerProvider` (`AsyncValue`).



4\. İlk 3 Gerçek Ekran (Modül 1: Authentication — 19 ekranın 1-3'ü) + Route Guard:

\- `lib/screens/auth/login\_screen.dart`

\- `lib/screens/auth/register\_screen.dart`

\- `lib/screens/auth/forgot\_password\_screen.dart`

\- Tüm ekranlar: Material 3 uyumlu, responsive (`ResponsiveScaffold` / `ConstrainedBox`), gerçek validasyonlu (`Validators`), `Loading` / `Error` durumlu, Türkçe kullanıcı dostu mesajlı.

\- `lib/core/routing/app\_router.dart`: Oturum durumuna göre otomatik yönlendirme (`authStateChanges` dinleyen guard). Giriş yapmış kullanıcıyı şimdilik temiz bir "Modül 1 Ana Kabuğu" ekranına (`home\_shell\_placeholder` gibi) yönlendir; bu ekranda gerçek `email`, `activeHouseholdId`, `activeRole` ve \*\*Çıkış Yap\*\* butonu yer alsın (henüz Dashboard yazılmadığını dürüstçe göstersin).



5\. PDD Dokümantasyonu:

\- `docs/modules/authentication.md`: Modülün amacı, veri modelleri, iş kuralları, güvenlik gereksinimleri, hata yönetimi ve test senaryoları.

\- `docs/prompts/03-firebase-models-and-auth.md`: Bu prompt ve uygulama özeti.



6\. Gerçek Testler (`test/`):

\- `test/models/models\_serialization\_test.dart`: Önemli modeller için (`UserModel`, `HouseholdModel`, `HouseholdMemberModel`, `AccountModel`, `TransactionModel`, `BudgetModel`, `ExpenseApprovalModel`, `SavingsGoalModel`, `AuditLogModel` dahil en az 10 model) `toMap()` / `fromMap()` round-trip, `int` tutar kontrolü ve eksik/varsayılan alan testleri.

\- `test/screens/auth\_screens\_test.dart`: `LoginScreen` ve `RegisterScreen` için validasyon ve hata durumu widget testleri (`ProviderScope(overrides: ...)` ile).



7\. Doğrulama:

Terminalde çalıştır:

\- `flutter pub get`

\- `flutter analyze`

\- `flutter test`

\- `git status`

(Android Studio'da çalıştıracağımız için şu an `flutter build apk` çalıştırmayıp sadece analiz/test yapabilirsin, veya Gradle syntax hatası olmadığından emin olmak için dosya değişikliklerini dikkatle kontrol et.)



8\. ÇIKTI RAPORU (ZORUNLU):

1\. Oluşturulan/güncellenen tüm dosyalar

2\. Android `.kts` + `google-services.json` entegrasyon özeti (`applicationId` ve `minSdk` doğrulaması)

3\. `household\_members` doküman ID formatının `firestore.rules` ile birebir uyumlu olup olmadığı (değişiklik yaptıysan açıkla)

4\. Terminal doğrulama sonuçları (`flutter analyze`, `flutter test` — geçen/kalan toplam test sayısı)

5\. Eksik kalan / bir sonraki adımda manuel yapılacak şeyler (ör. `firestore.rules`'ı Firebase Console → Rules sekmesine yayınlama!)

---

### Prompt #4 — Birebir Ham Metin

## dördüncü:Android Studio'da uygulamayı çalıştırdığımda şu Gradle hatasını aldım:



Build file 'C:\\Users\\hp\\AppData\\Local\\Pub\\Cache\\hosted\\pub.dev\\firebase\_auth-7.0.1\\android\\build.gradle' line: 84

Could not find method compilerOptions() for arguments \[...] on extension 'kotlin' of type org.jetbrains.kotlin.gradle.dsl.KotlinAndroidProjectExtension.



Bu hatayı kalıcı ve temiz bir şekilde çöz:

1\. `android/settings.gradle.kts`, `android/gradle/wrapper/gradle-wrapper.properties` ve `android/app/build.gradle.kts` içindeki Kotlin / AGP / Gradle sürümlerini kontrol et.

2\. En temiz çözümü uygula (önce `firebase\_core`, `firebase\_auth`, `cloud\_firestore` sürümlerinin istediği Kotlin 2.0/2.1+ uyumluluğunu kontrol et; gerekiyorsa `android/settings.gradle.kts` içinde Kotlin sürümünü yükselt, Flutter 3.29.1 / Gradle ile uyumsuzluk çıkarıyorsa o zaman Firebase paketlerini Flutter 3.29.1 ile tam uyumlu kararlı sürümlere sabitle).

3\. `pubspec.yaml` veya Android dosyalarında yaptığın değişikliği `docs/prompts/03-firebase-models-and-auth.md` içine "Düzeltme Notu" olarak ekle.

4\. Düzeltmenin gerçekten çalıştığını kanıtlamak için `flutter pub get`, `flutter analyze`, `flutter test` VE \*\*`flutter build apk --debug`\*\* çalıştır. (Derleme başarısız olursa hatayı saklamadan birebir raporla.)

---

### Prompt #5 — Birebir Ham Metin

## beşinci:Önceki adımda Gradle/Kotlin hatasını (`compilerOptions()` in `firebase\_auth-7.0.1/android/build.gradle`) düzeltirken süren dolduğu için işlem yarıda kaldı. Mevcut dosyaların yarım/bozuk düzenlenmiş olma ihtimali var.



KESİN KURAL: Hiçbir dosyanın üzerine körlemesine yazma! Önce incele, sonra tek ve temiz bir düzeltme uygula.



ADIM 1 — MEVCUT DURUMU İNCELE:

\- `git status` ve `git diff` çalıştırarak önceki denemeden kalan tüm değişiklikleri listele.

\- Şu dosyaları oku:

&#x20; - `android/settings.gradle.kts`

&#x20; - `android/gradle/wrapper/gradle-wrapper.properties`

&#x20; - `android/app/build.gradle.kts`

&#x20; - `pubspec.yaml`

\- Hatalı, tekrarlı veya yarım kalmış bir satır varsa tespit et.



ADIM 2 — TEMİZ VE KALICI DÜZELTME:

Hata şuydu:

`Build file '...firebase\_auth-7.0.1\\android\\build.gradle' line: 84 -> Could not find method compilerOptions() on extension 'kotlin' of type org.jetbrains.kotlin.gradle.dsl.KotlinAndroidProjectExtension.`



\- Yarım kalmış veya bozuk düzenleme varsa temizle.

\- `android/settings.gradle.kts` içindeki Kotlin / AGP / Gradle sürümlerini `firebase\_auth-7.0.1`, `firebase\_core`, `cloud\_firestore` ve Flutter 3.29.1 ile uyumlu olacak şekilde tek ve tutarlı bir çözüme bağla (Kotlin 2.1.0+ yükseltmesi Flutter 3.29.1 / Gradle ile sorunsuz çalışıyorsa onu kullan; uyumsuzluk çıkarıyorsa Firebase paketlerini Flutter 3.29.1 ile tam uyumlu kararlı sürümlere sabitle).

\- `android/app/google-services.json`, `applicationId = "com.emrekarademir.butcem"` ve `minSdk >= 23` ayarlarını bozma.

\- `docs/prompts/03-firebase-models-and-auth.md` dosyasına ne bulduğunu ve neyi düzelttiğini kısa bir "Düzeltme Notu" olarak ekle (zaten eklendiyse tekrar ekleme, güncelle).



ADIM 3 — DOĞRULAMA (KANITLI):

Sırayla çalıştır:

1\. `flutter pub get`

2\. `flutter analyze`

3\. `flutter test`

4\. `flutter build apk --debug`

(Eğer herhangi bir komut hata verirse veya takılırsa saklama; tam hata çıktısını birebir raporla.)



ADIM 4 — DÜRÜST ÇIKTI RAPORU:

1\. `git diff` incelemesinde yarıda kalan neler buldun?

2\. Hangi kesin çözümü uyguladın (değişen dosyalar ve exact sürüm numaraları)?

3\. `flutter pub get`, `flutter analyze`, `flutter test` ve `flutter build apk --debug` sonuçları (geçen/kalan test sayıları, APK oluştu mu?).

4\. Kalan risk veya benim Android Studio'da yapmam gereken bir şey var mı?

---

### Prompt #6 — Birebir Ham Metin

## altıncı:Canlı emülatör testinde `test@butcem.com` ile kayıt oldum. Firebase Auth oturumu açıldı AMA ana kabuk ekranında şunlar göründü:

\- Ad Soyad: -

\- Aktif Çalışma Alanı (householdId): Henüz yok

\- Aktif Rol: -



Bunu sessizce geçiştirme; gerçek kök nedeni bul ve düzelt:



1\. `firestore.rules` ile `lib/repositories/auth\_repository.dart` içindeki `register()` `WriteBatch` akışını satır satır karşılaştır:

&#x20;  - Aynı `WriteBatch` içinde `households/{id}`, `household\_members/{householdId}\_{uid}` ve `audit\_logs/{id}` oluşturulurken, güvenlik kurallarında `get()` yerine `getAfter()` kullanılması gereken yerleri kontrol et ve düzelt!

&#x20;  - `household\_members` ve `audit\_logs` `allow create` kuralları, aynı batch'te yeni oluşturulan `households` ve `household\_members` dokümanlarını görebilmeli.

&#x20;  - Ayrıca `auth\_providers.dart` ve `home\_shell\_placeholder\_screen.dart` içinde `currentUserProfileProvider` / `userMembershipsProvider` hata verdiğinde (`AsyncError`) sessizce `-` göstermek yerine hatayı açıkça ekrana yazdır.

2\. `register()` içinde `WriteBatch` başarısız olursa kullanıcıyı "Auth açık ama Firestore dokümanı yok" şeklinde yarım bırakma: temiz hata fırlat (veya mevcut Auth oturumunda eksik kurulum varsa kurtarma/retry mekanizması ekle).

3\. `firestore.rules` içinde herhangi bir değişiklik yaptıysan, Firebase Console → Rules sekmesine tekrar yapıştırıp Publish etmem gerektiğini raporda açıkça söyle ve değişen kural satırlarını özetle.

4\. `docs/prompts/03-firebase-models-and-auth.md` dosyasına bu canlı test bulgusunu ve düzeltmeyi ekle.

5\. `flutter analyze` ve `flutter test` çalıştır; bana dürüst kök neden + yapılan değişiklik + test raporu ver.

---
