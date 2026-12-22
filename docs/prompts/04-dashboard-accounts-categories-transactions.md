# Prompt 04 - Modül 2: Çekirdek Finans (Ekran 4–9)

## Uygulanan Prompt Özeti
- **Hedef:** Gerçek Cloud Firestore ve `FirebaseFirestore.runTransaction` ile `AccountRepository`, `CategoryRepository`, `TransactionRepository`, `finance_providers.dart`, Material 3 `MainShellScreen` ve 6 gerçek finans ekranını (Ekran 4–9) oluşturmak.
- **Dürüstlük Kuralı:** Sahte işlem eklenmedi; parasal hesaplamalar yalnızca `int` ile yapıldı; `viewer` rolü için yazma aksiyonları kapatıldı.

---

## Uygulanan Değişiklikler Özeti

1. **Çekirdek Hesaplama ve Yardımcılar:**
   - `lib/core/utils/balance_calculator.dart`: Gelir/gider/transfer delta, güncelleme/silme geri alma ve `DashboardSummary` hesaplama sınıfı.
   - `lib/core/utils/finance_ui_helpers.dart`: Türkçe etiket, tarih ve renk yardımcıları.
2. **Repository Katmanı (`lib/repositories/`):**
   - `account_repository.dart`, `category_repository.dart`, `transaction_repository.dart`.
3. **Provider Katmanı (`lib/providers/finance_providers.dart`):**
   - `accountsProvider`, `categoriesProvider`, `transactionsProvider`, `transactionFilterProvider`, `filteredTransactionsProvider`, `dashboardSummaryProvider`, `hideBalancesProvider`, rol yetki provider'ları.
4. **Ekranlar ve Router (`lib/screens/`, `lib/core/routing/app_router.dart`):**
   - `main_shell_screen.dart` (Özet, İşlemler, Plan yer tutucusu, Daha Fazla).
   - `dashboard_screen.dart`, `transaction_list_screen.dart`, `transaction_form_screen.dart`, `transaction_detail_screen.dart`, `accounts_screen.dart`, `categories_screen.dart`.
5. **Dokümantasyon ve Testler:**
   - `docs/modules/core-finance.md`
   - `test/core/balance_calculation_test.dart`, `test/screens/transaction_form_test.dart`.
