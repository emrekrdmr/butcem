# Adım 11 — Çoklu Rol Mimarisi, Menü Ayrımı, İş Kuralları ve PDD Senkronizasyonu

## Uygulanan Prompt Özeti
Mevcut Flutter + Firebase mimarisini, çalışan 16 koleksiyonu ve 20 ekranı bozmadan; çoklu rol menü/route ayrımı, `admin` `roles` ve `households` yönetimi, üye ekleme kısıtı, çalışma alanı seçici, dinamik bütçe uyarı metinleri, tekrarlayan kural deterministik ID (`${rule.id}_${runDateKey}`) ve PDD doküman senkronizasyonu tamamlandı.

## Yapılan Değişiklikler

1. **Rol Bazlı Dinamik Menü ve Ekran Erişim Ayrımı:**
   - `lib/providers/finance_providers.dart`: `isGlobalAdminProvider` ve `isViewerProvider` eklendi.
   - `lib/core/routing/app_router.dart`: `viewer` rolü için `transactionForm`, `approvals`, `households`, `auditLogs`, `recurringBills` rotaları ve `member` rolü için `auditLogs` rotası `?denied=1` yetki uyarısıyla Dashboard'a yönlendirilecek şekilde korundu.
   - `lib/screens/main_shell_screen.dart`:
     - `viewer` için Planlama'da `Faturalar & Kurallar`, Daha Fazla'da `FİNANS`, `Harcama Onayları`, `Bütçe Alanı & Üyeler` ve `Denetim Kayıtları` gizlendi.
     - `isGlobalAdmin` için `NavigationBar`/`NavigationRail` üzerine **"Sistem" / "Sistem & Rol"** sekmesi eklendi ve `roles` boşsa otomatik seed tetiklemesi bağlandı.
     - `permissionDenied` durumunda kullanıcıya `SnackBar` ile yetki uyarısı gösterildi.
   - `lib/screens/dashboard/dashboard_screen.dart`: `viewer` için hızlı aksiyon çipleri gizlendi; hero karta birden fazla çalışma alanı olduğunda **Alan Değiştir** seçicisi eklendi.
   - `lib/screens/approvals/expense_approvals_screen.dart`: `member` rolünün yalnızca kendi gönderdiği onay taleplerini (`requestedBy == uid`) görmesi sağlandı.

2. **`admin` Rolü, `roles` Koleksiyonu ve Çalışma Alanı Özeti:**
   - `lib/repositories/role_admin_repository.dart`: `updateRole(...)` ve `fetchAllHouseholdsSummary()` (`AdminHouseholdSummary` ile üye/işlem sayıları) eklendi.
   - `lib/providers/governance_providers.dart`: `auditLogsProvider` `isGlobalAdmin` için tüm sistem kayıtlarını (`__all__`) okuyacak şekilde güncellendi; `allHouseholdsSummaryProvider` eklendi.
   - `lib/screens/admin/admin_audit_screen.dart`: `owner` için yalnızca aktif alanın `Denetim Kayıtları`, `globalRole == 'admin'` için 3 sekmeli (**Denetim Kayıtları**, düzenlenebilir **Rol Tanımları**, **Çalışma Alanları**) **Sistem & Rol Yönetimi** görünümü kuruldu.

3. **Üye Ekleme Kısıtı ve Çalışma Alanı Geçişi:**
   - `lib/screens/household/household_management_screen.dart`: Üye ekleme dialogunda ve üye rol dropdown'ında yalnızca `member` ve `viewer` rolleri bırakıldı (`owner` kaldırıldı).
   - `firestore.rules`: `household_members` `create` ve `update` kurallarında kurucu (`households.ownerId == request.auth.uid`) dışındaki üye atamalarında `role in ['member', 'viewer']` şartı zorunlu kılındı.

4. **Dinamik Bütçe Uyarı Metni ve Tekrarlayan Kural Deterministik ID:**
   - `lib/core/utils/planning_calculator.dart`: `buildBudgetAlertText(...)` eklendi ve `buildRecurringTransactionDocId(...)` doğrudan `${ruleId}_${runDateKey}` formatına getirildi.
   - `lib/screens/budgets/budgets_screen.dart`: Dinamik uyarı metinleri `buildBudgetAlertText` üzerinden bağlandı.

5. **PDD Dokümantasyonu Senkronizasyonu:**
   - `docs/04-database-design.md`, `docs/05-ui-ux-guidelines.md`, `docs/06-authentication-authorization.md` ve `docs/modules/governance-and-reporting.md` güncellendi.
