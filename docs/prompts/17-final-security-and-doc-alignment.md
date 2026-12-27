# Adım 17 — Final Güvenlik Sıkılaştırması, İş Akışı ve PDD Doküman Eşitlemesi

## Uygulanan Prompt Özeti
Mevcut Bütçem projesinde (16 koleksiyon, 20 ekran, 4 rol: `admin`, `owner`, `member`, `viewer`) mimariyi bozmadan ve harici bağımlılık eklemeden, son teknik denetim raporundaki gerçek güvenlik, iş akışı ve doküman tutarsızlıklarının (`R-01`, `R-02`, `R-03`, `R-07`, `R-10`, `R-11`, `R-13`, `R-14`, `R-15`) tek seferde kapatılması.

## Değiştirilen Dosyalar

1. **`firestore.rules`:**
   - **R-01 (Global Admin Finansal İzolasyonu):** `isHouseholdMember` ve `hasHouseholdRole` fonksiyonlarına `!isGlobalAdmin()` şartı eklendi; `household_members` `allow create` kuralında global admin'in kendi UID'sini (`request.resource.data.userId == request.auth.uid`) herhangi bir haneye üye olarak eklemesi engellendi.
   - **R-02 (Owner Üyelik Silme Kilidi):** `household_members` `allow delete` kuralına `resource.data.role != 'owner'` şartı eklendi.
   - **R-07 (Onay Bildirimi İzni):** `notifications` `allow create` kuralında kendi bildirimine ek olarak hane `owner` rolünün onay/ret kararı bildirimi (`type in ['approval_update', 'approval_approved', 'approval_rejected']` ve hedef kullanıcının o hanenin aktif üyesi olması şartıyla) oluşturabilmesine izin verildi.
   - **R-13 (`users` Alan & Aktif Hane Kilidi):** `users` `allow update` kuralında `uid`, `email`, `globalRole` ve `createdAt` alanları değiştirilemez kılındı; `activeHouseholdId` değişikliğinde `household_members/{activeHouseholdId}_{userId}` aktif üyelik kontrolü eklendi.

2. **Uygulama Mantığı & Rol Sınırları:**
   - `lib/repositories/expense_approval_repository.dart`: `decideApproval()` içinde ters yazılmış `latestApproval.requestedBy == reviewerId` koşulu kaldırıldı; `buildDecisionNotification(...)` ile talep sahibine (`latestApproval.requestedBy`) onay/ret bildirimi üretimi sağlandı.
   - `lib/screens/main_shell_screen.dart` & `lib/core/routing/app_router.dart`: `isGlobalAdmin` oturumunda finansal sekmeler (`Özet`, `İşlemler`, `Plan`) ve finansal/hane içi rotalar gizlenip engellendi; global admin yalnızca Sistem/Denetim yönetim ekranına erişir.
   - `lib/providers/planning_providers.dart`: `PlanningSyncController.syncNow()` içinden global admin çıkarılarak yalnızca aktif hanenin `owner` rolüyle sınırlandı.
   - `lib/repositories/role_admin_repository.dart`, `lib/providers/finance_providers.dart`, `lib/screens/admin/admin_audit_screen.dart`: `seedDefaultRoles` içindeki `member` izinlerine `'finance.read'` eklendi; `hasPermissionProvider` açık boş izin listesi (`[]`) ile yüklenmemiş doküman durumunu ayırdı; `AdminAuditScreen` içinde rol izinleri kataloğunun uygulama içi arayüz politikasını yönettiği ve backend sınırlarının `firestore.rules` tarafından korunduğu belirtildi.

3. **PDD Dokümanları & Testler:**
   - `docs/04-database-design.md`, `docs/modules/authentication.md`, `docs/06-authentication-authorization.md`, `docs/12-requirement-traceability.md` ve `README.md` güncellendi.
   - `test/screens/role_rbac_e2e_test.dart`: `ExpenseApprovalRepository.buildDecisionNotification`, `hasPermissionProvider` açık boş liste (`[]`) davranışı ve global admin shell izolasyonu testleri eklendi.

## Gerçek Test ve Analiz Çıktıları
- **`flutter analyze`:** `No issues found! (ran in 13.8s)`
- **`flutter test`:** `00:17 +80: All tests passed!`
