import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';

void main() {
  test('user content URL includes optional filter and content tab', () {
    final url = Uri.parse(
      ApiConstant.getContentPurchasedByUserId(
        42,
        filter: 'Mini Series',
        contentTab: 'Gifted',
      ),
    );

    expect(url.path, '/ott/api/filter/%7BuserId%7D');
    expect(url.queryParameters, {
      'userId': '42',
      'filter': 'Mini Series',
      'contentTab': 'Gifted',
    });
  });

  test('user content URL omits optional parameters when unset', () {
    final url = Uri.parse(ApiConstant.getContentPurchasedByUserId(42));

    expect(url.queryParameters, {'userId': '42'});
  });
}
