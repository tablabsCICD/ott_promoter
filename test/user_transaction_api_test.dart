import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';

void main() {
  test('transaction list URL includes status and content type filters', () {
    final url = Uri.parse(
      ApiConstant.userTransactionApi(
        138,
        'search text',
        status: 'Unpaid',
        type: 'SHORT FILM',
      ),
    );

    expect(url.path, '/ott/api/promoter/list');
    expect(url.queryParameters, {
      'userId': '138',
      'search': 'search text',
      'status': 'Unpaid',
      'type': 'SHORT FILM',
    });
  });
}
