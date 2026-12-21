# Prompt 01 - Proje İskeleti ve PDD Temel Dokümantasyonu

## Uygulanan Prompt Özeti
- **Hedef:** "Bütçem" isimli bireysel + ortak/aile bütçe yönetimi mobil uygulamasının sıfırdan PDD (Prompt Driven Development) yaklaşımıyla kurulumu.
- **Kapsam Sınırı:** Bu adımda yalnızca Flutter proje iskeleti, klasör yapısı, temel PDD dokümantasyonu (`docs/01`–`06`) ve `README.md` oluşturulmuştur. Uygulama ekranları, modeller ve Firebase bağlantısı henüz kodlanmamıştır.
- **Mimari Kısıtlar:**
  - Backend: Firebase Authentication + Cloud Firestore + Firestore Security Rules (Spark ücretsiz plan; Cloud Functions yok).
  - Mevcut `.git` deposu ve uzak repo bağlantısı korunur.

---

## Uygulanan Değişiklikler Özeti

1. **Flutter Proje İskeleti:**
   - `flutter create . --project-name butcem --org com.emrekarademir` ile proje iskeleti oluşturuldu.
2. **Klasör Yapısı:**
   - `docs/modules/` ve `docs/prompts/` dizinleri oluşturuldu.
   - `lib/core/{constants,theme,utils,errors,routing}/`, `lib/{models,services,repositories,providers,screens,widgets}/` dizinleri `.gitkeep` ile oluşturuldu.
3. **PDD Dokümantasyonu:**
   - `docs/01-project-overview.md`: Proje amacı, bireysel + `household` yaklaşımı, teknoloji yığını ve Spark plan dürüst teknik notu.
   - `docs/02-functional-requirements.md`: 19 ekran/modül envanteri, rol erişimleri, Loading/Error/Empty durumları ve navigasyon akışı.
   - `docs/03-technical-architecture.md`: 5 katmanlı mimari, Riverpod (`flutter_riverpod`) seçimi ve gerekçesi, hata yönetimi ve kodlama standartları.
   - `docs/04-database-design.md`: 16 Firestore koleksiyonunun tam şeması, ilişkileri, CRUD izinleri, bileşik indeksleri ve `runTransaction`/`WriteBatch` kuralları.
   - `docs/05-ui-ux-guidelines.md`: Material 3, renk/tipografi sistemi, responsive kurallar, form validasyonu ve standart durum bileşenleri.
   - `docs/06-authentication-authorization.md`: 4 rol (`admin`, `owner`, `member`, `viewer`) yetki matrisi ve `firestore.rules` zorlama stratejisi.
4. **Proje Kökü:**
   - `README.md` proje tanıtımı, klasör yapısı, teknoloji yığını ve yerel çalıştırma adımlarıyla güncellendi.
