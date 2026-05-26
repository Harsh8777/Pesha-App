import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/subscription_model.dart';
import '../../data/repositories/billing_repository.dart';

/// Provider for the billing repository instance.
final billingRepositoryProvider = Provider<BillingRepository>((ref) {
  return BillingRepository();
});

/// Provider for available subscription plans.
final plansProvider = FutureProvider<List<PlanModel>>((ref) {
  final repo = ref.watch(billingRepositoryProvider);
  return repo.getPlans();
});

/// Provider for the current subscription.
final currentSubscriptionProvider = FutureProvider<SubscriptionModel>((ref) {
  final repo = ref.watch(billingRepositoryProvider);
  return repo.getCurrentSubscription();
});

/// Provider for all invoices.
final invoicesProvider = FutureProvider<List<InvoiceModel>>((ref) {
  final repo = ref.watch(billingRepositoryProvider);
  return repo.getInvoices();
});

/// Provider for payment history.
final paymentHistoryProvider = FutureProvider<List<PaymentRecord>>((ref) {
  final repo = ref.watch(billingRepositoryProvider);
  return repo.getPaymentHistory();
});

/// Provider for invoice detail.
final invoiceDetailProvider =
    FutureProvider.family<InvoiceDetail, String>((ref, invoiceId) {
  final repo = ref.watch(billingRepositoryProvider);
  return repo.getInvoiceDetail(invoiceId);
});

/// Provider for invoice status filter.
final invoiceStatusFilterProvider =
    StateProvider<InvoiceFilterStatus>((ref) => InvoiceFilterStatus.all);

/// Provider for billing period toggle (monthly/annual).
final billingPeriodProvider =
    StateProvider<BillingPeriod>((ref) => BillingPeriod.monthly);

/// Provider for filtered invoices.
final filteredInvoicesProvider =
    Provider<AsyncValue<List<InvoiceModel>>>((ref) {
  final invoicesAsync = ref.watch(invoicesProvider);
  final statusFilter = ref.watch(invoiceStatusFilterProvider);

  return invoicesAsync.when(
    data: (invoices) {
      var filtered = invoices.toList();

      switch (statusFilter) {
        case InvoiceFilterStatus.paid:
          filtered =
              filtered.where((inv) => inv.status == InvoiceStatus.paid).toList();
          break;
        case InvoiceFilterStatus.pending:
          filtered = filtered
              .where((inv) => inv.status == InvoiceStatus.pending)
              .toList();
          break;
        case InvoiceFilterStatus.overdue:
          filtered = filtered
              .where((inv) => inv.status == InvoiceStatus.overdue)
              .toList();
          break;
        case InvoiceFilterStatus.all:
          break;
      }

      // Sort by date (newest first)
      filtered.sort((a, b) => b.issuedAt.compareTo(a.issuedAt));
      return AsyncValue.data(filtered);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

/// Provider for days until next renewal.
final daysUntilRenewalProvider = Provider<AsyncValue<int>>((ref) {
  final subscriptionAsync = ref.watch(currentSubscriptionProvider);
  return subscriptionAsync.when(
    data: (subscription) {
      if (subscription.nextBillingDate == null) return const AsyncValue.data(0);
      final days =
          subscription.nextBillingDate!.difference(DateTime.now()).inDays;
      return AsyncValue.data(days);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

/// Invoice filter status options.
enum InvoiceFilterStatus {
  all,
  paid,
  pending,
  overdue,
}

/// Billing period for plan display.
enum BillingPeriod {
  monthly,
  annual,
}
