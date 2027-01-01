# Rules — Firestore Security Rules & Denetim/İndeksler

## Modül Özeti
Bu dosya; 16 koleksiyonluk `firestore.rules` kuralları, denetim (audit) raporları, Spark plan sınırları ve `firestore.indexes.json` iyileştirmelerinin birebir ham promptlarını içerir.

- **İçerdiği Promptlar:** #2, #6, #10, #11, #12, #16, #19, #20, #21, #24, #25, #26, #27, #28, #29, #30, #31, #32, #33, #34

---

### Prompt #2 — Birebir Ham Metin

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

### Prompt #10 — Birebir Ham Metin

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

---

### Prompt #11 — Birebir Ham Metin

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

---

### Prompt #12 — Birebir Ham Metin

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

---

### Prompt #16 — Birebir Ham Metin

## onaltı:Kök neden %100 bulundu! `TransactionRepository` henüz var olmayan bir `budgets/{budgetId}` dokümanında `transaction.get(ref)` çağırıyor. `firestore.rules` içindeki `budgets` `allow read` kuralı `resource == null` kontrolü olmadan `resource.data.householdId` okuduğu için Firestore kuralı `permission-denied` fırlatıyor!



Yapılacaklar:

1\. `firestore.rules` içindeki `budgets` kuralında `allow read` yerine güvenli şekilde ayır:

&#x20;  - `allow get: if isSignedIn() \&\& (resource == null || isGlobalAdmin() || isHouseholdMember(resource.data.householdId));`

&#x20;  - `allow list: if isGlobalAdmin() || isHouseholdMember(resource.data.householdId);`

&#x20;  (Aynı `resource == null` riski `transaction.get()` veya `doc().get()` yapılan başka koleksiyonlarda — ör. `recurring\_rules` / `notifications` / `users` / `expense\_approvals` — var mı hızlıca kontrol et!)

2\. `STEP 0`, `STEP 0.5`, `STEP 1–4` geçici debug loglarını temizle (isteğe bağlı olarak `kDebugMode` içindeki kısa `TX ERROR` logu kalabilir).

3\. `flutter analyze` ve `flutter test` çalıştır.

4\. `docs/prompts/07-audit-fixes-and-polish.md` içine bu kesin kök nedeni ve düzeltmeyi kaydet.

---

### Prompt #19 — Birebir Ham Metin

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

---

### Prompt #20 — Birebir Ham Metin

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

---

### Prompt #21 — Birebir Ham Metin

## yirmibir:Mevcut proje dizinini tara ve hiçbir dosyayı değiştirmeden bana şu 4 maddelik kısa teknik envanter raporunu çıkar:



1\. Firestore Koleksiyonları: Kod içinde aktif kullanılan tüm Firestore koleksiyonlarının tam listesini ve toplam sayısını yaz.

2\. Ekranlar (Screens): `lib/` altında yer alan tüm ekran (Screen/Page) dosyalarının tam listesini ve toplam sayısını yaz.

3\. Rol \& Yetki Yapısı: Kodda ve `firestore.rules` dosyasında tanımlı rolleri (`owner`, `member`, `viewer` vb.) ve her rolün tam olarak hangi işlemleri yapabildiğini/yapamadığını özetle.

4\. PDD Dokümanları: Proje kök dizininde `docs/` (veya benzeri) klasörü altında şu an hangi `.md` veya `.txt` dokümanları mevcut, listele.

---

### Prompt #24 — Birebir Ham Metin

## yirmidört:Kod mimarisine, mevcut 16 koleksiyona, 20 ekrana ve geçen 73 teste dokunmadan; projenin PDD dokümantasyonunu ve sunum hazırlığını tamamlamak için şu 3 doküman güncellemesini yap:



1\. Gereksinim İzlenebilirlik Matrisi (`docs/12-requirement-traceability.md`):

&#x20;  - PDD standardı gereği projedeki tüm fonksiyonel (FR-001 – FR-020) ve fonksiyonel olmayan (NFR-001 – NFR-010) gereksinimleri; ilgili Modül, Ekran (`lib/screens/`), Firestore Koleksiyonu, Güvenlik Kuralı (`firestore.rules`) ve Test Dosyası (`test/`) ile eşleştiren kapsamlı bir izlenebilirlik tablosu oluştur.



2\. Kapsam Sınırları ve 4 Rol Yetki Matrisi Güncellemesi (`docs/01-project-overview.md` \& `docs/06-authentication-authorization.md`):

&#x20;  - `docs/01-project-overview.md` içine net bir "Sistem Kapsamı (Dahil / Hariç)" tablosu ekle (gerçek banka API bağlantısı veya otomatik para çekme olmadığının, manuel ve çok kullanıcılı ortak bütçe/onay mekanizmasına dayandığının açıkça belirtilmesi).

&#x20;  - `docs/06-authentication-authorization.md` ve `docs/prompts/13-final-pdd-traceability-and-delivery.md` dosyalarında 4 rolün (`admin`, `owner`, `member`, `viewer`) güncel yetki matrisini ve `cancelled` talep iptal kuralını son haliyle doğrula.



3\. Proje Kök `README.md` Sunum ve Kurulum Rehberi:

&#x20;  - `README.md` dosyasını; Proje Özeti, Teknolojik Altyapı (Flutter + Firebase Auth \& Firestore), 16 Koleksiyon Özeti, 20 Ekran Listesi, 4 Katmanlı Rol Yapısı (`admin`, `owner`, `member`, `viewer`), PDD Dokümantasyon Haritası (`docs/`) ve Kurulum/Test (`flutter test`, `firebase deploy --only firestore:rules`) komutlarını içerecek şekilde temiz ve sunuma hazır hale getir.

---

### Prompt #25 — Birebir Ham Metin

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

---

### Prompt #26 — Birebir Ham Metin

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

---

### Prompt #27 — Birebir Ham Metin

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

---

### Prompt #28 — Birebir Ham Metin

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

---

### Prompt #29 — Birebir Ham Metin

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

---

### Prompt #30 — Birebir Ham Metin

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

---

### Prompt #31 — Birebir Ham Metin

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

---

### Prompt #32 — Birebir Ham Metin

## **otuziki:Mevcut Bütçem projesinde kodlarda hiçbir değişiklik yapmadan, proje kök dizininde `.dart\_tool`, `build`, `.git` ve `android/app/.cxx` klasörlerini dışarıda bırakarak proje üst dizininde temiz bir `..\\butcem\_teslim.zip` teslim arşivi oluştur ve oluşturulan dosyanın tam yolunu ile boyutunu (MB) raporla.**

---

### Prompt #33 — Birebir Ham Metin

## **otuzüç:Mevcut Bütçem projesinde (16 koleksiyon, 20 ekran, 82 test) mimariyi bozmadan sadece şu 2 küçük son cilayı yap:**



**1. `firestore.rules` içinde `bills` `allow update` kuralındaki `member` ödeme geçişine (`status == 'paid'`) bağlı işlemin `accountId == request.resource.data.accountId` ve `approvalStatus == 'approved'` olmasını da ekle.**

**2. Ardından kodlarda başka değişiklik yapmadan proje kök dizininde `.dart\_tool`, `build`, `.git`, `android/.gradle`, `android/app/.cxx`, `windows/flutter/ephemeral` ve `linux/flutter/ephemeral` klasörlerini dışarıda bırakarak proje üst dizininde tertemiz bir `..\\butcem\_teslim.zip` oluştur.**

---

### Prompt #34 — Birebir Ham Metin

## **otuzdört:Mevcut Bütçem projesinde ekran görüntüleri ve debug loglarında tespit edilen şu iki hatayı düzelt:**



**1. Yeni Çalışma Alanı Oluşturma `PERMISSION\_DENIED` Hatası (`firestore.rules` \& `HouseholdRepository`):**

&#x20;  **- `HouseholdRepository.createHousehold` (ve varsa diğer çalışma alanı oluşturma/başlatma) metodunun Firestore batch içinde yazdığı tüm dokümanları (`households`, `household\_members`, `audit\_logs` vb.) ve gönderdiği `entityType` / `action` değerlerini incele.**

&#x20;  **- `firestore.rules` içinde `audit\_logs` `allow create` kuralının yeni oluşturulan bir `householdId` için başarısız olmaması için: yeni oluşturulan çalışma alanı audit kaydında `getAfter(/databases/$(database)/documents/households/$(request.resource.data.householdId)).data.ownerId == request.auth.uid` durumuna izin ver ve `createHousehold` içindeki `entityType` / `action` değerlerinin `firestore.rules` beyaz listesiyle birebir eşleşmesini sağla.**



**2. Aktif Alan Üyeleri Listesinde `userId` Yerine Kullanıcı Adı/E-postası Gösterimi (`HouseholdManagementScreen`):**

&#x20;  **- `HouseholdManagementScreen` içinde \*\*Aktif Alan Üyeleri\*\* listesinde ham `member.userId` (`eWujabCGMG...`) göstermek yerine `users/{member.userId}` dokümanından kullanıcının `displayName` (yoksa `email` veya fallback olarak kısa UID) bilgisini çekip göster (mevcut kullanıcının yanında `(Siz)` etiketi korunsun).**

&#x20;  **- `firestore.rules` içinde `users/{userId}` `allow get` kuralının oturum açmış kullanıcıların kendi çalışma alanlarındaki diğer üyelerin temel profil bilgilerini (`displayName`, `email`) okuyabilmesine izin verdiğini doğrula.**



**3. Doğrulama:**

&#x20;  **- Değişikliklerden sonra `flutter analyze` ve `flutter test` çalıştırıp tüm testlerin geçtiğini doğrula.**

---
