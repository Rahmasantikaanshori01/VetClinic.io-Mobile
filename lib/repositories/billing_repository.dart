import '../core/network/api_client.dart';
import '../models/models.dart';

class BillingRepository {
  BillingRepository({required VetApiClient apiClient}) : _api = apiClient;

  final VetApiClient _api;

  Future<List<PaymentMethodModel>> fetchPaymentMethods() async {
    final res = await _api.getJson('/payment-methods', auth: false);
    final raw = res['data'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => PaymentMethodModel.fromJson(
            m.map((k, v) => MapEntry(k.toString(), v))))
        .where((m) => m.isActive)
        .toList(growable: false);
  }

  Future<PaginatedResult<PaymentInvoice>> fetchInvoices({
    int page = 1,
    int perPage = 20,
  }) async {
    final res = await _api.getJson(
      '/owner/invoices',
      query: {'page': page, 'per_page': perPage},
    );
    final raw = res['data'];
    final items = raw is List
        ? raw
            .whereType<Map>()
            .map((m) =>
                PaymentInvoice.fromJson(m.map((k, v) => MapEntry(k.toString(), v))))
            .toList(growable: false)
        : const <PaymentInvoice>[];
    final meta = PaginationMeta.fromJson(
      res['meta'] is Map<String, dynamic>
          ? res['meta'] as Map<String, dynamic>
          : null,
    );
    return PaginatedResult(items: items, meta: meta);
  }

  Future<PaymentInvoice> fetchInvoiceDetail(int invoiceId) async {
    final res = await _api.getJson('/owner/invoices/$invoiceId');
    final data = res['data'];
    return PaymentInvoice.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  /// Submits a mobile payment request (`qris` or `transfer`).
  ///
  /// Per backend security rules (HTTP 202), this creates a `pending` payment
  /// awaiting cashier confirmation — it never marks the invoice as `paid`.
  Future<PaymentRecordModel> submitOwnerPayment({
    required int invoiceId,
    required String paymentMethodCode,
    double? amount,
    String? approvalReference,
  }) async {
    final res = await _api.postJson(
      '/owner/invoices/$invoiceId/pay',
      body: {
        'payment_method_code': paymentMethodCode,
        if (amount != null && amount > 0) 'amount': amount,
        if (approvalReference != null && approvalReference.trim().isNotEmpty)
          'approval_reference': approvalReference.trim(),
      },
    );
    final data = res['data'];
    return PaymentRecordModel.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }
}

