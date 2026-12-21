# Bütçem

Kullanıcıların gelir ve giderlerini takip etmelerini, bütçelerini planlamalarını ve harcamalarını kontrol etmelerini sağlayan; hem bireysel hem de ortak/aile bütçe çalışma alanı (`household`) destekli Flutter mobil uygulaması.

- **Geliştirici:** Emre Karademir (`02230224075`)
- **Depo:** https://github.com/emrekrdmr/butcem
- **Geliştirme Yaklaşımı:** PDD (Prompt Driven Development)

---

## Teknoloji Yığını

- **Mobil Çatı:** Flutter (Material 3) & Dart
- **Durum Yönetimi:** `flutter_riverpod` (planlanan mimari)
- **Backend:** Firebase Authentication + Cloud Firestore + Firestore Security Rules (**Spark ücretsiz plan**; Cloud Functions kullanılmaz)
- **Öncelikli Hedef Platform:** Android (Android Studio uyumlu; iOS klasörü korunmaktadır)

---

## Klasör Yapısı

```text
butcem/
├── docs/                                # PDD mimari, gereksinim ve veritabanı dokümanları
│   ├── 01-project-overview.md           # Proje kapsamı, Spark plan sınırları
│   ├── 02-functional-requirements.md    # 19 ekran/modül ve navigasyon akışı
│   ├── 03-technical-architecture.md     # Katmanlı mimari ve Riverpod kararları
│   ├── 04-database-design.md            # 16 Firestore koleksiyonu ve atomik işlem kuralları
│   ├── 05-ui-ux-guidelines.md           # Material 3, renk/tipografi ve durum bileşenleri
│   ├── 06-authentication-authorization.md # 4 rol (admin/owner/member/viewer) ve rules
│   ├── modules/                         # Modül bazlı PDD dokümanları
│   └── prompts/                         # Uygulanan prompt ve değişiklik kayıtları
├── lib/
│   ├── core/
│   │   ├── constants/                   # Sabitler, koleksiyon ve rol anahtarları
│   │   ├── errors/                      # Hata sınıfları ve Firebase hata eşleyicileri
│   │   ├── routing/                     # Rota tanımları ve yetki koruyucuları
│   │   ├── theme/                       # Material 3 tema ve renk tanımları
│   │   └── utils/                       # Formatlayıcılar, tarih ve form doğrulayıcılar
│   ├── models/                          # Firestore veri modelleri
│   ├── services/                        # Firebase sarmalayıcıları ve yardımcı servisler
│   ├── repositories/                    # Domain odaklı veri erişim katmanı
│   ├── providers/                       # Riverpod state yönetimi
│   ├── screens/                         # Uygulama ekranları
│   ├── widgets/                         # Ortak UI bileşenleri
│   └── main.dart                        # Uygulama giriş noktası
├── test/                                # Birim ve widget testleri
├── android/                             # Android platform yapılandırması
└── ios/                                 # iOS platform yapılandırması
```

---

## Yerel Çalıştırma Adımları

### Ön Gereksinimler
- Flutter SDK (`3.29.x` veya üzeri) ve Dart SDK (`3.7.x` veya üzeri)
- Android Studio / Android SDK + Emülatör veya fiziksel Android cihaz

### Kurulum ve Doğrulama
1. Bağımlılıkları yükleyin:
   ```bash
   flutter pub get
   ```
2. Kod analizini ve testleri çalıştırın:
   ```bash
   flutter analyze
   flutter test
   ```
3. Uygulamayı başlatın:
   ```bash
   flutter run
   ```

> **Not:** Proje şu anda iskelet ve PDD dokümantasyonu aşamasındadır. Firebase yapılandırması (`google-services.json`, `firebase_options.dart`) ve `flutter_riverpod` / `firebase_core` bağımlılıkları sonraki modül adımlarında eklenecektir.
