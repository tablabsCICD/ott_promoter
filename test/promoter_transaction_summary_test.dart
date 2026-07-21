import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/data/models/response/promoter_transaction_summary.dart';

void main() {
  test('parses numeric and string summary values safely', () {
    final response = PromoterTransactionSummaryResponse.fromJson({
      'success': true,
      'data': {
        'totalUsers': '12',
        'grossRevenue': '125000.50',
        'netRevenue': 100000,
        'totalTransactions': 20,
        'totalPurchases': null,
      },
    });

    expect(response.success, isTrue);
    expect(response.data.totalUsers, 12);
    expect(response.data.grossRevenue, 125000.50);
    expect(response.data.netRevenue, 100000);
    expect(response.data.totalTransactions, 20);
    expect(response.data.totalPurchases, 0);
  });
}
