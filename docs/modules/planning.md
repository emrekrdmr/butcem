# Modül 3: Planlama (Bütçeler, Faturalar, Tekrarlayan Kurallar ve Birikim Hedefleri)

## 1. Modülün Amacı
Kullanıcıların kategori bazlı aylık harcama limitleri (`budgets`) belirlemesini, yaklaşan/geciken faturaları (`bills`) ve tekrarlayan gelir/gider kurallarını (`recurring_rules`) yönetmesini, ayrıca birikim hedeflerine (`savings_goals`, `goal_contributions`) düzenli katkı yaparak ilerleme izlemesini sağlar.

---

## 2. Kapsanan Ekranlar (19 Ekranın 10–12'si)
10. `BudgetsScreen` (`/budgets`): Dönem (`yyyy-MM`) seçimi, toplam harcanan/limit özeti, %80 ve %100 eşik uyarıları.
11. `RecurringBillsScreen` (`/recurring-bills`): Faturalar (ödeme işaretleme) ve Tekrarlayan Kurallar (aktif/pasif + manuel senkronizasyon).
12. `SavingsGoalsScreen` (`/goals`): Birikim hedefleri, ilerleme çubuğu, katkı ekleme ve katkı geçmişi (`goal_contributions`).

---

## 3. Spark Plan ve *On-App-Open / Lazy Sync* Mimarisi (Dürüst Teknik Not)
Bu projede Firebase **Spark (ücretsiz) planı** kullanıldığı için Cloud Functions (Blaze) veya sunucu tarafı cron job bulunmamaktadır. Bu nedenle:
1. **Zamanlama:** `PlanningSyncService.syncAll()`, yetkili bir kullanıcı (`owner`, `admin`, `member`) uygulamayı açtığında (`MainShellScreen`) veya manuel olarak **"Şimdi Senkronize Et"** butonuna bastığında çalışır.
2. **Idempotency ve Mükerrer Kayıt Önleme:**
   - Her tekrarlayan kural çalıştırması için `idempotencyKey = "{ruleId}_{yyyy-MM-dd}"` ve deterministik işlem doküman ID'si `rec_{ruleId}_{yyyy-MM-dd}` üretilir.
   - `FirebaseFirestore.runTransaction` içinde `txRef` varlığı ve `rule.nextRunAt <= now` şartı atomik kontrol edilir; böylece aynı kural iki cihazda aynı anda tetiklense bile mükerrer işlem oluşmaz.
   - Uzun süre açılmama durumunda kota koruması için tek seferde en fazla 12 dönem *catch-up* uygulanır.
3. **Gecikmiş Faturalar ve Bütçe Uyarıları:**
   - Son ödeme tarihi bugünden önce olup `unpaid` kalan faturalar `overdue` olarak işaretlenir.
   - Bütçe limitinin `%80` veya `%100`'üne ulaşan kayıtlar için deterministik bildirim ID'si (`budget_{budgetId}_80`, `budget_{budgetId}_100`, `bill_overdue_{billId}`) ile `notifications` dokümanı oluşturulur; aynı dönem ve eşik için tekrar bildirim üretilmez.

---

## 4. Atomik Veri Tutarlılığı
- **Gider İşlemi ↔ Bütçe Bağlantısı:** Bütçe doküman ID'si `{householdId}_{yyyy-MM}_{categoryId}` formatındadır; `TransactionRepository` gider ekleme/güncelleme/silme sırasında eşleşen bütçenin `spentMinor` alanını aynı `runTransaction` içinde günceller.
- **Fatura Ödeme (`markBillAsPaid`):** Tek `runTransaction` içinde faturayı `paid` yapar, gerçek gider işlemi oluşturur, hesap bakiyesini düşer ve bütçe `spentMinor` değerini artırır.
- **Hedefe Katkı (`addContribution`):** Tek `runTransaction` içinde `goal_contributions` kaydı ekler, `savings_goals.currentAmountMinor` değerini artırır, seçilen hesabın bakiyesini düşer ve hedef tutara ulaşıldıysa `status: completed` yapar.

---

## 5. Rol Kuralları
- **`viewer`:** Tüm planlama ekranlarını yalnızca okuyabilir; ekleme, düzenleme, silme, fatura ödeme, katkı ekleme ve senkronizasyon aksiyonları gizlenir.
- **`member`:** Fatura "Ödendi İşaretle", birikim hedefine "Katkı Ekle" ve senkronizasyon işlemlerini yapabilir; bütçe/kural/fatura/hedef oluşturma ve silme yalnızca `owner`/`admin` yetkisindedir.
