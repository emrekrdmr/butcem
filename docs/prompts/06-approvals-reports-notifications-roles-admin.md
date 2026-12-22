# Prompt 06 - Modül 4: Onaylar, Bildirimler, Raporlar ve Yönetim (Ekran 13–19)

## Uygulanan Prompt Özeti
- **Hedef:** Gerçek Cloud Firestore verisiyle Harcama Onayları, Raporlar, Bildirimler, Çalışma Alanı/Üye/Rol Yönetimi, Profil, Ayarlar ve Denetim/Roller ekranlarını (Ekran 13–19) tamamlayarak projeyi 19/19 ekran ve 16/16 koleksiyon seviyesine ulaştırmak.
- **Dürüstlük Kuralı:** Sahte veri yok; raporlar gerçek `transactions` verisinden hesaplandı; rol kontrolleri UI, router ve `firestore.rules` katmanlarında tutarlı uygulandı.

---

## Uygulanan Değişiklikler Özeti

1. **Raporlama Hesaplayıcısı & `firestore.rules`:**
   - `lib/core/utils/reporting_calculator.dart` oluşturuldu.
   - `firestore.rules` içinde `users` koleksiyonuna tekil e-posta araması için `allow list: if isSignedIn() && (isGlobalAdmin() || request.query.limit <= 1);` eklendi.
2. **Repository & Provider Katmanı:**
   - `expense_approval_repository.dart`, `notification_repository.dart`, `household_repository.dart`, `role_admin_repository.dart`, `settings_profile_repository.dart` oluşturuldu.
   - `lib/providers/governance_providers.dart` oluşturuldu ve `lib/main.dart` içinde `appThemeModeProvider` canlı tema yönetimine bağlandı.
3. **7 Ekran (Ekran 13–19) & Navigasyon:**
   - `expense_approvals_screen.dart`, `reports_screen.dart`, `notifications_screen.dart`, `household_management_screen.dart`, `profile_screen.dart`, `settings_screen.dart`, `admin_audit_screen.dart` oluşturuldu.
   - `main_shell_screen.dart` (Daha Fazla sekmesi + okunmamış bildirim rozeti) ve `app_router.dart` (tüm rotalar + `/audit-logs` rol guard) güncellendi.
4. **Dokümantasyon ve Testler:**
   - `docs/modules/governance-and-reporting.md`
   - `test/core/governance_logic_test.dart`, `test/screens/governance_screens_test.dart`.
