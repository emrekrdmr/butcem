# Modül 1: Kimlik Doğrulama ve Çalışma Alanı Kurulumu (Authentication)

## 1. Modülün Amacı
Kullanıcıların Firebase Authentication (E-posta/Şifre) ile güvenli bir şekilde kayıt olmalarını, giriş yapmalarını, şifrelerini sıfırlamalarını ve oturum açtıklarında otomatik olarak kişisel bütçe çalışma alanı (`household`) ile yetkilendirilmelerini sağlar.

---

## 2. Kullanılan Veri Modelleri ve Koleksiyonlar
- `users/{uid}` (`UserModel`): Kullanıcı profil bilgileri ve son aktif `activeHouseholdId`.
- `app_settings/{uid}` (`AppSettingsModel`): Tema, dil ve bildirim tercihleri.
- `households/{autoId}` (`HouseholdModel`): Kayıt sırasında oluşturulan ilk `"Kişisel Bütçem"` (`type: personal`) çalışma alanı.
- `household_members/{householdId}_{uid}` (`HouseholdMemberModel`): Kullanıcının ilgili çalışma alanındaki `owner` rolü ve `active` üyelik kaydı.
- `audit_logs/{autoId}` (`AuditLogModel`): Kayıt ve ilk çalışma alanı oluşturma denetim kaydı.

---

## 3. İş Kuralları
1. **Atomik İlk Kurulum (`WriteBatch`):** `AuthRepository.register` metodu FirebaseAuth kullanıcısı oluşturulduktan sonra 5 koleksiyona (`users`, `app_settings`, `households`, `household_members`, `audit_logs`) tek bir `WriteBatch` ile atomik yazım yapar.
2. **Doküman ID Standardı:** `household_members` doküman ID'si `{householdId}_{userId}` formatındadır; `firestore.rules` içindeki `memberDocPath` doğrulamasıyla birebir uyumludur.
3. **Oturum Koruyucusu (Route Guard):** `appRouterProvider`, `authStateProvider` akışını dinler; oturumsuz kullanıcıyı `/login` rotasına, oturumlu kullanıcıyı `/dashboard` (`HomeShellPlaceholderScreen`) rotasına otomatik yönlendirir.
4. **Sahte Veri Yoktur:** Firebase başlatılamazsa uygulama çökmez; `ErrorView` ile gerçek başlatma hatası gösterilir.

---

## 4. Güvenlik Gereksinimleri
- Tüm giriş/kayıt/çıkış/şifre sıfırlama işlemleri doğrudan `FirebaseAuth` SDK üzerinden yapılır.
- Yeni kayıtta `users.globalRole` yalnızca `'user'` olabilir (`firestore.rules` zorlaması).
- `household_members` oluşturma kuralı `memberId == householdId + '_' + userId` formatını sunucu tarafında doğrular.

---

## 5. Hata Yönetimi
- `FirebaseAuthException` ve `FirebaseException` hataları `FirebaseErrorMapper.fromCode` ile Türkçe `AppException` türlerine dönüştürülür (`invalid-email`, `user-not-found`, `wrong-password`, `email-already-in-use`, `weak-password`, `too-many-requests`, `unavailable` vb.).
- Form alanlarında `Validators.email`, `Validators.password`, `Validators.requiredText` ile anlık Türkçe doğrulama sağlanır.

---

## 6. Test Senaryoları
- `LoginScreen`: Boş/geçersiz e-posta ve kısa şifre girişinde Türkçe validasyon mesajları görüntülenir; hatalı girişte controller `AsyncError` ürettiğinde `SnackBar` ile hata mesajı gösterilir.
- `RegisterScreen`: Ad Soyad, e-posta ve şifre validasyonları doğrulanır; başarısız kayıtta hata mesajı gösterilir.
- `ButcemApp`: Firebase yapılandırması başarısız olduğunda `ErrorView` ile dürüst hata ekranı açılır.
