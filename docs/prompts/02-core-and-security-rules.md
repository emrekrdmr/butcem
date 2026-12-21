# Prompt 02 - Çekirdek Katman, Ortak Bileşenler ve Firestore Güvenlik Kuralları

## Uygulanan Prompt Özeti
- **Hedef:** `docs/01`–`06` dokümanlarıyla birebir uyumlu şekilde `pubspec.yaml` bağımlılıklarını eklemek, `lib/core/` çekirdek katmanını, `lib/widgets/` ortak durum bileşenlerini, 16 koleksiyonluk gerçek `firestore.rules`, `firestore.indexes.json`, `firebase.json` dosyalarını ve `test/core/` birim testlerini oluşturmak.
- **Dürüstlük Kuralı:** Sahte `firebase_options.dart` veya `google-services.json` oluşturulmadı; `lib/main.dart` içinde Firebase yapılandırması yoksa çökmeden dürüst kurulum durumu ekranı gösterilir.

---

## Uygulanan Değişiklikler Özeti

1. **`pubspec.yaml` Paketleri:**
   - `flutter_riverpod`, `go_router`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `intl`, `equatable` eklendi.
2. **`lib/core/` Çekirdek Katmanı:**
   - `lib/core/constants/app_constants.dart`: Uygulama sabitleri, 4 rol (`admin`, `owner`, `member`, `viewer`) ve 16 Firestore koleksiyon adı sabiti.
   - `lib/core/errors/app_exception.dart`: `AppException` hiyerarşisi (`AuthException`, `PermissionException`, `ValidationException`, `NetworkException`, `NotFoundException`, `TransactionException`, `ConfigurationException`, `UnknownAppException`) ve `FirebaseErrorMapper`.
   - `lib/core/utils/money_utils.dart`: `int amountMinor` <-> `₺` formatlama ve `double` yuvarlama hatası olmadan güvenli tutar ayrıştırma.
   - `lib/core/utils/validators.dart`: Türkçe e-posta, şifre, zorunlu alan, pozitif tutar, dönem ve transfer hedef hesap validatörleri.
   - `lib/core/theme/app_theme.dart`: Material 3 açık/koyu tema ve semantik finans renkleri.
   - `lib/core/routing/app_router.dart`: `go_router` rota sabitleri ve dürüst kurulum durumu başlangıç rotası.
3. **`lib/widgets/` ve `lib/main.dart`:**
   - `loading_view.dart`, `error_view.dart`, `empty_state_view.dart`, `responsive_scaffold.dart` oluşturuldu.
   - `lib/main.dart` `ProviderScope` ve güvenli Firebase başlatma kontrolüyle güncellendi.
4. **Firebase Güvenlik Kuralları ve İndeksler:**
   - `firestore.rules`: 16 koleksiyonun tamamı için `rules_version = '2'` ile kimlik ve `household_members` rol tabanlı güvenlik kuralları (`audit_logs` append-only, `viewer` salt okunur, `allow read, write: if true` yok).
   - `firestore.indexes.json`: `docs/04-database-design.md` içindeki tüm bileşik indeksler tanımlandı.
   - `firebase.json`: Rules ve indexes yolları tanımlandı.
5. **Birim ve Widget Testleri (`test/`):**
   - `test/core/money_utils_test.dart`, `test/core/validators_test.dart`, `test/core/app_exception_test.dart` ve `test/widget_test.dart` oluşturuldu/güncellendi.
