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



## dördüncü:Android Studio'da uygulamayı çalıştırdığımda şu Gradle hatasını aldım:



Build file 'C:\\Users\\hp\\AppData\\Local\\Pub\\Cache\\hosted\\pub.dev\\firebase\_auth-7.0.1\\android\\build.gradle' line: 84

Could not find method compilerOptions() for arguments \[...] on extension 'kotlin' of type org.jetbrains.kotlin.gradle.dsl.KotlinAndroidProjectExtension.



Bu hatayı kalıcı ve temiz bir şekilde çöz:

1\. `android/settings.gradle.kts`, `android/gradle/wrapper/gradle-wrapper.properties` ve `android/app/build.gradle.kts` içindeki Kotlin / AGP / Gradle sürümlerini kontrol et.

2\. En temiz çözümü uygula (önce `firebase\_core`, `firebase\_auth`, `cloud\_firestore` sürümlerinin istediği Kotlin 2.0/2.1+ uyumluluğunu kontrol et; gerekiyorsa `android/settings.gradle.kts` içinde Kotlin sürümünü yükselt, Flutter 3.29.1 / Gradle ile uyumsuzluk çıkarıyorsa o zaman Firebase paketlerini Flutter 3.29.1 ile tam uyumlu kararlı sürümlere sabitle).

3\. `pubspec.yaml` veya Android dosyalarında yaptığın değişikliği `docs/prompts/03-firebase-models-and-auth.md` içine "Düzeltme Notu" olarak ekle.

4\. Düzeltmenin gerçekten çalıştığını kanıtlamak için `flutter pub get`, `flutter analyze`, `flutter test` VE \*\*`flutter build apk --debug`\*\* çalıştır. (Derleme başarısız olursa hatayı saklamadan birebir raporla.)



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



## onuncu:Bu proje için bana yüzde yüz acımasız ve dürüst bir DENETİM (AUDIT) raporu ver. Hiçbir kodu değiştirme, sadece diskteki gerçek dosyaları inceleyip raporla. Beni övme, eksikleri ve tutarsızlıkları özellikle yakala.



Şu başlıklarla kontrol et:

1\. \*\*16 Koleksiyon Gerçek Kullanım Kontrolü:\*\* `lib/repositories/` ve `lib/services/` içinde gerçekten okuma/yazma yapılan koleksiyonları tek tek doğrula. İçi boş, kullanılmayan veya sadece model dosyası olup çağrılmayan koleksiyon var mı?

2\. \*\*19 Ekran Gerçeklik Kontrolü:\*\* `lib/screens/` altındaki 19 ekranın her birinde gerçekten Firestore bağlantısı, `Loading / Error / Empty State` ve responsive yapı var mı? Yarım kalmış placeholder, TODO veya ölü buton var mı?

3\. \*\*Auth \& Security Rules Açıkları:\*\* `firestore.rules` dosyasını incele.

&#x20;  - `allow read, write: if true;` var mı?

&#x20;  - `viewer` herhangi bir yere yazabilir mi?

&#x20;  - `member` yetkisiz olarak onay, rol değiştirme veya bakiye manipülasyonu yapabilir mi? (Spark plan sınırı dahil gerçekçi açıkları dürüstçe yaz.)

&#x20;  - `users` `allow list` kuralının riski nedir?

4\. \*\*PDD Doküman ↔ Gerçek Kod Tutarlılığı:\*\* `docs/01`–`06`, `docs/modules/` ve `docs/prompts/` dosyaları gerçek kodla uyuşuyor mu? (Örn. `pubspec.yaml` içindeki Firebase sürümleri, Kotlin 2.1.0, `getAfter()` kuralı, 18 vs 19 ekran sayısı, `docs/modules/` içindeki eksikler.)

5\. \*\*Test Kalitesi:\*\* `flutter test` ile geçen 59 test gerçekten anlamlı iş kuralı/widget testi mi, yoksa yüzeysel mi? Hiç test edilmemiş kritik alanlar hangileri (örn. `firestore.rules` emulator testleri)?

6\. \*\*Tek Cümlelik Dürüst Karar:\*\* Bu proje şu haliyle ödev duyurusundaki tüm maddeleri hakkıyla karşılıyor mu? Teslimden önce mutlaka düzeltmemiz gereken en önemli 3 şey nedir?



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



## onüç:Güncel `firestore.rules` dosyasını Firebase Console'a Publish etmeme rağmen `test@butcem.com` (`owner`) ile yeni masraf eklerken hâlâ "Bu işlem için yetkiniz bulunmuyor" (`permission-denied`) hatası alıyorum.



Tahmin yürütme; kesin olarak yakala:

1\. `firestore.rules` dosyasındaki \*\*`transactions` `allow create`\*\*, \*\*`accounts` `allow update`\*\*, \*\*`budgets` `allow update`\*\*, \*\*`audit\_logs` `allow create`\*\* ve \*\*`notifications` `allow create`\*\* kurallarının TAMAMINI `TransactionRepository.createTransaction()` içindeki her bir `transaction.set/update` alanıyla tek tek karşılaştır (özellikle `affectedKeys()`, `isOwnerOrAdmin`, `get()`/`exists()` toplam çağrı sayısı <= 10 ve eksik/null alanlar).

2\. `lib/repositories/transaction\_repository.dart` içinde `FirebaseException` yakalanırken sadece debug modda (`kDebugMode`) `debugPrint('TX ERROR \[${e.code}] ${e.message}');` ekle ki bir daha hangi koleksiyon/kural reddettiyse konsolda direkt görelim.

3\. Gerçek hatayı bulursan düzelt, `flutter analyze` ve `flutter test` çalıştır; bana exact bulguyu dürüstçe raporla.



## ondört:Hiçbir tahmin yürütme ve `firestore.rules` değiştirme.

`lib/repositories/transaction\_repository.dart` içindeki `createTransaction()` metoduna (sadece `kDebugMode` için) her bir yazma adımını numaralandıran (`STEP 1 accounts`, `STEP 2 transactions`, `STEP 3 budgets`, `STEP 4 audit\_logs`) ve tam `FirebaseException` öncesi hangi alanların yazıldığını (`householdId`, `approvalStatus`, `affectedKeys`, `uid`) yazdıran kısa debug log ekle; AYRICA `firestore.rules` dosyasının `transactions`, `accounts`, `budgets`, `audit\_logs` ve `hasHouseholdRole` bloklarını bana burada ham olarak göster.



## onbeş:Yeni Android Studio derlemesinde (PID 3693) `TX ERROR \[permission-denied]` basıldı ama HİÇ `STEP 1–4` satırı basılmadı! Yani hata `STEP 1` öncesinde veya başka bir repository içindeki `runTransaction` çağrısında oluyor.



1\. `lib/services/firestore\_service.dart` içinde `TX ERROR` yazdırdığın catch bloğuna (sadece `kDebugMode` için) `debugPrint('TX STACK:\\n$st');` ve `TransactionRepository.createTransaction()` metodunun en başına (`STEP 0 ENTER createTransaction`) log ekle.

2\. `createTransaction()` içinde `STEP 1`'den önce yapılan tüm Firestore okuma/yazma satırlarını (`budgets` sorgusu dahil) ve `TransactionFormScreen`'in "Kaydet" butonunun hangi metodu çağırdığını bana burada ham olarak göster.

3\. Henüz `firestore.rules` değiştirme; sadece kesin kanıtı çıkaralım.



## onaltı:Kök neden %100 bulundu! `TransactionRepository` henüz var olmayan bir `budgets/{budgetId}` dokümanında `transaction.get(ref)` çağırıyor. `firestore.rules` içindeki `budgets` `allow read` kuralı `resource == null` kontrolü olmadan `resource.data.householdId` okuduğu için Firestore kuralı `permission-denied` fırlatıyor!



Yapılacaklar:

1\. `firestore.rules` içindeki `budgets` kuralında `allow read` yerine güvenli şekilde ayır:

&#x20;  - `allow get: if isSignedIn() \&\& (resource == null || isGlobalAdmin() || isHouseholdMember(resource.data.householdId));`

&#x20;  - `allow list: if isGlobalAdmin() || isHouseholdMember(resource.data.householdId);`

&#x20;  (Aynı `resource == null` riski `transaction.get()` veya `doc().get()` yapılan başka koleksiyonlarda — ör. `recurring\_rules` / `notifications` / `users` / `expense\_approvals` — var mı hızlıca kontrol et!)

2\. `STEP 0`, `STEP 0.5`, `STEP 1–4` geçici debug loglarını temizle (isteğe bağlı olarak `kDebugMode` içindeki kısa `TX ERROR` logu kalabilir).

3\. `flutter analyze` ve `flutter test` çalıştır.

4\. `docs/prompts/07-audit-fixes-and-polish.md` içine bu kesin kök nedeni ve düzeltmeyi kaydet.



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



## ondokuz:Bu görev SADECE OKUMA (read-only) denetimidir. Hiçbir dosyayı değiştirme, silme veya yeni dosya oluşturma.



Kendini bu projeyi ilk kez gören, şüpheci bir kıdemli Flutter/Firebase QA, güvenlik ve iş mantığı denetçisi olarak konumlandır. Amacın projeyi övmek değil; GERÇEK hataları, mantıksız/tutarsız davranışları, ölü butonları, çökme risklerini, kural-kod uyumsuzluklarını ve güvenlik açıklarını bulmak.



Tüm projeyi (firestore.rules, firestore.indexes.json, lib/, test/, docs/) aşağıdaki 6 başlık altında eksiksiz tara:



1\. FIRESTORE KURALLARI vs. KOD UYUMU

\- lib/repositories/ ve lib/services/ içindeki her Firestore get, list, create, update, delete, WriteBatch ve runTransaction çağrısını firestore.rules ile birebir karşılaştır.

\- Var olmayan bir dokümana yapılan get() çağrılarında `resource == null` kaynaklı permission-denied riski var mı?

\- Bir transaction veya writeBatch içinde Firestore'un get()/exists() çağrı limitine (doküman başı 10, transaction başı 20) takılabilecek akış var mı?

\- Kurallarda zorunlu tutulan bir alanın kodda eksik, farklı isimde veya farklı tipte yazıldığı bir yer var mı?

\- firestore.indexes.json ile gerçek where()/orderBy() sorguları arasında hâlâ uyumsuz veya eksik indeks var mı?



2\. FİNANSAL MANTIK, İŞ KURALLARI VE TUTARLILIK

\- Gelir, gider, transfer ekleme/düzenleme/silme işlemlerinde bakiye hesabı (int minor units), çift sayım, işaret hatası (+/-), bütçe `spentMinor` güncellemesi ve `audit\_logs` tutarlılığını kontrol et.

\- Bir hesap veya kategori silindiğinde/arşivlendiğinde ona bağlı işlemler, bütçeler, tekrarlayan kurallar veya hedefler mantıksız/bozuk bir duruma düşüyor mu?

\- Harcama onay akışında (`approvalThresholdMinor` üstü member gideri) onay/red sonrası bakiye, bütçe ve işlem kaydı çift veya eksik oluşabiliyor mu? Aynı talep iki kez onaylanabilir/reddedilebilir mi?

\- PlanningSyncService (uygulama açılışındaki tekrarlayan işlem / gecikmiş fatura / bütçe bildirimi) aynı kaydı iki kez oluşturabilir mi? `idempotencyKey` ve tarih/ay geçişi (28/29/30/31 gün) mantığı her durumda doğru mu?

\- Tasarruf hedefi katkısı ekleme/silme/güncelleme işlemlerinde `currentAmountMinor`, hedef durumu ve hesap bakiyesi tutarlı mı?

\- Aynı işlevin farklı ekranlarda farklı veya çelişkili davranmasına yol açan bir mantık hatası var mı? (Örn. para birimi/format, tarih aralığı, negatif/sıfır tutar doğrulaması, boş ad/açıklama kabulü.)



3\. TÜM EKRANLAR, BUTONLAR, MENÜLER VE FONKSİYONLAR (19 EKRAN)

\- Tüm 19 ekrandaki her buton, menü, sekme (tab), FAB, popup menu, liste kartı tıklaması, arama/filtre, switch/checkbox ve dialog/bottom-sheet aksiyonunu (onPressed/onTap/onChanged/onSubmitted) tek tek izle:

&#x20; - Boş callback `() {}`, tepki vermeyen ölü buton, "yakında" gibi yarım kalmış snackbar veya yanlış ekrana/fonksiyona yönlendirme var mı?

&#x20; - Form/dialog'larda "Kaydet / Sil / Onayla / Reddet / Ekle / Transfer Et" butonlarına art arda iki kez basıldığında (double-tap) mükerrer işlem oluşmasını engelleyen loading/disabled koruması var mı?

&#x20; - Silme veya geri alınamaz işlemlerde kullanıcıdan onay dialog'u isteniyor mu?

\- Runtime crash / kırmızı ekran risklerini ara: `firstWhere` (boş listede çökme), `!` (null assertion), kalan güvensiz DropdownButton/DropdownButtonFormField, `async` gap sonrası `mounted` kontrolü olmayan `setState`/`BuildContext`/`ScaffoldMessenger`/`Navigator`.

\- Koyu temada kontrastı düşük, okunmayan metin/ikon/spinner veya küçük telefon ekranlarında `RenderFlex overflow` / başlık taşması yapabilecek widget'ları belirt.

\- GoRouter rotalarında kırık link, yanlış redirect veya geri tuşu (back stack) tuhaflığı var mı?

\- Hane (household) değiştirme, çıkış yapma veya `leaveHousehold` sonrası eski verilerin/filtrelerin bellekte (Riverpod provider) kalma riski var mı?



4\. ÇOKLU ROL VE GÜVENLİK (admin, owner, member, viewer)

\- `viewer` rolü herhangi bir yazma/silme/güncelleme/onay butonunu UI'da görebiliyor veya tetikleyebiliyor mu?

\- `member` rolü kendisine ait olmayan veriyi değiştirebiliyor, rol yükseltebiliyor veya onay eşiğini baypas edebiliyor mu?

\- UI'da gizli olsa bile `firestore.rules` tarafında açık kalmış bir işlem var mı?

\- Yetkisiz bir kullanıcı doğrudan URL/route yazarak korumalı bir ekrana girebilir mi?



5\. DOKÜMAN (PDD) vs. GERÇEK KOD UYUMU

\- docs/01–06 ve docs/modules/ içindeki iddialarla (ekran sayısı, koleksiyon sayısı, route'lar, özellikler, bilinen sınırlar) gerçek kod arasında çelişen bir yer var mı?



6\. ÖLÜ KOD, KALINTI VE TEST BOŞLUKLARI

\- Kullanılmayan dosya/provider/metot/route, yarım kalmış TODO/FIXME, gereksiz `print`/`debugPrint` ve kritik olup testi olmayan akışları listele.



RAPOR FORMATI (dürüst, sert ve kanıtlı olsun; genel geçer övgü/yorum yazma):

\- Bulguları \*\*KRİTİK\*\*, \*\*YÜKSEK\*\*, \*\*ORTA\*\*, \*\*DÜŞÜK\*\* olarak sınıflandır.

\- Her bulgu için: \*\*Dosya yolu + satır numarası\*\*, \*\*Sorun\*\*, \*\*Nasıl tetiklenir / etkisi\*\*, \*\*Kısa çözüm önerisi\*\*.

\- Kontrol edip temiz bulduğun kritik alanları (ör. "İncelendi, sorun bulunmadı") en fazla 5–6 satırlık kısa bir listede özetle.

\- Bilinen Spark planı kısıtlarını (Cloud Functions yokluğu vb.) gerçek kod hatasıyla karıştırma; en sonda ayrı bir "Bilinen Tasarım Sınırı" maddesinde tut.

\- En sonda yalnızca `flutter analyze` ve `flutter test` çalıştırıp ham çıktısını yaz.

\- Hiçbir dosyayı düzenleme.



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



## yirmibir:Mevcut proje dizinini tara ve hiçbir dosyayı değiştirmeden bana şu 4 maddelik kısa teknik envanter raporunu çıkar:



1\. Firestore Koleksiyonları: Kod içinde aktif kullanılan tüm Firestore koleksiyonlarının tam listesini ve toplam sayısını yaz.

2\. Ekranlar (Screens): `lib/` altında yer alan tüm ekran (Screen/Page) dosyalarının tam listesini ve toplam sayısını yaz.

3\. Rol \& Yetki Yapısı: Kodda ve `firestore.rules` dosyasında tanımlı rolleri (`owner`, `member`, `viewer` vb.) ve her rolün tam olarak hangi işlemleri yapabildiğini/yapamadığını özetle.

4\. PDD Dokümanları: Proje kök dizininde `docs/` (veya benzeri) klasörü altında şu an hangi `.md` veya `.txt` dokümanları mevcut, listele.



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



## yirmidört:Kod mimarisine, mevcut 16 koleksiyona, 20 ekrana ve geçen 73 teste dokunmadan; projenin PDD dokümantasyonunu ve sunum hazırlığını tamamlamak için şu 3 doküman güncellemesini yap:



1\. Gereksinim İzlenebilirlik Matrisi (`docs/12-requirement-traceability.md`):

&#x20;  - PDD standardı gereği projedeki tüm fonksiyonel (FR-001 – FR-020) ve fonksiyonel olmayan (NFR-001 – NFR-010) gereksinimleri; ilgili Modül, Ekran (`lib/screens/`), Firestore Koleksiyonu, Güvenlik Kuralı (`firestore.rules`) ve Test Dosyası (`test/`) ile eşleştiren kapsamlı bir izlenebilirlik tablosu oluştur.



2\. Kapsam Sınırları ve 4 Rol Yetki Matrisi Güncellemesi (`docs/01-project-overview.md` \& `docs/06-authentication-authorization.md`):

&#x20;  - `docs/01-project-overview.md` içine net bir "Sistem Kapsamı (Dahil / Hariç)" tablosu ekle (gerçek banka API bağlantısı veya otomatik para çekme olmadığının, manuel ve çok kullanıcılı ortak bütçe/onay mekanizmasına dayandığının açıkça belirtilmesi).

&#x20;  - `docs/06-authentication-authorization.md` ve `docs/prompts/13-final-pdd-traceability-and-delivery.md` dosyalarında 4 rolün (`admin`, `owner`, `member`, `viewer`) güncel yetki matrisini ve `cancelled` talep iptal kuralını son haliyle doğrula.



3\. Proje Kök `README.md` Sunum ve Kurulum Rehberi:

&#x20;  - `README.md` dosyasını; Proje Özeti, Teknolojik Altyapı (Flutter + Firebase Auth \& Firestore), 16 Koleksiyon Özeti, 20 Ekran Listesi, 4 Katmanlı Rol Yapısı (`admin`, `owner`, `member`, `viewer`), PDD Dokümantasyon Haritası (`docs/`) ve Kurulum/Test (`flutter test`, `firebase deploy --only firestore:rules`) komutlarını içerecek şekilde temiz ve sunuma hazır hale getir.



## yirmibeş:**# BÜTCEM – Bağımsız Teknik Denetim ve Düzeltme Hazırlığı**



**Mevcut Bütçem Flutter + Firebase projesini sıfırdan oluşturma veya yeniden yazma.**



**Öncelikle mevcut projenin tamamını incele. Özellikle gönderdiğim proje denetim raporundaki bulguları gerçek kaynak koduyla karşılaştır.**



**İlk aşamada kesinlikle kod değiştirme.**



**Şu alanları ayrı ayrı denetle:**



**1. Firestore Security Rules ve dört rolün gerçek yetkileri.**

**2. Owner, member, viewer ve global admin ayrımı.**

**3. Kullanıcı ve çalışma alanı üyelik ilişkileri.**

**4. Finansal hesaplama ve bakiye bütünlüğü.**

**5. Gelir, gider ve transfer işlemleri.**

**6. Harcama onay, ret ve iptal mekanizması.**

**7. Fatura ödeme ve tekrarlayan işlemler.**

**8. Birikim hedefleri ve katkılar.**

**9. Bildirim ve denetim kayıtları.**

**10. Veri modelleri, ilişkiler ve CRUD işlemleri.**

**11. Ekranlar, navigasyon ve hata yönetimi.**

**12. Mevcut testlerin gerçekten neyi doğruladığı.**

**13. PDD dokümanları ile gerçek kod arasındaki farklılıklar.**



**Her bulgu için şu bilgileri raporla:**



**- İlgili dosya ve kod bölümü.**

**- Problemin tam olarak ne olduğu.**

**- Gerçekten hata mı, yoksa yalnızca iyileştirme önerisi mi olduğu.**

**- Hangi senaryoda sorun oluşturduğu.**

**- Diğer modüllere etkisi.**

**- Çözüm yöntemi.**

**- Gerekli test senaryoları.**



**Daha önce tespit edilen sorunları çözülmüş kabul etme. Gerçek kod üzerinden doğrula.**



**Mevcut mimariyi, klasör yapısını, koleksiyonları ve çalışan özellikleri koru. Gereksiz yeniden yazım yapma.**



**Bu ilk aşamanın sonunda yalnızca doğrulanmış bulguları, eksik kalan konuları ve uygulanması gereken düzeltme sırasını raporla. Kod değişikliğine başlama.**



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



## **otuziki:Mevcut Bütçem projesinde kodlarda hiçbir değişiklik yapmadan, proje kök dizininde `.dart\_tool`, `build`, `.git` ve `android/app/.cxx` klasörlerini dışarıda bırakarak proje üst dizininde temiz bir `..\\butcem\_teslim.zip` teslim arşivi oluştur ve oluşturulan dosyanın tam yolunu ile boyutunu (MB) raporla.**



## **otuzüç:Mevcut Bütçem projesinde (16 koleksiyon, 20 ekran, 82 test) mimariyi bozmadan sadece şu 2 küçük son cilayı yap:**



**1. `firestore.rules` içinde `bills` `allow update` kuralındaki `member` ödeme geçişine (`status == 'paid'`) bağlı işlemin `accountId == request.resource.data.accountId` ve `approvalStatus == 'approved'` olmasını da ekle.**

**2. Ardından kodlarda başka değişiklik yapmadan proje kök dizininde `.dart\_tool`, `build`, `.git`, `android/.gradle`, `android/app/.cxx`, `windows/flutter/ephemeral` ve `linux/flutter/ephemeral` klasörlerini dışarıda bırakarak proje üst dizininde tertemiz bir `..\\butcem\_teslim.zip` oluştur.**



## **otuzdört:Mevcut Bütçem projesinde ekran görüntüleri ve debug loglarında tespit edilen şu iki hatayı düzelt:**



**1. Yeni Çalışma Alanı Oluşturma `PERMISSION\_DENIED` Hatası (`firestore.rules` \& `HouseholdRepository`):**

&#x20;  **- `HouseholdRepository.createHousehold` (ve varsa diğer çalışma alanı oluşturma/başlatma) metodunun Firestore batch içinde yazdığı tüm dokümanları (`households`, `household\_members`, `audit\_logs` vb.) ve gönderdiği `entityType` / `action` değerlerini incele.**

&#x20;  **- `firestore.rules` içinde `audit\_logs` `allow create` kuralının yeni oluşturulan bir `householdId` için başarısız olmaması için: yeni oluşturulan çalışma alanı audit kaydında `getAfter(/databases/$(database)/documents/households/$(request.resource.data.householdId)).data.ownerId == request.auth.uid` durumuna izin ver ve `createHousehold` içindeki `entityType` / `action` değerlerinin `firestore.rules` beyaz listesiyle birebir eşleşmesini sağla.**



**2. Aktif Alan Üyeleri Listesinde `userId` Yerine Kullanıcı Adı/E-postası Gösterimi (`HouseholdManagementScreen`):**

&#x20;  **- `HouseholdManagementScreen` içinde \*\*Aktif Alan Üyeleri\*\* listesinde ham `member.userId` (`eWujabCGMG...`) göstermek yerine `users/{member.userId}` dokümanından kullanıcının `displayName` (yoksa `email` veya fallback olarak kısa UID) bilgisini çekip göster (mevcut kullanıcının yanında `(Siz)` etiketi korunsun).**

&#x20;  **- `firestore.rules` içinde `users/{userId}` `allow get` kuralının oturum açmış kullanıcıların kendi çalışma alanlarındaki diğer üyelerin temel profil bilgilerini (`displayName`, `email`) okuyabilmesine izin verdiğini doğrula.**



**3. Doğrulama:**

&#x20;  **- Değişikliklerden sonra `flutter analyze` ve `flutter test` çalıştırıp tüm testlerin geçtiğini doğrula.**



## **otuzbeş:Mevcut Bütçem projesinde `ExpenseApprovalsScreen` (`lib/screens/.../expense\_approvals\_screen.dart`) ekranındaki onay kartlarında "Talep Eden:" satırında ham `requestedBy` UID'si (`iMXJ1LDVco...`) yerine kullanıcının adını (`displayName`, yoksa `email`, o da yoksa kısa UID) göster:**



**1. `activeHouseholdMembersUsersProvider` (veya talep listesindeki `requestedBy` / `decidedBy` UID'leri için `fetchUsersByIds`) kullanarak kullanıcı bilgilerini eşleştir ve "Talep Eden: <Ad Soyad veya E-posta>" şeklinde göster (mevcut kullanıcıysa yanına `(Siz)` ekle).**

**2. Aynı zamanda Firebase Console'da yeni oluşturulan `expense\_approvals` (`householdId` ASC, `requestedBy` ASC, `createdAt` DESC) bileşik indeksinin `firestore.indexes.json` dosyasında da tanımlı olduğundan emin ol.**

**3. Değişiklikten sonra `flutter analyze` ve `flutter test` çalıştırıp tüm testlerin geçtiğini doğrula.**



## **otuzaltı:`household\_management\_screen.dart` içindeki \*\*Aktif Alan Üyeleri\*\* kartında sağdaki rol seçici dropdown (`Üye (member)`) ve üye çıkarma butonu orta sütunu fazla daralttığı için kullanıcı adı ve e-posta harf harf alt satıra kırılıyor:**



**1. Üye kartı düzenini iyileştir: üst satırda avatar + kullanıcı adı (`maxLines: 1, overflow: TextOverflow.ellipsis`) ve alt satırda rol + e-posta yer alsın; başka bir üye için sağdaki rol dropdown ve çıkarma aksiyonu metni sıkıştırmayacak şekilde kompakt veya alt satırda dengeli konumlandırılsın.**

**2. Ardından `flutter analyze` ve `flutter test` çalıştırıp tüm testlerin geçtiğini doğrula.**



## **otuzyedi:Mevcut Bütçem projesinde YALNIZCA Admin Paneli (`Sistem \& Rol Yönetimi` ekranı dosyası) üzerinde aşağıdaki 3 kozmetik yerleşim iyileştirmesini yap; `firestore.rules`, veritabanı sorguları, provider'lar veya diğer hiçbir ekrana kesinlikle dokunma:**



**1. Üstteki `TabBar` sekme başlığını `"Rol Tanımları \& Metadata Kataloğu"` yerine `"Rol Kataloğu"` yap (böylece `"Denetim Kayıtları"` ve `"Rol Kataloğu"` başlıkları soldan/sağdan kırpılmadan ekrana tam sığsın).**

**2. Rol kartlarında (`Sistem Yöneticisi`, `Alan Sahibi`, `Aktif Üye`, `İzleyici`) üst satırda rol adı + sağda `P:100` etiketi ve düzenleme kalem ikonu yer alsın; rol açıklaması ve `İzinler:` metni ise sağdaki rozetlere sıkışmadan kartın tam genişliğinde alt satırda aksın.**

**3. Sağ alttaki `Varsayılanları Yükle` FAB butonunun en alttaki kartın yazılarını örtmemesi için `Rol Kataloğu` listesinin altına `padding: EdgeInsets.only(bottom: 88)` boşluğu ekle.**



**Değişiklikten sonra `flutter analyze` ve `flutter test` çalıştırıp tüm testlerin geçtiğini doğrula.**



## **otuzsekiz:YALNIZCA `lib/features/admin/presentation/admin\_audit\_screen.dart` (veya `Sistem \& Rol Yönetimi` ekranının bulunduğu tek dosya) üzerinde aşağıdaki 2 görsel düzenlemeyi yap. Diğer hiçbir dosyaya, provider'a, veritabanı sorgusuna veya `firestore.rules` kurallarına KESİNLİKLE dokunma:**



**1. \*\*Üst Sekme (`TabBar`) Yerleşimi:\*\* Mevcut 3 sekmenin (`Denetim Kayıtları`, `Rol Kataloğu`, `Çalışma Alanları`) ekranda kırpılmadan tam görünmesi için `TabBar` üzerindeki sağ/sol boşlukları (`labelPadding: EdgeInsets.symmetric(horizontal: 10)`) daralt veya sekme başlıklarını `Denetim Kayıtları`, `Rol Kataloğu`, `Alanlar` şeklinde kısaltarak 3 sekmenin de tek satırda kesilmeden görünmesini sağla.**

**2. \*\*Denetim Kayıtları Kartlarındaki Ham ID Metinleri:\*\* `Denetim Kayıtları` listesindeki kartlarda açıklama veya alt bilgide geçen uzun Firestore ID'lerini (20+ karakterlik alfanümerik UID / `householdId` dizilerini) ham haliyle basmak yerine kullanıcı dostu şekilde kısalt (`abc123...xyz9` formatında maskele veya `Alan ID: oDthTv...TdbW` şeklinde göster) ki kartlarda anlamsız uzun karakter yığınları görünmesin.**



**Değişiklikten sonra `flutter analyze` ve `flutter test` çalıştırıp tüm testlerin geçtiğini doğrula.**



## **otuzdokuz:YALNIZCA `lib/features/admin/presentation/admin\_audit\_screen.dart` dosyası üzerinde aşağıdaki 3 görsel/metin iyileştirmesini yap. Diğer HİÇBİR dosyaya, `firestore.rules` kurallarına, provider'lara veya diğer ekranlara KESİNLİKLE dokunma:**



**1. \*\*Üst Sekme Başlığı:\*\* `TabBar` üzerindeki 3 sekme başlığının hiç kesilmeden tam görünmesi için ilk sekme adını `"Denetim Kayıtları"` yerine `"Kayıtlar"` yap (`Kayıtlar`, `Rol Kataloğu`, `Alanlar`).**

**2. \*\*Denetim Kayıtlarındaki Ham ID'leri İsimlerle Değiştir:\*\* `admin\_audit\_screen.dart` içinde zaten çekilen veya mevcut koleksiyonlardan okunan kullanıcı (`users`: `displayName` / `email`) ve çalışma alanı (`households`: `name`) eşleştirme haritasını (`Map<String, String>`) kullanarak, `Denetim Kayıtları` kartlarında geçen uzun UID ve `householdId` dizilerini (`oDthTv...`, `qTpaDJ...` gibi harf yığınlarını) gerçek \*\*kullanıcı adı/e-postası\*\* ve \*\*çalışma alanı adı\*\* ile değiştir; eşleşme bulunamazsa anlamsız harf dizisi yerine `"Kullanıcı"` veya `"Çalışma Alanı"` yaz (hiçbir ham Firestore ID metni gösterme).**

**3. \*\*Alanlar Sekmesine Detay Ekle:\*\* `Alanlar` sekmesindeki her çalışma alanı kartında yalnızca `"Kişisel Bütçem"` yazması yerine; alt satırlarda \*\*Sahibi\*\* (owner'ın `displayName` veya `email` bilgisi), \*\*Tür \& Üye Sayısı\*\* (`Bireysel` / `Ortak` • `Üye: X`), \*\*Durum\*\* (`Aktif` veya `Arşivli` rozeti) ve \*\*Para Birimi\*\* (`defaultCurrency`) bilgilerini göster.**



**Değişiklikten sonra `flutter analyze` ve `flutter test` çalıştırıp yalnızca `admin\_audit\_screen.dart` dosyasının değiştiğini ve tüm testlerin geçtiğini doğrula.**



## **kırk:YALNIZCA `lib/screens/admin/admin\_audit\_screen.dart` dosyası üzerinde aşağıdaki 2 sunum iyileştirmesini yap. Diğer HİÇBİR dosyaya, `firestore.rules` kurallarına, provider'lara veya diğer ekranlara KESİNLİKLE dokunma:**



**1. \*\*Alanlar Sekmesinde Sahip E-postası:\*\* `\_HouseholdsSummaryTab` içindeki her çalışma alanı kartında `Sahibi:` satırını yalnızca `displayName` yerine `Ad Soyad (e-posta)` biçiminde (ör. `emre karademir (emre@gmail.com)`) göster ki aynı isimli "Kişisel Bütçem" alanlarının kime ait olduğu tek bakışta net görünsün.**

**2. \*\*Kayıtlar Sekmesinde Düzenli Kart Yerleşimi ve E-posta Gösterimi:\*\* `\_AuditLogsTab` içindeki denetim kaydı kartlarında:**

&#x20;  **- Özet metninde ve `actorId` alanında geçen kullanıcıları isim yerine doğrudan \*\*e-posta adresleriyle\*\* (ör. `ismail@gmail.com`) çözümle.**

&#x20;  **- Alt bilgiyi tek satırda karmaşık metin (`UPDATE • households • mf • ...`) olarak basmak yerine düzenli ve okunaklı satırlar halinde göster:**

&#x20;    **- \*\*Yapan:\*\* `<actorEmail>` (bulunamazsa `Sistem`)**

&#x20;    **- \*\*Alan:\*\* `<householdName>` • \*\*İşlem:\*\* `<CREATE / UPDATE / DELETE>` • `<Tarih Saat>`**



**Değişiklikten sonra `git status --short`, `flutter analyze` ve `flutter test` çalıştırıp yalnızca `admin\_audit\_screen.dart` dosyasının değiştiğini ve 82 testin tamamının geçtiğini doğrula.**



## kırkbir**:DUR VE HİÇBİR DOSYA OLUŞTURMA VEYA DEĞİŞTİRME.**

**Şu an diskte `prompts/` klasörü dahil tek bir dosya bile yaratmanı, düzenlemeni veya komut çalıştırmanı istemiyorum. Yalnızca mevcut sohbet bağlamını ve projedeki (`lib/`, `firestore.rules`, `test/`) mevcut dosyaları SALT OKUNUR (read-only) inceleyerek aşağıdaki Teyit Raporunu sun ve benden açık onay bekle:**



**1. \*\*Birebir Erişebildiğin Ham Promptlar:\*\* Şu anki sohbet oturumunda ve hafızanda projenin başından bugüne kadar kullanılan hangi promptların tam metnine erişebiliyorsun? (Aşama aşama listele: ilk kurulum, veritabanı/kurallar, ekranlar, rol testleri, admin paneli iyileştirmeleri vb.)**

**2. \*\*Erişemediğin / Koddan Çıkarılacak Kısımlar:\*\* Önceki sohbetlerde kaldığı için birebir metnine ulaşamadığın, ancak `lib/`, `firestore.rules` ve `test/` dosyalarını okuyarak PDD formatında yeniden yapılandıracağın modüller hangileri?**

**3. \*\*Tespit Ettiğin Gerçek Yapı \& Şüpheli Noktalar:\*\* Kod tabanını incelediğinde `prompts/` altında oluşturmayı planladığın tam dosya listesini (14 dosya) ve varsa netleştirilmesi gereken şüpheli/belirsiz noktaları sırala.**



**Ben raporu inceleyip "onaylıyorum, dosyaları oluştur" demeden kesinlikle hiçbir dosya yazma.**





