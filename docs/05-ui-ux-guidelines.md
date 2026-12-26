# 05 - UI / UX Tasarım Rehberi (Guidelines)

Bu doküman, **Bütçem** uygulamasının görsel tasarım dilini, Material 3 bileşen kullanımını, responsive kurallarını, form doğrulama standartlarını ve durum (Loading / Error / Empty) bileşenlerini tanımlar.

---

## 1. Tasarım Felsefesi ve Material 3 Yaklaşımı
- **Framework Standardı:** `useMaterial3: true` ile modern, temiz, yüksek okunabilirlikli Material 3 arayüzü.
- **Bilgi Hiyerarşisi:** Finans uygulamalarında kullanıcı önce "Net Durumum Nedir?", ardından "Son Hareketlerim Neler?" sorularına yanıt arar. Bu nedenle özet kartlar üstte, aksiyonlar (FAB: İşlem Ekle) başparmak erişim alanında konumlandırılır.
- **Tema Desteği:** Açık (Light) ve Koyu (Dark) tema tam uyumlu olmalı; renkler sabit `Colors.white` / `Colors.black` yerine `Theme.of(context).colorScheme` üzerinden alınmalıdır.

---

## 2. Renk ve Tipografi Sistemi

### 2.1 Semantik Finans Renkleri (`AppColors`)
| Anlam | Açık Tema Önerisi | Koyu Tema Önerisi | Kullanım Alanı |
| :--- | :--- | :--- | :--- |
| **Ana Marka (Primary)** | `#1B5E20` (Koyu Zümrüt Yeşili) | `#81C784` | Ana butonlar, aktif sekmeler, başlık vurguları |
| **İkincil (Secondary)** | `#00695C` (Petrol Yeşili) | `#4DB6AC` | İkincil rozetler, filtre çipleri |
| **Gelir (Income)** | `#2E7D32` | `#66BB6A` | Gelir tutarları (`+1.500,00 ₺`) |
| **Gider (Expense)** | `#C62828` | `#EF5350` | Gider tutarları (`-450,00 ₺`) |
| **Transfer** | `#1565C0` | `#64B5F6` | Hesaplar arası transferler |
| **Uyarı (Warning)** | `#EF6C00` | `#FFB74D` | Bütçe %80+ uyarısı, yaklaşan fatura |
| **Hata (Error)** | `colorScheme.error` | `colorScheme.error` | Form hataları, başarısız işlemler |

### 2.2 Tipografi Kuralları
- **Sayısal Hizalama (`tabularFigures`):** Tüm para tutarlarında ve bakiye listelerinde `FontFeature.tabularFigures()` kullanılır; böylece rakamlar alt alta düzgün hizalanır.
- **Hiyerarşi:**
  - Büyük Bakiye Başlığı: `displaySmall` / `headlineMedium` (Bold)
  - Ekran / Kart Başlığı: `titleLarge` / `titleMedium` (SemiBold)
  - Liste Öğesi Başlığı: `bodyLarge`
  - İkincil Tarih / Kategori Alt Bilgisi: `bodySmall` (`colorScheme.onSurfaceVariant`)

---

## 3. Responsive Tasarım Prensipleri
- **Öncelikli Hedef:** Android telefonlar (360dp – 430dp genişlik). Tablet/katlanabilir cihazlarda taşma (`RenderFlex overflow`) olmamalıdır.
- **Esnek Yerleşim Kuralları:**
  - Sabit piksel yükseklikleri yerine `Expanded`, `Flexible`, `Wrap` ve `LayoutBuilder` kullanılır.
  - Uzun metinler (kategori adı, işlem başlığı) `maxLines` + `TextOverflow.ellipsis` ile korunur.
  - Yatay kaydırma gerektirmeyen listelerde `ListView.builder`; form ekranlarında klavye açıldığında taşmayı önlemek için `SingleChildScrollView` + `SafeArea` kullanılır.
  - Breakpoint uyumu: `< 600dp` genişlikte `BottomNavigationBar`, `>= 600dp` tablet ekranlarda `NavigationRail` tercih edilir.

---

## 4. Form Validasyon Mesajları ve Kuralları
Tüm formlarda `GlobalKey<FormState>` ve `AutovalidateMode.onUserInteraction` kullanılır. Mesajlar kısa, net ve Türkçe olmalıdır:

| Alan | Kural | Standart Hata Mesajı |
| :--- | :--- | :--- |
| **E-posta** | Boş olamaz, geçerli e-posta formatı | `"Lütfen geçerli bir e-posta adresi girin."` |
| **Şifre** | En az 6 karakter (Firebase Auth alt sınırı) | `"Şifre en az 6 karakter olmalıdır."` |
| **Tutar** | Boş olamaz, sayısal ve `> 0` | `"Lütfen 0'dan büyük geçerli bir tutar girin."` |
| **Başlık / Ad** | Boş olamaz, en az 2 karakter | `"Bu alan en az 2 karakter olmalıdır."` |
| **Hesap / Kategori** | Seçim zorunlu | `"Lütfen bir hesap seçin."` / `"Lütfen bir kategori seçin."` |
| **Transfer Hedefi** | Kaynak ve hedef hesap aynı olamaz | `"Kaynak ve hedef hesap aynı olamaz."` |

---

## 5. Standart Durum Bileşenleri (`lib/widgets/`)

Her veri odaklı ekran aşağıdaki 3 ortak durum bileşenini kullanır:

1. **Loading State (`AppLoadingWidget`):**
   - Merkezi `CircularProgressIndicator` veya kart iskeleti (skeleton).
   - İşlem butonlarında yükleme sırasında çift tıklamayı önlemek için buton devre dışı bırakılır (`onPressed: null`) ve küçük spinner gösterilir.
2. **Error State (`AppErrorWidget`):**
   - Açıklayıcı ikon, kullanıcı dostu Türkçe hata mesajı ve zorunlu **"Tekrar Dene"** (`onRetry`) butonu içerir.
3. **Empty State (`AppEmptyWidget`):**
   - Duruma uygun ikon, net başlık, kısa açıklama ve (kullanıcının rolü izin veriyorsa) yönlendirici bir aksiyon butonu (ör. `"İlk İşlemini Ekle"`) içerir.

---

## 6. Erişilebilirlik (Accessibility)
- Tüm ikon butonlarında `tooltip` veya `Semantics(label: ...)` tanımlanır.
- Dokunma hedefleri (tap target) en az `48x48 dp` boyutunda tutulur.
- Renk körlüğü riskine karşı gelir/gider ayrımı yalnızca renkle değil, `+` / `-` işaretleri ve yön ikonlarıyla da desteklenir.

---

## 7. Rol Bazlı Dinamik Menü ve Bütçe Uyarı Metinleri
- **Rol Bazlı Navigasyon (`MainShellScreen` & `AppRouter`):**
  - `viewer`: Yalnızca Özet (Dashboard), İşlemler (salt okunur), Bütçeler & Limitler (salt okunur), Birikim Hedefleri (salt okunur) ve Raporlar/Bildirimler/Profil/Ayarlar ekranlarını görür. Harcama Onayları, Faturalar & Kurallar, Üye Yönetimi ve Denetim Kayıtları menüden gizlenir ve doğrudan route erişiminde yetki uyarısıyla Dashboard'a yönlendirilir.
  - `member`: Faturalar & Kurallar'da fatura ödeme ve Birikim Hedefleri'nde katkı ekleme aksiyonlarını kullanır; yeni kural/fatura/hedef/bütçe oluşturma butonları gizlenir. Harcama Onayları'nda yalnızca kendi gönderdiği talepleri görür; Denetim Kayıtları menüsü gizlidir.
  - `owner`: Çalışma alanındaki tüm modüllere, `+` aksiyonlarına, onay/ret kararlarına, üye/eşik yönetimine ve kendi alanının Denetim Kayıtlarına erişir.
  - `admin`: Üst/yan menüde ek olarak **Sistem & Rol Yönetimi** sekmesine erişir.
- **Dinamik Bütçe Uyarıları (`BudgetsScreen`):**
  - `0.80 <= ratio < 1.0`: `"Bütçe limitinin %${(ratio * 100).round()} seviyesine ulaşıldı."`
  - `ratio == 1.0`: `"Bütçe limitine tam olarak ulaşıldı!"`
  - `ratio > 1.0`: `"Bütçe limiti %${((ratio - 1.0) * 100).round()} (${formattedOverAmount}) aşıldı!"`
