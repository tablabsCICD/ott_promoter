import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/data/models/response/promoter_settlement_report.dart';

void main() {
  test('builds settlement report URL and omits unavailable filters', () {
    final url = Uri.parse(ApiConstant.promoterTransactionSettlementReport(
      transactionId: 95,
      userId: 98,
      promoterId: 25,
    ));

    expect(url.path, '/ott/api/promoter-transactions/settlement-report/95');
    expect(url.queryParameters, {'userId': '98', 'promoterId': '25'});
  });

  test('includes all optional settlement report filters', () {
    final url = Uri.parse(ApiConstant.promoterTransactionSettlementReport(
      transactionId: 95,
      userId: 98,
      promoterId: 25,
      settlementBatchReference: 'BATCH-7',
      fromDate: '2026-07-01',
      toDate: '2026-07-17',
    ));

    expect(url.queryParameters['settlementBatchReference'], 'BATCH-7');
    expect(url.queryParameters['fromDate'], '2026-07-01');
    expect(url.queryParameters['toDate'], '2026-07-17');
  });

  test('parses promoter-safe report sections and blocks admin fields', () {
    final report = PromoterSettlementReport.fromJson({
      'success': true,
      'data': {
        'transactionId': 95,
        'metrics': [
          {'label': 'Gross Revenue', 'value': 199.0},
          {'label': 'Internal Margin', 'value': 50.0},
        ],
        'sections': [
          {
            'title': 'Promoter Commission',
            'fields': [
              {'label': 'Commission Amount', 'value': 20.0},
            ],
          }
        ],
        'finalSummary': {'finalPayableAmount': 20.0},
      },
    });

    expect(report.transactionId, '95');
    expect(report.metrics.map((field) => field.label), ['Gross Revenue']);
    expect(report.sections.single.title, 'Promoter Commission');
    expect(report.finalSummary.single.label, 'Final Payable Amount');
  });
}
