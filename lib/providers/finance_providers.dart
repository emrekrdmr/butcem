import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/balance_calculator.dart';
import '../models/models.dart';
import '../repositories/account_repository.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_repository.dart';
import 'auth_providers.dart';
import 'governance_providers.dart';

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

/// Aktif çalışma alanındaki hesapları canlı dinler.
final accountsProvider = StreamProvider<List<AccountModel>>((ref) {
  final householdId = ref.watch(activeHouseholdIdProvider);
  if (householdId == null || householdId.isEmpty) {
    return Stream<List<AccountModel>>.value(const <AccountModel>[]);
  }
  return ref.watch(accountRepositoryProvider).watchAccounts(householdId);
});

/// Aktif çalışma alanındaki kategorileri canlı dinler.
final categoriesProvider = StreamProvider<List<CategoryModel>>((ref) {
  final householdId = ref.watch(activeHouseholdIdProvider);
  if (householdId == null || householdId.isEmpty) {
    return Stream<List<CategoryModel>>.value(const <CategoryModel>[]);
  }
  return ref.watch(categoryRepositoryProvider).watchCategories(householdId);
});

/// Aktif çalışma alanındaki işlemleri tarihe göre azalan şekilde canlı dinler.
final transactionsProvider = StreamProvider<List<TransactionModel>>((ref) {
  final householdId = ref.watch(activeHouseholdIdProvider);
  if (householdId == null || householdId.isEmpty) {
    return Stream<List<TransactionModel>>.value(const <TransactionModel>[]);
  }
  return ref
      .watch(transactionRepositoryProvider)
      .watchTransactions(householdId);
});

/// İşlem listesi filtre durumu.
class TransactionFilter extends Equatable {
  const TransactionFilter({
    this.searchQuery = '',
    this.type,
    this.categoryId,
    this.accountId,
  });

  final String searchQuery;
  final TransactionType? type;
  final String? categoryId;
  final String? accountId;

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      type != null ||
      (categoryId != null && categoryId!.isNotEmpty) ||
      (accountId != null && accountId!.isNotEmpty);

  TransactionFilter copyWith({
    String? searchQuery,
    TransactionType? type,
    bool clearType = false,
    String? categoryId,
    bool clearCategoryId = false,
    String? accountId,
    bool clearAccountId = false,
  }) {
    return TransactionFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      type: clearType ? null : (type ?? this.type),
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
      accountId: clearAccountId ? null : (accountId ?? this.accountId),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        searchQuery,
        type,
        categoryId,
        accountId,
      ];
}

class TransactionFilterNotifier extends Notifier<TransactionFilter> {
  @override
  TransactionFilter build() {
    // Aktif çalışma alanı değiştiğinde eski hesap/kategori filtresini sıfırla.
    ref.watch(activeHouseholdIdProvider);
    return const TransactionFilter();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setType(TransactionType? type) {
    state = type == null
        ? state.copyWith(clearType: true)
        : state.copyWith(type: type);
  }

  void setCategoryId(String? categoryId) {
    state = (categoryId == null || categoryId.isEmpty)
        ? state.copyWith(clearCategoryId: true)
        : state.copyWith(categoryId: categoryId);
  }

  void setAccountId(String? accountId) {
    state = (accountId == null || accountId.isEmpty)
        ? state.copyWith(clearAccountId: true)
        : state.copyWith(accountId: accountId);
  }

  void clear() {
    state = const TransactionFilter();
  }
}

final transactionFilterProvider =
    NotifierProvider<TransactionFilterNotifier, TransactionFilter>(
  TransactionFilterNotifier.new,
);

/// Filtrelenmiş işlem listesi.
final filteredTransactionsProvider =
    Provider<AsyncValue<List<TransactionModel>>>((ref) {
  final txAsync = ref.watch(transactionsProvider);
  final filter = ref.watch(transactionFilterProvider);

  return txAsync.whenData((transactions) {
    final query = filter.searchQuery.trim().toLowerCase();
    return transactions.where((tx) {
      if (filter.type != null && tx.type != filter.type) return false;
      if (filter.categoryId != null &&
          filter.categoryId!.isNotEmpty &&
          tx.categoryId != filter.categoryId) {
        return false;
      }
      if (filter.accountId != null &&
          filter.accountId!.isNotEmpty &&
          tx.accountId != filter.accountId &&
          tx.toAccountId != filter.accountId) {
        return false;
      }
      if (query.isNotEmpty) {
        final inTitle = tx.title.toLowerCase().contains(query);
        final inNote = (tx.note ?? '').toLowerCase().contains(query);
        if (!inTitle && !inNote) return false;
      }
      return true;
    }).toList(growable: false);
  });
});

/// Özet ekranı için gerçek verilerden hesaplanan aylık özet.
final dashboardSummaryProvider = Provider<AsyncValue<DashboardSummary>>((ref) {
  final accountsAsync = ref.watch(accountsProvider);
  final txAsync = ref.watch(transactionsProvider);

  if (accountsAsync.isLoading || txAsync.isLoading) {
    return const AsyncLoading<DashboardSummary>();
  }
  if (accountsAsync.hasError) {
    return AsyncError<DashboardSummary>(
      accountsAsync.error!,
      accountsAsync.stackTrace ?? StackTrace.current,
    );
  }
  if (txAsync.hasError) {
    return AsyncError<DashboardSummary>(
      txAsync.error!,
      txAsync.stackTrace ?? StackTrace.current,
    );
  }

  return AsyncData<DashboardSummary>(
    DashboardSummary.compute(
      accounts: accountsAsync.value ?? const <AccountModel>[],
      transactions: txAsync.value ?? const <TransactionModel>[],
      referenceMonth: DateTime.now(),
    ),
  );
});

class HideBalancesOverrideNotifier extends Notifier<bool?> {
  @override
  bool? build() {
    ref.watch(authStateProvider);
    return null;
  }

  void toggle(bool currentEffectiveValue) {
    state = !currentEffectiveValue;
  }
}

final hideBalancesOverrideProvider =
    NotifierProvider<HideBalancesOverrideNotifier, bool?>(
  HideBalancesOverrideNotifier.new,
);

/// Özet ekranında bakiye gizleme durumu: önce oturum içi kullanıcı geçişini,
/// yoksa `app_settings.hideBalancesOnHome` değerini kullanır.
final hideBalancesProvider = Provider<bool>((ref) {
  final override = ref.watch(hideBalancesOverrideProvider);
  if (override != null) return override;
  return ref.watch(appSettingsProvider).value?.hideBalancesOnHome ?? false;
});

/// Kullanıcının global sistem yöneticisi (`admin`) olup olmadığı.
final isGlobalAdminProvider = Provider<bool>((ref) {
  final profile = ref.watch(currentUserProfileProvider).value;
  return profile?.globalRole == GlobalUserRole.admin;
});

/// Kullanıcının aktif çalışma alanında salt okunur (`viewer`) rolünde olup olmadığı.
final isViewerProvider = Provider<bool>((ref) {
  if (ref.watch(isGlobalAdminProvider)) return false;
  return ref.watch(activeMembershipRoleProvider) == HouseholdRole.viewer;
});

/// Kullanıcının aktif çalışma alanında işlem oluşturabilme yetkisi (`owner`, `admin`, `member`).
final canWriteTransactionsProvider = Provider<bool>((ref) {
  if (ref.watch(isGlobalAdminProvider)) return true;
  final role = ref.watch(activeMembershipRoleProvider);
  return role == HouseholdRole.owner || role == HouseholdRole.member;
});

/// Kullanıcının hesap/kategori yönetebilme yetkisi (`owner`, `admin`).
final canManageStructureProvider = Provider<bool>((ref) {
  if (ref.watch(isGlobalAdminProvider)) return true;
  final role = ref.watch(activeMembershipRoleProvider);
  return role == HouseholdRole.owner;
});
