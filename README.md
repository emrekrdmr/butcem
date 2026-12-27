# Bütçem

Kullanıcıların gelir ve giderlerini takip etmelerini, bütçelerini planlamalarını ve harcamalarını kontrol etmelerini sağlayan; hem bireysel hem de ortak/aile bütçe çalışma alanı (`household`) destekli Flutter mobil uygulaması.

- **Geliştirici:** Emre Karademir (`02230224075`)
- **Depo:** https://github.com/emrekrdmr/butcem
- **Geliştirme Yaklaşımı:** PDD (Prompt Driven Development)

---

## Teknolojik Altyapı

| Katman | Teknoloji / Paket | Açıklama |
| :--- | :--- | :--- |
| **Mobil Arayüz** | Flutter `3.29.1` (Material 3) & Dart `3.7.0` | Android öncelikli responsive arayüz (`NavigationBar` / `NavigationRail`), açık/koyu tema |
| **Durum Yönetimi** | `flutter_riverpod: ^3.3.2` | Reaktif stream/future provider'lar ve test edilebilir bağımlılık enjeksiyonu |
| **Navigasyon & Guard** | `go_router: ^17.0.0` | Oturum ve rol bazlı rota yönlendirmesi (`?denied=1` yetki koruması) |
| **Kimlik Doğrulama** | `firebase_auth: ^5.5.1` | E-posta/şifre ile kayıt, giriş, şifre sıfırlama ve profil adı senkronizasyonu |
| **Veritabanı** | `cloud_firestore: ^5.6.5` (`firebase_core: ^3.12.1`) | 16 koleksiyon, atomik `runTransaction` ve `WriteBatch` işlemleri (**Spark ücretsiz plan**; Cloud Functions kullanılmaz — tekrarlayan kurallar yalnızca `owner` oturumunda istemci lazy sync ile işlenir ve bakiye/bütçe tutarlılığı Firestore Rules alan beyaz listeleriyle korunur) |
| **Güvenlik** | `firestore.rules` & `firestore.indexes.json` | Sunucu tarafında 4 rollü RBAC, `household_members` izolasyonu ve append-only `audit_logs` |

---

## 16 Firestore Koleksiyonu Özeti

| # | Koleksiyon | Amaç |
| :-: | :--- | :--- |
| 1 | `users` | Kullanıcı profili, aktif çalışma alanı (`activeHouseholdId`) ve `globalRole` (`admin` / `user`) |
| 2 | `roles` | Sistemdeki 4 rolün (`admin`, `owner`, `member`, `viewer`) ad, açıklama ve izin tanımları |
| 3 | `households` | Bireysel (`personal`) ve ortak (`shared`) bütçe çalışma alanları, `approvalThresholdMinor` |
| 4 | `household_members` | Kullanıcı–alan N:M üyelikleri ve çalışma alanı rolü (`{householdId}_{userId}`) |
| 5 | `accounts` | Nakit, banka, kredi kartı ve birikim hesapları (`int balanceMinor` kuruş hassasiyeti) |
| 6 | `categories` | Gelir ve gider kategorileri (yetim işlem/bütçe silme korumalı) |
| 7 | `transactions` | Gelir, gider ve transfer kayıtları (`amountMinor`, `approvalStatus`, `idempotencyKey`) |
| 8 | `budgets` | Dönem (`yyyy-MM`) ve kategori bazlı harcama limitleri (`{householdId}_{yyyy-MM}_{categoryId}`) |
| 9 | `recurring_rules` | Düzenli gelir/gider kuralları (Spark plan uyumlu idempotent lazy sync) |
| 10 | `bills` | Yaklaşan/gecikmiş faturalar ve tek transaction ile ödeme işaretleme |
| 11 | `savings_goals` | Birikim hedefleri ve hedef tamamlama takibi |
| 12 | `goal_contributions` | Birikim hedeflerine yapılan katkılar (hedef silindiğinde otomatik temizlenir) |
| 13 | `expense_approvals` | Eşik üstü `member` giderleri için onay talepleri (`pending` / `approved` / `rejected` / `cancelled`) |
| 14 | `notifications` | Uygulama içi bütçe eşiği, gecikmiş fatura ve onay sonucu bildirimleri |
| 15 | `audit_logs` | Kritik işlemler için değiştirilemez (`update/delete: false`) denetim kayıtları |
| 16 | `app_settings` | Kullanıcı bazlı tema (`system`/`light`/`dark`) ve ana ekranda bakiye gizleme tercihleri |

---

## 20 Ekran Listesi (`lib/screens/` — 19 İçerik Ekranı + 1 Ana Navigasyon Kabuğu)

1. `main_shell_screen.dart` — Rol bazlı dinamik alt/yan navigasyon kabuğu
2. `auth/login_screen.dart` — Oturum açma
3. `auth/register_screen.dart` — Kayıt ve atomik ilk çalışma alanı kurulumu
4. `auth/forgot_password_screen.dart` — Şifre sıfırlama
5. `dashboard/dashboard_screen.dart` — Özet, toplam bakiye hero kartı, çalışma alanı seçici, son işlemler
6. `transactions/transaction_list_screen.dart` — Arama ve tür/kategori/hesap filtreli işlem listesi
7. `transactions/transaction_form_screen.dart` — Gelir/gider/transfer ekleme ve düzenleme (onay eşiği kontrollü)
8. `transactions/transaction_detail_screen.dart` — İşlem detayı ve bakiye geri almalı silme
9. `accounts/accounts_screen.dart` — Hesap / cüzdan yönetimi
10. `categories/categories_screen.dart` — Gelir/gider kategori yönetimi
11. `budgets/budgets_screen.dart` — Aylık bütçe limitleri ve `%80` / `%100` / `%100+` dinamik uyarılar
12. `bills/recurring_bills_screen.dart` — Faturalar ve tekrarlayan kurallar
13. `goals/savings_goals_screen.dart` — Birikim hedefleri ve katkı geçmişi
14. `approvals/expense_approvals_screen.dart` — Harcama onay talepleri (`Onayla`/`Reddet` ve `member` `İptal Et`)
15. `reports/reports_screen.dart` — Gelir/gider karşılaştırması, kategori dağılımı ve 6 aylık nakit akışı
16. `notifications/notifications_screen.dart` — Uygulama içi bildirim merkezi
17. `household/household_management_screen.dart` — Çalışma alanı, üye/rol ve onay eşiği yönetimi
18. `profile/profile_screen.dart` — Profil ve şifre sıfırlama
19. `settings/settings_screen.dart` — Canlı tema ve bakiye gizleme ayarları
20. `admin/admin_audit_screen.dart` — Denetim kayıtları (`owner`) ve Sistem & Rol Yönetimi (`admin`)

---

## 4 Katmanlı Rol Yapısı

| Rol | Kapsam | Temel Yetkiler ve Kısıtlar |
| :--- | :--- | :--- |
| **`admin`** | Global Sistem Yöneticisi (`users.globalRole == 'admin'`) | Tüm çalışma alanlarının (`households`) özetini ve yalnızca sistem/yönetişim audit kayıtlarını (`roles`, `users`, `households`, `household_members`) görür; `roles` kataloğunu günceller/seed eder; e-posta ile `users.globalRole` (`admin` ↔ `user`) atar. Başka kullanıcıların özel finansal kayıtlarına ve hane içi finansal audit kayıtlarına erişemez. |
| **`owner`** | Çalışma Alanı Sahibi (`household_members.role == 'owner'`) | Kendi çalışma alanındaki tüm finansal modüllere, `+` oluşturma butonlarına, `approvalThresholdMinor` ayarına, üye ekleme/çıkarma (`member`/`viewer`) işlemlerine, onay/ret kararlarına ve alanın `audit_logs` kayıtlarına tam erişir. |
| **`member`** | Katkıcı Üye (`household_members.role == 'member'`) | İşlem ekler ve kendi işlemini düzenler; eşik üstü giderlerde onay talebi açar ve kendi `pending` talebini `İptal Et` (`cancelled`) ile geri çekebilir; fatura öder ve birikim hedefine katkı yapar. Denetim kayıtları menüsü gizlidir. |
| **`viewer`** | Salt Okunur İzleyici (`household_members.role == 'viewer'`) | Yalnızca Özet, İşlemler, Bütçeler, Tasarruf Hedefleri ve Raporlar/Bildirimler/Profil/Ayarlar ekranlarını salt okunur görür. Onaylar, Faturalar, Üye Yönetimi ve Denetim ekranları menüden gizlidir ve route korumalıdır. |

---

## PDD Dokümantasyon Haritası (`docs/`)

- [01-project-overview.md](docs/01-project-overview.md) — Proje amacı, Spark plan sınırları ve Kapsam (Dahil / Hariç)
- [02-functional-requirements.md](docs/02-functional-requirements.md) — Ekran listesi, durumlar ve navigasyon akışı
- [03-technical-architecture.md](docs/03-technical-architecture.md) — Katmanlı mimari, Riverpod kararları ve hata yönetimi
- [04-database-design.md](docs/04-database-design.md) — 16 Firestore koleksiyonu, indeksler ve atomik işlem kuralları
- [05-ui-ux-guidelines.md](docs/05-ui-ux-guidelines.md) — Material 3 tema, responsive kurallar ve dinamik uyarı metinleri
- [06-authentication-authorization.md](docs/06-authentication-authorization.md) — 4 rol CRUD yetki matrisi ve `firestore.rules` zorlama kuralları
- [12-requirement-traceability.md](docs/12-requirement-traceability.md) — `FR-001`–`FR-020` ve `NFR-001`–`NFR-010` Gereksinim İzlenebilirlik Matrisi
- [docs/modules/](docs/modules/) — Modül dokümanları (`authentication.md`, `core-finance.md`, `planning.md`, `governance-and-reporting.md`)
- [docs/prompts/](docs/prompts/) — PDD uygulama adımları ve değişiklik günlükleri (`01` – `13`)

---

## Kurulum, Test ve Yayınlama Komutları

### Ön Gereksinimler
- Flutter SDK `3.29.x+` ve Dart SDK `3.7.x+`
- Android Studio / Android SDK + Emülatör veya fiziksel Android cihaz
- Firebase projesi için `android/app/google-services.json` (Android yapılandırması)

### Yerel Çalıştırma ve Doğrulama
```bash
# 1. Bağımlılıkları yükle
flutter pub get

# 2. Statik kod analizini çalıştır
flutter analyze

# 3. Tüm birim, widget ve 4 rol RBAC testlerini çalıştır (82 test)
flutter test

# 4. Uygulamayı başlat
flutter run
```

### Firestore Kurallarını ve İndekslerini Yayınlama
```bash
firebase deploy --only firestore:rules
firebase deploy --only firestore:indexes
```
