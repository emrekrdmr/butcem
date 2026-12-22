# Prompt 05 - Modül 3: Planlama (Ekran 10–12)

## Uygulanan Prompt Özeti
- **Hedef:** Gerçek Cloud Firestore, `runTransaction` ve Spark plana uygun idempotent *on-app-open* senkronizasyon ile Bütçeler (`budgets`), Faturalar & Tekrarlayan Kurallar (`bills`, `recurring_rules`) ve Birikim Hedefleri (`savings_goals`, `goal_contributions`) modülünü oluşturmak.
- **Dürüstlük Kuralı:** Sahte veri yok; tüm parasal alanlar `int`; `viewer` rolüne tüm yazma aksiyonları kapalı.

---

## Uygulanan Değişiklikler Özeti

1. **Hesaplama & Servis Katmanı:**
   - `lib/core/utils/planning_calculator.dart`: Dönem anahtarı, deterministik bütçe ID, %80/%100 eşik seviyesi, `nextRunAt` tarih ilerletme, `idempotencyKey` ve hedef tamamlama kontrolleri.
   - `lib/services/planning_sync_service.dart`: Spark plan *lazy/on-app-open* senkronizasyonu (`recurring_rules`, `overdue` faturalar, %80/%100 bütçe bildirimleri).
2. **Repository & Provider Katmanı:**
   - `budget_repository.dart`, `recurring_rule_repository.dart`, `bill_repository.dart`, `savings_goal_repository.dart` oluşturuldu.
   - `transaction_repository.dart` gider ekleme/güncelleme/silme sırasında eşleşen bütçenin `spentMinor` alanını atomik güncelleyecek şekilde genişletildi.
   - `lib/providers/planning_providers.dart` oluşturuldu.
3. **Ekranlar & Yönlendirme:**
   - `budgets_screen.dart`, `recurring_bills_screen.dart`, `savings_goals_screen.dart` oluşturuldu.
   - `main_shell_screen.dart` içindeki Plan sekmesi gerçek planlama hub'ına bağlandı ve açılışta otomatik senkronizasyon eklendi.
   - `app_router.dart` içine `/budgets`, `/recurring-bills`, `/goals` rotaları eklendi.
4. **Dokümantasyon ve Testler:**
   - `docs/modules/planning.md`, `test/core/planning_logic_test.dart`, `test/screens/planning_screens_test.dart`.
