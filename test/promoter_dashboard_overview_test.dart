import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/data/models/response/promoter_dashboard_overview.dart';

void main() {
  test('parses clean dashboard calculation fields and activity safely', () {
    final overview = PromoterDashboardOverview.fromJson({
      'totalUsers': 7,
      'totalPurchases': 1,
      'totalTransactions': 1,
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
      'thisMonthFinalPayableAmount': 0.0,
      'recentActivities': [
        {
          'id': 'activity-1',
          'type': 'SIGNUP',
          'title': 'New Signup',
          'subtitle': 'Customer joined',
          'occurredAt': 1784280000000,
          'amount': '10.00',
        }
      ],
    });

    expect(overview.totalUsers, 7);
    expect(overview.customerPayment, 199);
    expect(overview.baseAmount, 168.6441);
    expect(overview.promoterGrossAmount, 1.6466);
    expect(overview.finalPayableAmount, 1.4523);
    expect(overview.recentActivities.single.type, 'SIGNUP');
    expect(overview.recentActivities.single.amount, 10);
  });

  test('uses zero for missing calculation fields', () {
    final overview = PromoterDashboardOverview.fromJson(const {});

    expect(overview.customerPayment, 0);
    expect(overview.finalPayableAmount, 0);
  });
}
