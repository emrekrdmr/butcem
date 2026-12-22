# 03 - Teknik Mimari ve Kodlama Standartları

Bu doküman, **Bütçem** uygulamasının katmanlı yazılım mimarisini, klasör sorumluluklarını, seçilen durum yönetimi (State Management) çözümünü, hata yönetimi stratejisini ve kodlama standartlarını belirler.

---

## 1. Katmanlı Mimari (Layered Architecture)

Uygulama, sorumlulukların net ayrımı (Separation of Concerns) ilkesiyle 5 katmanlı bir yapıda tasarlanmıştır:

```text
┌───────────────────────────────────────────────────────────┐
│ 1. Presentation Layer (lib/screens/, lib/widgets/)        │
│    - Yalnızca UI çizimi ve kullanıcı etkileşimi           │
│    - İş mantığı ve doğrudan Firebase çağrısı içermez      │
└─────────────────────────┬─────────────────────────────────┘
                          │ watch / read
                          ▼
┌───────────────────────────────────────────────────────────┐
│ 2. State Management Layer (lib/providers/)                │
│    - Riverpod Provider, Notifier, AsyncNotifier, Stream   │
│    - Ekran durumlarını (Loading/Data/Error) yönetir       │
└─────────────────────────┬─────────────────────────────────┘
                          │ calls
                          ▼
┌───────────────────────────────────────────────────────────┐
│ 3. Repository Layer (lib/repositories/)                   │
│    - Alan (Domain) odaklı veri erişim sözleşmeleri        │
│    - Firestore dokümanlarını Dart modellerine dönüştürür    │
│    - Çift yönlü veri doğrulama ve atomik akış koordinasyonu│
└─────────────────────────┬─────────────────────────────────┘
                          │ uses
                          ▼
┌───────────────────────────────────────────────────────────┐
│ 4. Service Layer (lib/services/)                          │
│    - Firebase SDK sarmalayıcıları (Auth, Firestore)       │
│    - Tekrarlayan kural senkronizasyonu, bildirim yardımcısı│
└─────────────────────────┬─────────────────────────────────┘
                          │ SDK calls
                          ▼
┌───────────────────────────────────────────────────────────┐
│ 5. External Backend (Firebase Auth + Cloud Firestore)     │
└───────────────────────────────────────────────────────────┘
```

### Temel Mimari Kural
- **Screen**, hiçbir zaman doğrudan `FirebaseFirestore.instance` veya `FirebaseAuth.instance` çağırmaz.
- **Provider**, doğrudan Firestore sorgusu yazmaz; `Repository` üzerinden veri alır.
- **Models (`lib/models/`)**, saf Dart sınıflarıdır (`fromMap`, `toMap`, `copyWith`, eşitlik); UI veya Riverpod bağımlılığı içermezler.

---

## 2. Seçilen State Management: `flutter_riverpod` (`^3.3.2`)

Bu projede durum yönetimi çözümü olarak **Riverpod (`flutter_riverpod: ^3.3.2`)** seçilmiştir. (Kullanılan temel sürümler: Flutter `3.29.1`, Dart `3.7.0`, `firebase_core: ^3.12.1`, `firebase_auth: ^5.5.1`, `cloud_firestore: ^5.6.5`, `go_router: ^17.0.0`, `Kotlin 2.1.0`, `AGP 8.7.0`, `Gradle 8.10.2`.)

### Seçim Gerekçeleri
1. **Derleme Zamanı Güvenliği (Compile-time Safety):** Classic `Provider` paketindeki `ProviderNotFoundException` çalışma zamanı hatalarını ortadan kaldırır.
2. **`BuildContext` Bağımsızlığı:** Provider'lar birbirini `Ref` üzerinden dinleyebilir; servis ve repository katmanları UI ağacından bağımsız olarak enjekte edilir.
3. **`AsyncValue` ile Doğal Loading/Error/Data Yönetimi:** Firestore'dan gelen `Stream` ve `Future` verileri `.when(data: ..., loading: ..., error: ...)` kalıbıyla tüm ekranlarda standart ve temiz şekilde işlenir.
4. **Aktif `householdId` Reaktivitesi:** Kullanıcı çalışma alanı değiştirdiğinde, `activeHouseholdIdProvider` değerini izleyen tüm işlem, bütçe ve hesap provider'ları otomatik olarak yenilenir.
5. **Test Edilebilirlik:** `ProviderScope(overrides: [...])` sayesinde birim ve widget testlerinde repository/servis katmanları kolayca sahte/test uygulamalarıyla değiştirilebilir.

---

## 3. Klasör Yapısı ve Sorumlulukları

```text
lib/
├── core/
│   ├── constants/   # Uygulama sabitleri, koleksiyon adları, rol sabitleri, sınırlar
│   ├── errors/      # AppException, Failure sınıfları ve Firebase hata eşleyicileri
│   ├── routing/     # Rota tanımları, rol/auth tabanlı yönlendirme koruyucuları (guards)
│   ├── theme/       # Material 3 ThemeData, renk paleti, metin stilleri
│   └── utils/       # Para birimi formatlayıcı, tarih yardımcıları, form doğrulayıcılar
├── models/          # Firestore koleksiyonlarına karşılık gelen immutable Dart modelleri
├── services/        # Firebase Auth, Firestore temel erişim ve yardımcı iş servisleri
├── repositories/    # Koleksiyon bazlı CRUD, transaction ve sorgu soyutlamaları
├── providers/       # Riverpod provider'ları ve Notifier/AsyncNotifier sınıfları
├── screens/         # Özellik/modül bazlı tam sayfa ekran widget'ları
└── widgets/         # Birden fazla ekranda kullanılan ortak UI bileşenleri
```

---

## 4. Hata Yönetimi (Error Handling)

1. **Özel Hata Sınıfları (`lib/core/errors/`):**
   - `AppFailure` (soyut temel sınıf: `message`, `code`, `stackTrace`)
   - Alt türler: `AuthFailure`, `FirestoreFailure`, `PermissionFailure`, `ValidationFailure`, `NetworkFailure`.
2. **Hata Yakalama Akışı:**
   - `Service` / `Repository` katmanında `FirebaseAuthException` ve `FirebaseException` yakalanır.
   - Teknik hata kodları (`permission-denied`, `unavailable`, `wrong-password`, `email-already-in-use` vb.) merkezi bir `FirebaseErrorMapper` ile anlaşılır Türkçe kullanıcı mesajlarına dönüştürülür.
   - UI katmanı ham Firebase hata metinlerini veya stack trace'i kullanıcıya asla doğrudan göstermez.
3. **Kullanıcı Geri Bildirimi:**
   - Form gönderim hataları için `SnackBar` veya alan altı doğrulama mesajı kullanılır.
   - Veri yükleme hataları için standart `ErrorStateWidget` (hata mesajı + "Tekrar Dene" butonu) gösterilir.

---

## 5. Kodlama Standartları ve İsimlendirme Kuralları

- **Linting:** `analysis_options.yaml` içinde `package:flutter_lints/flutter.yaml` kuralları aktif tutulur ve `flutter analyze` sıfır hata/uyarı ile geçilir.
- **Dosya İsimlendirme (`snake_case`):**
  - Ekranlar: `login_screen.dart`, `transaction_form_screen.dart`
  - Modeller: `transaction_model.dart`, `household_model.dart`
  - Repository'ler: `transaction_repository.dart`
  - Provider'lar: `transaction_provider.dart`
- **Sınıf ve Değişken İsimlendirme:**
  - Sınıflar ve enum'lar: `PascalCase` (`TransactionModel`, `HouseholdRole`)
  - Değişkenler, metotlar, parametreler: `camelCase` (`activeHouseholdId`, `fetchTransactions`)
  - Sabitler: `lowerCamelCase` (`defaultCurrencyCode`) veya sınıf içi `static const`
- **Immutability:** Tüm modeller `final` alanlara sahip olmalı, güncelleme için `copyWith` sağlamalıdır.
- **Para Tutarı Temsili:** Kayan nokta (`double`) yuvarlama hatalarını önlemek için veritabanında ve hesaplamalarda tutarların kuruş/cent cinsinden `int` (ör. `amountMinor`: 12550 = 125,50 TL) olarak saklanması tercih edilir; arayüze basılırken formatlanır.
- **Dokümantasyon ve Yorumlar:** Her public sınıf ve kritik iş kuralı metodu için kısa Dartdoc (`///`) açıklaması yazılır; gereksiz "ne yaptığını anlatan" yorumlar yerine "neden yapıldığını" açıklayan yorumlar tercih edilir.
