# Prompt 09 - Gerçek Telefon Testi (TECNO CK6n / Koyu Tema) Düzeltmeleri

## Tespit Edilen Bulgular
1. **`TransactionListScreen` `DropdownButton` Assertion Hatası:** Filtrede seçili olan `accountId` veya `categoryId` değerinin mevcut listede bulunmaması (ör. silinmiş hesap veya çalışma alanı değişimi) durumunda `DropdownButtonFormField` assertion fırlatıyordu.
2. **Koyu Tema `LoadingView` Kontrastı:** Koyu temada `CircularProgressIndicator` sönük görünüyordu.
3. **`RecurringBillsScreen` Başlık Taşması:** Küçük telefon ekranında `Faturalar & Tekrarlayanlar` başlığı `...` ile kesiliyordu.

---

## Uygulanan Düzeltmeler
1. **`FinanceUiHelpers.dedupeById` & `safeDropdownValue`:**
   - `TransactionListScreen`, `TransactionFormScreen`, `BudgetsScreen`, `RecurringBillsScreen`, `SavingsGoalsScreen` ve `ExpenseApprovalsScreen` içindeki tüm dinamik dropdown'lar ID tekilleştirmesi ve güvenli `value` kontrolüyle korundu.
   - `TransactionFilterNotifier.build()` içinde `ref.watch(activeHouseholdIdProvider)` izlenerek çalışma alanı değiştiğinde eski filtrenin otomatik sıfırlanması sağlandı.
2. **Koyu Tema ve Başlık İyileştirmeleri:**
   - `lib/widgets/loading_view.dart`: Yüksek kontrastlı `primary` halka, `strokeWidth: 3.5` ve `backgroundColor` eklendi.
   - `lib/screens/bills/recurring_bills_screen.dart`: `AppBar` başlığı `Faturalar & Kurallar` olarak kısaltıldı.
3. **Test:**
   - `test/screens/transaction_form_test.dart` içine `TransactionListScreen` için listede olmayan `accountId` / `categoryId` çökmeme testi eklendi.
