# Prompt 03 - Android Firebase Entegrasyonu, 16 Veri Modeli ve Modül 1 (Auth)

## Uygulanan Prompt Özeti
- **Hedef:** Gerçek `android/app/google-services.json` dosyasıyla Android Kotlin DSL (`.kts`) Firebase entegrasyonunu tamamlamak, 16 Firestore veri modelini oluşturmak, `AuthService` / `FirestoreService` / `AuthRepository` / `auth_providers.dart` katmanlarını ve ilk 3 Auth ekranını (`Login`, `Register`, `ForgotPassword`) route guard ile birlikte hayata geçirmek.
- **Dürüstlük Kuralı:** Sahte `firebase_options.dart` veya mock login kullanılmadı; parasal alanların tamamı `int` olarak modellendi.

---

## Uygulanan Değişiklikler Özeti

1. **Android Gradle & `firestore.rules`:**
   - `android/settings.gradle.kts` ve `android/app/build.gradle.kts` dosyalarına `com.google.gms.google-services` (4.4.2) eklendi; `applicationId` (`com.emrekarademir.butcem`) doğrulandı ve `minSdk` en az `23` (`maxOf(flutter.minSdkVersion, 23)`) olarak ayarlandı.
   - `firestore.rules` içindeki `household_members` create kuralına `memberId == request.resource.data.householdId + '_' + request.resource.data.userId` doğrulaması eklenerek istemci ID formatı ile tam uyum sağlandı.
2. **16 Veri Modeli (`lib/models/`):**
   - `firestore_converters.dart` + 16 model dosyası + `models.dart` barrel dosyası oluşturuldu (`Equatable`, `toMap()`, `fromMap()`, `copyWith()`, null-safe `Timestamp` dönüşümü, enum fallback).
3. **Servis, Repository ve Provider Katmanı:**
   - `lib/services/auth_service.dart`, `lib/services/firestore_service.dart`, `lib/repositories/auth_repository.dart`, `lib/providers/auth_providers.dart` oluşturuldu.
4. **Auth Ekranları ve Router Guard:**
   - `login_screen.dart`, `register_screen.dart`, `forgot_password_screen.dart`, `home_shell_placeholder_screen.dart` oluşturuldu.
   - `app_router.dart` ve `main.dart` gerçek `Firebase.initializeApp()` ve `authStateProvider` yönlendirmesiyle güncellendi.
5. **Dokümantasyon ve Testler:**
   - `docs/modules/authentication.md` oluşturuldu.
   - `test/models/models_serialization_test.dart`, `test/screens/auth_screens_test.dart` ve `test/widget_test.dart` eklendi/güncellendi.

---

## Düzeltme Notu (Android Gradle / Kotlin & Firebase SDK Uyumluluğu)
- **Sorun 1:** Android Studio'da derleme sırasında `firebase_auth-7.0.1` eklentisinin `kotlin { compilerOptions { ... } }` bloğunun Kotlin `1.8.22` ile uyumsuz olduğu (`Could not find method compilerOptions()`) görüldü.
- **Sorun 2:** `android/settings.gradle.kts` içinde Kotlin `2.1.0` yükseltmesi ve `minSdk 24` sonrasında `firebase_auth-7.0.1`'in getirdiği `firebase-auth-25.0.0` bağımlılığının Kotlin `2.4.0` metadata'sıyla derlendiği (`expected version is 2.1.0`) tespit edildi.
- **Kalıcı Çözüm:**
  1. `pubspec.yaml` içinde Firebase paketleri Flutter 3.29.1 ve Gradle 8.10.2 / AGP 8.7.0 ile tam uyumlu kararlı sürümlere sabitlendi: `firebase_core: ^3.12.1` (`3.15.2`), `firebase_auth: ^5.5.1` (`5.7.0`), `cloud_firestore: ^5.6.5` (`5.6.12`).
  2. `android/settings.gradle.kts` içinde `org.jetbrains.kotlin.android` sürümü `"2.1.0"`, `android/app/build.gradle.kts` içinde `minSdk = maxOf(flutter.minSdkVersion, 24)` ve `ndkVersion = flutter.ndkVersion` olarak doğrulandı.

---

## Canlı Emülatör Testi Bulgusu ve Düzeltmesi (`WriteBatch` vs `firestore.rules`)
- **Bulgu:** Emülatörde `test@butcem.com` ile kayıt olunduğunda Firebase Auth hesabı açıldı; ancak ana kabuk ekranında `Ad Soyad: -`, `Aktif Çalışma Alanı: Henüz yok`, `Aktif Rol: -` göründü.
- **Kök Neden:** `AuthRepository.register()` aynı `WriteBatch` içinde `users`, `app_settings`, `households`, `household_members` ve `audit_logs` dokümanlarını oluştururken, `firestore.rules` içindeki `audit_logs` `allow create` kuralı `canWriteMemberContent()` (`exists()` / `get()`) çağırıyordu. `exists()`/`get()` batch öncesi durumu okuduğu için yeni oluşturulan `household_members` dokümanını göremedi ve `permission-denied` ile tüm `WriteBatch` geri alındı; ancak Auth oturumu açık kaldığı için router kullanıcıyı kabuk ekranına yönlendirdi.
- **Düzeltme:**
  1. `firestore.rules` içinde `isHouseholdMemberAfter()` ve `canWriteMemberContentAfter()` (`existsAfter()` / `getAfter()`) yardımcıları eklendi ve `audit_logs` `allow create` kuralı `canWriteMemberContentAfter` kullanacak şekilde güncellendi; `household_members` `allow create` kuralına `existsAfter(...)` koruması eklendi.
  2. `AuthRepository.ensureUserSetupCompleted()` ve `AuthController.completeMissingSetup()` kurtarma akışı eklendi.
  3. `HomeShellPlaceholderScreen` üzerinde `profileAsync` ve `membershipsAsync` hataları `ErrorView` ile açıkça gösterilir hale getirildi ve eksik kurulum durumunda **"Kurulumu Tamamla"** butonu eklendi.
