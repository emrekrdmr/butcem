# Modules / Planning — Temel Yapı (`base.md`)

## Modül Özeti
Bu dosya; bütçeler (`budgets`), fatura ödeme (`runTransaction`), tekrarlayan kurallar (`recurring_rules`, Spark lazy sync) ve birikim hedeflerinin birebir ham promptlarını içerir.

- **İçerdiği Promptlar:** #8, #11, #22, #26, #27, #30, #31, #33

---

### Prompt #8 — Birebir Ham Metin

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

### Prompt #22 — Birebir Ham Metin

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

### Prompt #33 — Birebir Ham Metin

## **otuzüç:Mevcut Bütçem projesinde (16 koleksiyon, 20 ekran, 82 test) mimariyi bozmadan sadece şu 2 küçük son cilayı yap:**



**1. `firestore.rules` içinde `bills` `allow update` kuralındaki `member` ödeme geçişine (`status == 'paid'`) bağlı işlemin `accountId == request.resource.data.accountId` ve `approvalStatus == 'approved'` olmasını da ekle.**

**2. Ardından kodlarda başka değişiklik yapmadan proje kök dizininde `.dart\_tool`, `build`, `.git`, `android/.gradle`, `android/app/.cxx`, `windows/flutter/ephemeral` ve `linux/flutter/ephemeral` klasörlerini dışarıda bırakarak proje üst dizininde tertemiz bir `..\\butcem\_teslim.zip` oluştur.**

---
