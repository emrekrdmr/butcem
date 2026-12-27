# 01 - Proje Genel Bakış (Project Overview)

## 1. Proje Kimliği
- **Proje Adı:** Bütçem
- **Proje Türü:** Üniversite Dönem Projesi (Mobil Uygulama)
- **Geliştirici:** Emre Karademir (02230224075)
- **GitHub Deposu:** https://github.com/emrekrdmr/butcem
- **Hedef Platform:** Flutter + Dart (Öncelik Android / Android Studio uyumlu; iOS klasörü korunur)
- **Geliştirme Yaklaşımı:** PDD (Prompt Driven Development) — Önce mimari, gereksinim, veri modeli ve güvenlik kuralları dokümante edilir; ardından modüler ve doğrulanabilir adımlarla kodlamaya geçilir.

---

## 2. Proje Amacı ve Kapsamı
**Bütçem**, kullanıcıların günlük gelir ve giderlerini düzenli olarak kaydetmelerini, kategori bazlı bütçe limitleri tanımlamalarını, fatura ve tekrarlayan işlemleri takip etmelerini, birikim hedefleri oluşturmalarını ve harcama alışkanlıklarını raporlar üzerinden analiz etmelerini sağlayan kapsamlı bir kişisel ve ortak finans yönetimi uygulamasıdır.

### Temel Hedefler
1. **Bireysel Finans Kontrolü:** Kullanıcının nakit, banka hesabı, kredi kartı veya dijital cüzdan bakiyelerini tek ekrandan izlemesi.
2. **Ortak / Aile Bütçesi (`household`) Desteği:** Aile bireylerinin, ev arkadaşlarının veya küçük ekiplerin ortak bir bütçe çalışma alanı (`household`) altında gelir/gider paylaşabilmesi, onay akışı çalıştırabilmesi ve rol bazlı yetkilendirme ile güvenliği koruyabilmesi.
3. **Bütçe ve Hedef Disiplini:** Kategori bazlı aylık/dönemsel limitler belirleme, eşik aşımlarında uyarı üretme ve birikim hedeflerine (`savings_goals`) düzenli katkı (`goal_contributions`) takibi yapma.
4. **Şeffaf Denetim İzi:** Ortak çalışma alanlarında yapılan kritik işlemlerin (bakiye düzeltme, onay, rol değişikliği, silme) `audit_logs` koleksiyonu üzerinden izlenebilmesi.

### Sistem Kapsamı (Dahil / Hariç)

| Kapsam Durumu | Özellik / Alan | Açıklama |
| :--- | :--- | :--- |
| **Kapsam Dahilinde** | Manuel Gelir / Gider / Transfer Takibi | Kullanıcıların nakit, banka, kredi kartı ve birikim hesapları arasında manuel işlem girmesi ve atomik bakiye takibi |
| **Kapsam Dahilinde** | Çok Kullanıcılı Ortak Bütçe (`household`) | E-posta/UID ile üye daveti, çalışma alanı seçici, 4 rol (`admin`, `owner`, `member`, `viewer`) ve rol bazlı ekran/kural izolasyonu |
| **Kapsam Dahilinde** | Harcama Onay Mekanizması | `approvalThresholdMinor` üzerindeki `member` giderlerinin `pending` talebe düşmesi; `owner` onay/reddi veya `member` `cancelled` iptali |
| **Kapsam Dahilinde** | Bütçe, Fatura, Tekrarlayan Kural ve Hedefler | `%80`/`%100`/`%100+` dinamik bütçe uyarıları, fatura ödeme, birikim hedefi katkıları ve uygulama açılışında idempotent senkronizasyon |
| **Kapsam Dahilinde** | Raporlama, Bildirimler ve Denetim Kayıtları | Dönem/kategori/6 aylık nakit akışı grafikleri, uygulama içi bildirim merkezi ve append-only `audit_logs` |
| **Kapsam Dışında** | Gerçek Banka API / Open Banking Entegrasyonu | Banka hesaplarından otomatik ekstre çekme veya anlık bakiye senkronizasyonu yapılmaz |
| **Kapsam Dışında** | Otomatik Para Transferi / Ödeme Altyapısı | Uygulama üzerinden gerçek para çekme, EFT/havale veya sanal POS ödemesi gerçekleştirilmez |
| **Kapsam Dışında** | Sunucu Taraflı Arka Plan İşleri (Cloud Functions) | Spark plan sınırı nedeniyle sunucu cron job'ları ve sunucu tetiklemeli FCM push bildirimleri yer almaz |

---

## 3. Bireysel + Ortak Bütçe (`household`) Yaklaşımı
Uygulama, tek bir veri modelini hem bireysel kullanım hem de ortak kullanım için birleştirir:
- Her kullanıcı kayıt olduğunda (veya ilk kurulumda) kendisi için bir **kişisel çalışma alanı** (`household` — `type: "personal"`) oluşturabilir.
- Kullanıcı dilerse yeni bir **ortak/aile çalışma alanı** (`type: "shared"`) oluşturur veya davet/üyelik yoluyla mevcut bir çalışma alanına katılır.
- Tüm finansal varlıklar (`accounts`, `categories`, `transactions`, `budgets`, `recurring_rules`, `bills`, `savings_goals`, `expense_approvals`) bir `householdId` alanına bağlıdır.
- Aktif çalışma alanı değiştirildiğinde (Workspace Switcher), uygulamadaki tüm listeler, bakiyeler ve raporlar seçili `householdId` kapsamına göre filtrelenir.
- Bu yaklaşım sayesinde bireysel ve ortak senaryolar için iki ayrı veritabanı şeması kurmaya gerek kalmaz; tüm güvenlik kuralları `household_members` üzerinden tek tip yetkilendirme modeliyle yönetilir.

---

## 4. Teknoloji Yığını
| Katman | Teknoloji / Araç | Açıklama |
| :--- | :--- | :--- |
| **Mobil Arayüz** | Flutter `3.29.1` (Material 3) + Dart `3.7.0` | Tek kod tabanı, Android öncelikli responsive arayüz (`AGP 8.7.0`, `Gradle 8.10.2`, `Kotlin 2.1.0`) |
| **Durum Yönetimi (State Management)** | `flutter_riverpod: ^3.3.2` | Compile-time güvenli, test edilebilir, `AsyncValue` destekli reaktif durum yönetimi |
| **Kimlik Doğrulama** | `firebase_auth: ^5.5.1` | E-posta/şifre ile kayıt, giriş ve şifre sıfırlama |
| **Veritabanı** | `cloud_firestore: ^5.6.5` (`firebase_core: ^3.12.1`) | Gerçek zamanlı dinleme, çevrimdışı önbellek, atomik `runTransaction` ve `WriteBatch` desteği |
| **Güvenlik** | Firestore Security Rules | Sunucu tarafında rol bazlı ve `household` izolasyonlu erişim kontrolü |
| **Sürüm Kontrolü** | Git & GitHub | Modüler dallanma / temiz commit geçmişi |

---

## 5. Firebase Spark Plan Sınırları ve Dürüst Teknik Not

Bu proje **Firebase Spark (ücretsiz) planı** üzerinde çalışacak şekilde tasarlanmıştır. Bu nedenle **Cloud Functions (Blaze plan gerektirir) kullanılmayacaktır.**

### Spark Plan Kısıtları ve Mimari Etkileri
1. **Sunucu Tarafında Zamanlanmış Görev (Cron Job) Yoktur:**
   - Cloud Functions veya Cloud Scheduler olmadan, gece yarısı otomatik olarak tekrarlayan gider oluşturma veya vadesi yaklaşan faturalar için sunucudan push bildirim gönderme imkânı yoktur.
2. **İstemci Tarafı "Lazy / On-App-Open" Değerlendirme Yaklaşımı:**
   - `recurring_rules` ve `bills` kontrolleri, yetkili bir kullanıcı (`owner` veya global `admin`) uygulamayı açtığında ya da ilgili çalışma alanına geçtiğinde istemci tarafındaki servis (`PlanningSyncService`) tarafından çalıştırılır (`member` ve `viewer` için otomatik kural çalıştırılmaz).
   - `nextRunAt <= now` olan aktif kurallar tespit edilir ve **idempotent** bir anahtar (ör. `ruleId_YYYY-MM-DD`) veya Firestore `runTransaction` kontrolü ile mükerrer işlem oluşturulması engellenir.
   - Benzer şekilde, vadesi yaklaşan veya geciken faturalar ile bütçe eşik aşımları uygulama açıkken hesaplanır ve `notifications` koleksiyonuna uygulama içi bildirim kaydı olarak yazılır.
3. **Sınırlamaların Açık Beyanı:**
   - Kullanıcı uygulamayı günlerce hiç açmazsa, o süre zarfındaki tekrarlayan işlemler kullanıcı uygulamayı ilk açtığı anda toplu (catch-up) veya kural ayarına göre işlenir.
   - Gerçek zamanlı arka plan push bildirimi (FCM sunucu tetiklemeli) Spark plan kapsamında garanti edilmez; uygulama içi bildirim merkezi (`notifications` koleksiyonu) esas alınır, istenirse ileride cihaz içi yerel bildirim (`flutter_local_notifications`) ile desteklenebilir.
4. **Kota Bilinci:**
   - Spark plan günlük okuma/yazma/silme kotalarına tabidir (ör. günlük 50K okuma, 20K yazma). Bu nedenle `transactions` sorgusunda şu an `limit(200)` üst sınırı uygulanmakta, tekrarlayan kurallarda en fazla 12 dönem *catch-up* yapılmakta ve gereksiz `snapshots()` dinleyicilerinden kaçınılmaktadır. (İleride veri hacmi arttıkça `startAfterDocument` ile artımlı sayfalama eklenebilir.)
