# Bütçem — PDD Kategorik Prompt Arşivi

Bu klasör, **Bütçem** (Flutter + Firebase Authentication & Cloud Firestore) projesinin Prompt Driven Development (PDD) süreci boyunca uygulanan **1–40 arası tüm geliştirme promptlarının** ([../butcem promptlar.md](../butcem%20promptlar.md)) kelimesi kelimesine (birebir tam metin olarak) kategorize edilmiş halidir.

## Mimari Özet
- **PDD Yaklaşımı:** Her aşama önce prompt spesifikasyonu olarak tanımlanmış, ardından kod, `firestore.rules` ve testlerle doğrulanmıştır.
- **4 Katmanlı Rol Mimarisi:** `admin` (Global Sistem Yöneticisi), `owner` (Çalışma Alanı Sahibi), `member` (Katkıcı Üye), `viewer` (Salt Okunur İzleyici).
- **16 Firestore Koleksiyonu:** `users`, `roles`, `households`, `household_members`, `accounts`, `categories`, `transactions`, `budgets`, `recurring_rules`, `bills`, `savings_goals`, `goal_contributions`, `expense_approvals`, `notifications`, `audit_logs`, `app_settings`.
- **20 Ekran (`lib/screens/`):** `MainShellScreen` + 19 içerik ekranı (`auth/`, `dashboard/`, `transactions/`, `accounts/`, `categories/`, `budgets/`, `bills/`, `goals/`, `approvals/`, `reports/`, `notifications/`, `household/`, `profile/`, `settings/`, `admin/`).

## 1–40 Tam Prompt Dizin Tablosu

| Prompt # | Bulunduğu Kategorik Dosyalar |
| :-: | :--- |
| **#1** | [Security/Authentication.md](Security/Authentication.md) |
| **#2** | [Security/Authorization.md](Security/Authorization.md), [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#3** | [Security/Authentication.md](Security/Authentication.md) |
| **#4** | [Security/Authentication.md](Security/Authentication.md) |
| **#5** | [Security/Authentication.md](Security/Authentication.md) |
| **#6** | [Security/Authentication.md](Security/Authentication.md), [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#7** | [Modules/Transactions/base.md](Modules/Transactions/base.md), [Screen/DashboardAndSummary.md](Screen/DashboardAndSummary.md), [Screen/TransactionsAndPlan.md](Screen/TransactionsAndPlan.md) |
| **#8** | [Modules/Planning/base.md](Modules/Planning/base.md), [Screen/TransactionsAndPlan.md](Screen/TransactionsAndPlan.md) |
| **#9** | [Modules/Admin/base.md](Modules/Admin/base.md), [Modules/Household/base.md](Modules/Household/base.md), [Screen/TransactionsAndPlan.md](Screen/TransactionsAndPlan.md), [Screen/AdminAndSettings.md](Screen/AdminAndSettings.md) |
| **#10** | [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#11** | [Modules/Household/base.md](Modules/Household/base.md), [Modules/Transactions/authz.md](Modules/Transactions/authz.md), [Modules/Planning/base.md](Modules/Planning/base.md), [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#12** | [Modules/Transactions/base.md](Modules/Transactions/base.md), [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#13** | [Modules/Transactions/base.md](Modules/Transactions/base.md) |
| **#14** | [Modules/Transactions/base.md](Modules/Transactions/base.md) |
| **#15** | [Modules/Transactions/base.md](Modules/Transactions/base.md) |
| **#16** | [Modules/Transactions/base.md](Modules/Transactions/base.md), [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#17** | [Screen/DashboardAndSummary.md](Screen/DashboardAndSummary.md), [Screen/AdminAndSettings.md](Screen/AdminAndSettings.md) |
| **#18** | [Screen/TransactionsAndPlan.md](Screen/TransactionsAndPlan.md) |
| **#19** | [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#20** | [Modules/Transactions/authz.md](Modules/Transactions/authz.md), [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#21** | [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#22** | [Security/Authorization.md](Security/Authorization.md), [Modules/Admin/base.md](Modules/Admin/base.md), [Modules/Household/base.md](Modules/Household/base.md), [Modules/Household/authz.md](Modules/Household/authz.md), [Modules/Planning/base.md](Modules/Planning/base.md) |
| **#23** | [Security/Authorization.md](Security/Authorization.md), [Modules/Admin/base.md](Modules/Admin/base.md), [Modules/Household/base.md](Modules/Household/base.md), [Modules/Transactions/authz.md](Modules/Transactions/authz.md) |
| **#24** | [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#25** | [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#26** | [Modules/Household/authz.md](Modules/Household/authz.md), [Modules/Transactions/authz.md](Modules/Transactions/authz.md), [Modules/Planning/base.md](Modules/Planning/base.md), [Screen/DashboardAndSummary.md](Screen/DashboardAndSummary.md), [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#27** | [Security/Authorization.md](Security/Authorization.md), [Modules/Admin/base.md](Modules/Admin/base.md), [Modules/Admin/authz.md](Modules/Admin/authz.md), [Modules/Transactions/authz.md](Modules/Transactions/authz.md), [Modules/Planning/base.md](Modules/Planning/base.md), [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#28** | [Security/Authorization.md](Security/Authorization.md), [Modules/Admin/authz.md](Modules/Admin/authz.md), [Modules/Transactions/authz.md](Modules/Transactions/authz.md), [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#29** | [Security/Authorization.md](Security/Authorization.md), [Modules/Admin/authz.md](Modules/Admin/authz.md), [Modules/Household/authz.md](Modules/Household/authz.md), [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#30** | [Modules/Admin/authz.md](Modules/Admin/authz.md), [Modules/Household/base.md](Modules/Household/base.md), [Modules/Planning/base.md](Modules/Planning/base.md), [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#31** | [Modules/Household/base.md](Modules/Household/base.md), [Modules/Household/authz.md](Modules/Household/authz.md), [Modules/Planning/base.md](Modules/Planning/base.md), [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#32** | [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#33** | [Modules/Planning/base.md](Modules/Planning/base.md), [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#34** | [Modules/Household/base.md](Modules/Household/base.md), [Rules/FirestoreRules.md](Rules/FirestoreRules.md) |
| **#35** | [Modules/Transactions/authz.md](Modules/Transactions/authz.md) |
| **#36** | [Modules/Household/base.md](Modules/Household/base.md), [Screen/AdminAndSettings.md](Screen/AdminAndSettings.md) |
| **#37** | [Modules/Admin/base.md](Modules/Admin/base.md), [Screen/AdminAndSettings.md](Screen/AdminAndSettings.md) |
| **#38** | [Modules/Admin/base.md](Modules/Admin/base.md), [Screen/AdminAndSettings.md](Screen/AdminAndSettings.md) |
| **#39** | [Modules/Admin/base.md](Modules/Admin/base.md), [Screen/AdminAndSettings.md](Screen/AdminAndSettings.md) |
| **#40** | [Modules/Admin/base.md](Modules/Admin/base.md), [Screen/AdminAndSettings.md](Screen/AdminAndSettings.md) |
