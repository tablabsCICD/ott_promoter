import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/data/models/response/settlement_model.dart';

void main() {
  test('promoter settlement list URL matches the backend contract', () {
    final url = ApiConstant.getPromoterSettlementList(
      promoterId: 248,
      promoterLevel: 'District Level',
      page: 2,
      size: 10,
    );

    expect(
      url,
      '${ApiConstant.baseUrl}api/settlements/promoter/248'
      '?level=District+Level&page=2&size=10',
    );
  });

  group('SettlementRecord calculations', () {
    test('parses clean settlement calculation fields', () {
      final record = SettlementRecord.fromJson({
        'settlementId': 'LEGACY-28',
        'promoterId': 2,
        'promoterLevel': 'National',
        'settlementPeriod': 'Weekly',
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
      });

      expect(record.totalTransactions, 1);
      expect(record.totalPurchases, 1);
      expect(record.customerPayment, 199);
      expect(record.baseAmount, 168.6441);
      expect(record.gstAmount, 30.3559);
      expect(record.gatewayCharges, 3.98);
      expect(record.netRevenue, 164.6641);
      expect(record.promoterCommissionPercentage, 1);
      expect(record.promoterGrossAmount, 1.6466);
      expect(record.tdsAmount, 0.1647);
      expect(record.amountAfterTds, 1.482);
      expect(record.payoutCharge, 0.0296);
      expect(record.totalDeductions, 0.1943);
      expect(record.finalPayableAmount, 1.4523);
    });

    test('calculates missing financial values using backend percentage', () {
      final record = SettlementRecord.fromJson({
        'settlementId': 'SET-100',
        'customerPayment': 1000,
        'gstCharges': 180,
        'customerPlatformCharges': 20,
        'promoterCommissionPercentage': 12.5,
        'tds': 10,
        'settlementPlatformCharges': 5,
        'otherDeductions': 2,
      });

      expect(record.netRevenue, 800);
      expect(record.commissionPercentage, 12.5);
      expect(record.commissionAmount, 100);
      expect(record.totalDeductions, 17);
      expect(record.finalPayableAmount, 83);
    });

    test('uses backend totals instead of recalculating supplied values', () {
      final record = SettlementRecord.fromJson({
        'customerPayment': 1000,
        'gstCharges': 180,
        'customerPlatformCharges': 20,
        'netRevenue': 799.5,
        'promoterCommissionPercentage': 10,
        'commissionAmount': 81,
        'tds': 8,
        'finalPayableAmount': 72.75,
      });

      expect(record.netRevenue, 799.5);
      expect(record.commissionAmount, 81);
      expect(record.finalPayableAmount, 72.75);
    });

    test('calculates transaction breakdown with settlement percentage', () {
      final record = SettlementRecord.fromJson({
        'promoterCommissionPercentage': 15,
        'transactions': [
          {
            'transactionId': 'TX-1',
            'customerPayment': 200,
            'gst': 20,
            'platformCharges': 10,
          }
        ],
      });

      expect(record.transactions.single.netRevenue, 170);
      expect(record.transactions.single.commissionEarned, 25.5);
    });
  });

  group('SettlementResponse parsing', () {
    test('supports legacy list payload', () {
      final response = SettlementResponse.fromJson({
        'success': true,
        'data': [
          {
            'transactionId': 'legacy',
            'grossRevenue': 100,
            'taxDeduction': 10,
            'netRevenue': 90,
          }
        ],
      });

      expect(response.data.single.transactionId, 'legacy');
      expect(response.totalElements, 1);
      expect(response.hasNext, isFalse);
    });

    test('supports paginated payload', () {
      final response = SettlementResponse.fromJson({
        'success': true,
        'data': {
          'content': [
            {'settlementId': 'SET-1'}
          ],
          'number': 0,
          'totalPages': 3,
          'totalElements': 21,
          'last': false,
        },
      });

      expect(response.page, 0);
      expect(response.totalPages, 3);
      expect(response.totalElements, 21);
      expect(response.hasNext, isTrue);
    });
  });
}
