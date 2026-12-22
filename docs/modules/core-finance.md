# Modül 2: Çekirdek Finans (Özet, Hesaplar, Kategoriler ve İşlemler)

## 1. Modülün Amacı
Kullanıcıların aktif çalışma alanı (`householdId`) kapsamında gerçek hesaplarını (`accounts`), gelir/gider kategorilerini (`categories`) ve gelir/gider/transfer işlemlerini (`transactions`) gerçek zamanlı olarak yönetmelerini, bakiye tutarlılığını atomik olarak korumalarını ve aylık nakit akışı özetini izlemelerini sağlar.

---

## 2. Kapsanan Ekranlar (19 Ekranın 4–9'u)
4. `DashboardScreen`: Net bakiye (gizlenebilir), aylık gelir/gider/net akış, hesap özet şeridi ve son 5 işlem.
5. `TransactionListScreen`: Arama, tür, hesap ve kategori filtreleri; gerçek zamanlı liste.
6. `TransactionFormScreen`: Gelir / Gider / Transfer oluşturma ve düzenleme.
7. `TransactionDetailScreen`: İşlem detayı, rol kontrollü düzenleme ve onay dialog'lu silme.
8. `AccountsScreen`: Hesap listeleme, ekleme, düzenleme, arşivleme ve güvenli silme.
9. `CategoriesScreen`: Gelir/gider kategorilerini yönetme ve boşsa varsayılan 10 Türkçe kategoriyi yükleme.

---

## 3. Atomik Bakiye Tutarlılığı (`runTransaction`)
Tüm parasal tutarlar `int` (`amountMinor`, `balanceMinor`) olarak tutulur ve `BalanceCalculator` ile hesaplanır:
- **Ekleme (`createTransaction`):** Gelir seçili hesap bakiyesini artırır (`+`), gider azaltır (`-`), transfer kaynak hesabı azaltıp (`-`) hedef hesabı artırır (`+`).
- **Güncelleme (`updateTransaction`):** `BalanceCalculator.deltasForUpdate` eski işlemin etkisini tersine çevirir, yeni işlemin etkisini birleştirerek etkilenen tüm hesapları tek `runTransaction` içinde günceller.
- **Silme (`deleteTransaction`):** `BalanceCalculator.reverseDeltasForTransaction` işlemin bakiye etkisini tersine çevirip hesabı günceller ve işlemi siler.
- Her ekleme, güncelleme ve silmede `audit_logs` kaydı oluşturulur.

---

## 4. Rol Tabanlı Erişim ve Güvenlik
- **`viewer`:** Tüm finansal ekranları okuyabilir; işlem ekleme/düzenleme/silme, hesap ve kategori yönetimi aksiyonları UI'da gizlenir, `transactionForm` rotası router guard ile engellenir ve `firestore.rules` yazmayı reddeder.
- **`member`:** İşlem ekleyebilir, kendi oluşturduğu (`createdBy == auth.uid`) işlemleri düzenleyebilir/silebilir; hesap ve kategori yapısını değiştiremez.
- **`owner` / `admin`:** Tüm hesap, kategori ve işlem CRUD yetkilerine sahiptir.
