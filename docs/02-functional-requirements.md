# 02 - Fonksiyonel Gereksinimler ve Ekran Spesifikasyonları

Bu doküman, **Bütçem** uygulamasının tüm ekranlarını, her ekranın amacını, rol bazlı erişim kurallarını, durum (Loading / Error / Empty) davranışlarını ve navigasyon akışını tanımlar.

> **Roller Özeti:** `admin` (sistem/alan yöneticisi), `owner` (çalışma alanı sahibi), `member` (aktif üye), `viewer` (salt okunur izleyici). Ayrıntılı yetki matrisi için `06-authentication-authorization.md` dosyasına bakınız.

---

## 1. Ekran Envanteri (19 Ekran / Modül)

| # | Ekran Adı | Rota (Önerilen) | Temel Amaç | Erişebilen Roller |
| :--- | :--- | :--- | :--- | :--- |
| 1 | **Login** | `/login` | E-posta ve şifre ile Firebase Auth oturumu açma | Oturumsuz tüm kullanıcılar |
| 2 | **Register** | `/register` | Yeni kullanıcı hesabı oluşturma ve `users` profili başlatma | Oturumsuz tüm kullanıcılar |
| 3 | **Forgot Password** | `/forgot-password` | Firebase Auth üzerinden şifre sıfırlama e-postası gönderme | Oturumsuz tüm kullanıcılar |
| 4 | **Dashboard** | `/dashboard` | Aktif `household` özet bakiye, gelir/gider dengesi, son işlemler ve bütçe durumu | `admin`, `owner`, `member`, `viewer` |
| 5 | **Transaction List** | `/transactions` | Gelir, gider ve transfer kayıtlarını filtreleme, arama ve listeleme | `admin`, `owner`, `member`, `viewer` |
| 6 | **Transaction Form (Create/Edit)** | `/transactions/form` | Yeni işlem ekleme veya mevcut işlemi düzenleme (atomik bakiye güncellemesi ile) | `admin`, `owner`, `member` (kendi kaydı veya yetkiliyse) |
| 7 | **Transaction Detail** | `/transactions/:id` | Seçili işlemin tüm detaylarını, kategori/hesap bilgisini ve onay durumunu görüntüleme | `admin`, `owner`, `member`, `viewer` |
| 8 | **Accounts / Wallets** | `/accounts` | Nakit, banka, kredi kartı vb. hesapları listeleme, oluşturma ve bakiye takibi | Görüntüleme: Tümü; Ekleme/Düzenleme: `admin`, `owner` |
| 9 | **Categories** | `/categories` | Gelir/gider kategorilerini, ikon ve renklerini yönetme | Görüntüleme: Tümü; Ekleme/Düzenleme: `admin`, `owner` |
| 10 | **Budgets & Limits** | `/budgets` | Kategori bazlı aylık/dönemsel harcama limitleri belirleme ve gerçekleşme oranı izleme | Görüntüleme: Tümü; Yönetim: `admin`, `owner` |
| 11 | **Recurring Rules & Bills** | `/recurring-bills` | Düzenli gelir/gider kurallarını ve faturaları yönetme, ödendi olarak işaretleme | Görüntüleme: Tümü; Yönetim: `admin`, `owner`, `member` (ödeme işaretleme) |
| 12 | **Savings Goals** | `/savings-goals` | Birikim hedeflerini takip etme ve hedeflere katkı (`goal_contributions`) ekleme | Görüntüleme: Tümü; Katkı: `admin`, `owner`, `member`; Hedef yönetimi: `admin`, `owner` |
| 13 | **Expense Approvals** | `/approvals` | Ortak bütçede onay bekleyen harcama taleplerini inceleme, onaylama veya reddetme | Görüntüleme: Tümü (kendi talepleri/tümü); Onay/Ret: `admin`, `owner` |
| 14 | **Reports & Statistics** | `/reports` | Tarih aralığına göre kategori dağılımı, nakit akışı ve trend grafikleri | `admin`, `owner`, `member`, `viewer` |
| 15 | **Notifications** | `/notifications` | Bütçe aşımı, fatura yaklaşması, onay sonucu gibi uygulama içi bildirimleri listeleme | `admin`, `owner`, `member`, `viewer` |
| 16 | **Household & Member/Role Management** | `/households` | Çalışma alanı oluşturma, değiştirme, üye davet etme ve üye rollerini düzenleme | Görüntüleme: Tümü; Üye/Rol Yönetimi: `admin`, `owner` |
| 17 | **Profile** | `/profile` | Kullanıcının kendi ad, avatar, varsayılan para birimi ve oturum bilgilerini düzenlemesi | `admin`, `owner`, `member`, `viewer` |
| 18 | **Settings** | `/settings` | Tema (açık/koyu), bildirim tercihleri, dil ve uygulama ayarları (`app_settings`) | `admin`, `owner`, `member`, `viewer` |
| 19 | **Admin / Audit Log** | `/audit-logs` | Çalışma alanı veya sistem genelindeki kritik işlem günlüklerini (`audit_logs`) inceleme | `admin`, `owner` (kendi alanı için) |

---

## 2. Ekran Detayları ve Durum (State) Gereksinimleri

Her ekranın **Loading**, **Error** ve **Empty** durumları tutarlı şekilde ele alınmalıdır:

### 2.1 Kimlik Doğrulama Ekranları (1–3)
- **Login (`/login`):**
  - *Amaç:* Kullanıcının uygulamaya güvenli giriş yapması.
  - *Loading:* Giriş butonunda yükleme göstergesi, form alanları kilitli.
  - *Error:* Geçersiz şifre, kullanıcı bulunamadı veya ağ hatası için Türkçe, anlaşılır hata banner'ı/Snackbar.
  - *Empty:* N/A (Form ekranı).
- **Register (`/register`):**
  - *Amaç:* Yeni hesap açma, ad-soyad ve varsayılan para birimi ile `users` dokümanı oluşturma, ilk kişisel `household` kaydını başlatma.
  - *Loading:* Kayıt işlemi süresince buton devre dışı ve progress indicator aktif.
  - *Error:* E-posta zaten kullanımda, zayıf şifre veya sunucu hatası mesajı.
- **Forgot Password (`/forgot-password`):**
  - *Amaç:* Kayıtlı e-posta adresine şifre sıfırlama bağlantısı gönderme.
  - *Loading / Error:* İstek sırasında yükleniyor durumu; hatalı e-posta formatı veya ağ hatasında uyarı.

### 2.2 Ana Finans Ekranları (4–10)
- **Dashboard (`/dashboard`):**
  - *Amaç:* Seçili çalışma alanının toplam net bakiyesini, aylık toplam gelir/giderini, yaklaşan faturaları, aktif bütçe özetlerini ve son 5 işlemi göstermek.
  - *Loading:* Özet kartlar ve liste için iskelet (shimmer/skeleton) veya merkezi yükleme göstergesi.
  - *Error:* Firestore okuma hatasında "Veriler yüklenemedi" mesajı ve "Tekrar Dene" butonu.
  - *Empty:* Yeni kullanıcıda henüz hesap veya işlem yoksa yönlendirici boş durum kartı ("İlk hesabını ekle" / "İlk işlemini kaydet").
- **Transaction List (`/transactions`):**
  - *Amaç:* Tüm işlemleri tarih, tür (gelir/gider/transfer), kategori ve hesap bazında filtreleyerek listelemek.
  - *Loading:* İlk yüklemede liste iskeleti, sayfalama (pagination) sırasında alt kısımda küçük yükleme göstergesi.
  - *Error:* Sorgu/indeks veya ağ hatasında yeniden deneme seçeneği.
  - *Empty:* Filtreye veya döneme uygun işlem yoksa "Bu kriterlere uygun işlem bulunamadı" durumu ve filtre temizleme butonu.
- **Transaction Form (`/transactions/form`):**
  - *Amaç:* Gelir, gider veya hesaplar arası transfer oluşturma/düzenleme. Kayıt anında hesap bakiyesini `runTransaction` ile atomik günceller. Ortak alanda belirli tutar üzerindeki giderler için onay akışına (`expense_approvals`) düşebilir.
  - *Loading:* Kaydetme sırasında form kilitlenir.
  - *Error:* Yetersiz bakiye (kural aktifse), ağ hatası veya doğrulama hataları alan bazlı gösterilir.
- **Transaction Detail (`/transactions/:id`):**
  - *Amaç:* İşlemin notları, oluşturulma zamanı, ekleyen kullanıcı, bağlı hesap/kategori ve varsa onay geçmişini göstermek.
  - *Loading / Error / Empty:* Kayıt silinmişse veya bulunamazsa "İşlem bulunamadı" boş durumu.
- **Accounts / Wallets (`/accounts`):**
  - *Amaç:* Çalışma alanındaki finansal hesapları (Nakit, Banka, Kredi Kartı) yönetmek ve toplam varlık/borç durumunu görmek.
  - *Empty:* "Henüz bir hesap tanımlamadınız" mesajı ve `owner`/`admin` için "Hesap Ekle" aksiyonu (`viewer` için sadece bilgi mesajı).
- **Categories (`/categories`):**
  - *Amaç:* Gelir ve gider kategorilerini listelemek, özel kategori eklemek/düzenlemek.
  - *Empty:* Varsayılan kategoriler yoksa ilk kurulum önerisi veya boş liste mesajı.
- **Budgets & Limits (`/budgets`):**
  - *Amaç:* Kategori bazlı aylık limitleri ve harcanan tutarın limite oranını (progress bar + % uyarıları) göstermek.
  - *Empty:* "Bu dönem için belirlenmiş bütçe limiti yok" durumu.

### 2.3 Planlama, Onay ve Analiz Ekranları (11–15)
- **Recurring Rules & Bills (`/recurring-bills`):**
  - *Amaç:* Aylık/haftalık tekrarlayan kuralları ve faturaları yönetmek. Spark plan nedeniyle uygulama açılışında vadesi gelen kuralları senkronize eder.
  - *Empty:* "Aktif tekrarlayan kural veya fatura bulunmuyor."
- **Savings Goals (`/savings-goals`):**
  - *Amaç:* Birikim hedeflerini, hedef tutarı, mevcut birikimi ve katkı geçmişini (`goal_contributions`) yönetmek.
  - *Empty:* "Henüz birikim hedefi oluşturmadınız."
- **Expense Approvals (`/approvals`):**
  - *Amaç:* Ortak çalışma alanında onay gerektiren harcama taleplerini listelemek; `owner` ve `admin` rollerinin onay/ret kararı vermesini sağlamak.
  - *Empty:* "Onay bekleyen harcama talebi yok."
- **Reports & Statistics (`/reports`):**
  - *Amaç:* Seçili tarih aralığında kategori bazlı gider dağılımını, gelir-gider karşılaştırmasını ve aylık trendi görselleştirmek.
  - *Empty:* Seçilen aralıkta veri yoksa grafik yerine açıklayıcı boş durum gösterilir.
- **Notifications (`/notifications`):**
  - *Amaç:* Kullanıcıya özel veya çalışma alanına ait bildirimleri listelemek, okundu/okunmadı işaretlemek.
  - *Empty:* "Yeni bildiriminiz bulunmuyor."

### 2.4 Yönetim ve Ayarlar Ekranları (16–19)
- **Household & Member/Role Management (`/households`):**
  - *Amaç:* Kullanıcının üye olduğu çalışma alanları arasında geçiş yapması, yeni `household` oluşturması, üye eklemesi/çıkarması ve rolleri (`owner`, `member`, `viewer`) yönetmesi.
  - *Empty:* Hiç çalışma alanı yoksa yeni kişisel/ortak alan oluşturma sihirbazı.
- **Profile (`/profile`):**
  - *Amaç:* Kullanıcının kişisel bilgilerini güncellemesi ve güvenli çıkış (Logout) yapması.
- **Settings (`/settings`):**
  - *Amaç:* Uygulama teması, varsayılan para birimi görünümü, bildirim tercihleri ve sürüm bilgisini yönetmek.
- **Admin / Audit Log (`/audit-logs`):**
  - *Amaç:* Çalışma alanındaki kritik finansal ve yetkilendirme olaylarının (`CREATE`, `UPDATE`, `DELETE`, `APPROVE`, `ROLE_CHANGE`) kronolojik kaydını incelemek.
  - *Empty:* "Kayıtlı denetim günlüğü bulunmuyor."

---

## 3. Navigasyon Akışı

```text
[Uygulama Başlatma]
       │
       ▼
  Auth Durumu?
   ├── Oturum Yok ──► [Login] ◄──► [Register]
   │                     │
   │                     └──► [Forgot Password]
   │
   └── Oturum Var ──► [Ana Kabuk (BottomNavigationBar / NavigationRail)]
                           ├── Sekme 1: [Dashboard]
                           │      ├──► [Notifications]
                           │      ├──► [Expense Approvals]
                           │      └──► [Transaction Form] (FAB)
                           ├── Sekme 2: [Transaction List]
                           │      ├──► [Transaction Detail] ──► [Transaction Form (Edit)]
                           │      └──► [Transaction Form (Create)]
                           ├── Sekme 3: [Budgets & Limits] / [Savings Goals]
                           ├── Sekme 4: [Reports & Statistics]
                           └── Sekme 5: [Menü / Daha Fazla]
                                  ├──► [Accounts / Wallets]
                                  ├──► [Categories]
                                  ├──► [Recurring Rules & Bills]
                                  ├──► [Household & Member/Role Management]
                                  ├──► [Audit Log] (Yetkili roller: admin, owner)
                                  ├──► [Profile]
                                  └──► [Settings]
```
