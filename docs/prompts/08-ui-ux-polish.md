# Prompt 08 - Görsel Tasarım ve Kullanıcı Deneyimi (UI/UX) Cilası

## Uygulanan Prompt Özeti
- **Hedef:** Çalışan mimariye, `firestore.rules`, `firestore.indexes.json`, `lib/models/`, `lib/services/`, `lib/repositories/` ve `lib/providers/` katmanlarına dokunmadan yalnızca tema, durum bileşenleri ve ekran görsel hiyerarşisini modern fintech estetiğine yükseltmek.

---

## Yapılan Görsel İyileştirmeler

1. **Tema ve Renk Sistemi (`lib/core/theme/app_theme.dart`):**
   - Derin zümrüt yeşili (`#0F5E38`) ana marka rengi, yumuşak nötr yüzeyler (`#F6F8F7` açık / `#101412` koyu) ve `surfaceTintColor: Colors.transparent` ile temiz kartlar (`borderRadius: 18`, ince kenarlık).
   - `NavigationBarThemeData`, `ChipThemeData`, `InputDecorationTheme`, `FilledButtonThemeData`, `OutlinedButtonThemeData` ve `DividerThemeData` stilleri rafine edildi.
2. **Ortak Durum Bileşenleri (`lib/widgets/`):**
   - `loading_view.dart`, `error_view.dart`, `empty_state_view.dart`: Dairesel yumuşak ikon konteynerleri ve yüksek okunaklıklı tipografi.
3. **Auth & Ana Kabuk Ekranları:**
   - `login_screen.dart`, `register_screen.dart`, `forgot_password_screen.dart`: Gradient marka rozeti ve kart içi form yerleşimi.
   - `main_shell_screen.dart`: **Daha Fazla** sekmesinde gruplanmış (`FİNANS`, `PLANLAMA & ONAY`, `YÖNETİM & HESAP`) bölüm başlıkları.
4. **Finans, Planlama & Raporlama Ekranları:**
   - `dashboard_screen.dart`: Gradient hero bakiye kartı, rol rozeti, tabular-figures tutarlar ve yumuşak ikon kutulu gelir/gider kartları.
   - `transaction_list_screen.dart`, `transaction_detail_screen.dart`: Tutarlı rozetler ve ferah kart satırları.
   - `budgets_screen.dart`, `reports_screen.dart`, `savings_goals_screen.dart`: Yuvarlatılmış (`minHeight: 9–12`) ve yumuşak arka planlı ilerleme çubukları, tabular-figures tutarlar.
