import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/data/models/response/promoter_transaction_summary.dart';

void main() {
  test('parses clean promoter calculation fields safely', () {
    final response = PromoterTransactionSummaryResponse.fromJson({
      'success': true,
      'data': {
        'totalUsers': '7',
        'totalTransactions': 1,
        'totalPurchases': 1,
        'customerPayment': 199.0000,
        'baseAmount': 168.6441,
        'gstAmount': 30.3559,
        'gatewayCharges': 3.9800,
        'netRevenue': 164.6641,
        'promoterCommissionPercentage': 1.0000,
        'promoterGrossAmount': 1.6466,
        'tdsAmount': 0.1647,
        'amountAfterTds': 1.4820,
        'payoutCharge': 0.0296,
        'totalDeductions': 0.1943,
        'finalPayableAmount': 1.4523,
      },
    });

    expect(response.success, isTrue);
    expect(response.data.totalUsers, 7);
    expect(response.data.customerPayment, 199);
    expect(response.data.baseAmount, 168.6441);
    expect(response.data.gstAmount, 30.3559);
    expect(response.data.gatewayCharges, 3.98);
    expect(response.data.netRevenue, 164.6641);
    expect(response.data.promoterCommissionPercentage, 1);
    expect(response.data.promoterGrossAmount, 1.6466);
    expect(response.data.tdsAmount, 0.1647);
    expect(response.data.amountAfterTds, 1.482);
    expect(response.data.payoutCharge, 0.0296);
    expect(response.data.totalDeductions, 0.1943);
    expect(response.data.finalPayableAmount, 1.4523);
  });

  test('transaction summary URL does not duplicate the ott path', () {
    final url = Uri.parse(
      ApiConstant.promoterTransactionSummary(13, null, null),
    );

    expect(url.path, '/ott/api/promoter-transactions/summary');
    expect(url.queryParameters, {'userId': '13'});
  });
}
