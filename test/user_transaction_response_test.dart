import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/data/models/response/userTransactionResponse.dart';

void main() {
  test('parses promoter transactions when success is omitted', () {
    final response = UserTransactionResponse.fromJson({
      'message': 'Data fetched successfully',
      'data': [
        {
          'id': 75,
          'contentPercentage': 0.0,
          'dateFrom': 1782210121000,
          'dateTo': 1782469321000,
          'refferedBy': 'FILMY-XX-R0Z9',
          'price': 199.00,
          'isGifted': false,
          'userIdGiftFrom': 0,
          'userIdGiftTo': 0,
          'movie': {
            'id': 7,
            'title': 'City Lights',
            'runtime': 142,
            'ratings': 0.0,
            'price': 10.00,
            'languageList': [
              {'language': 'Marathi', 'fileUrl': ''},
              {'language': 'Hindi', 'fileUrl': ''},
            ],
            'genreList': ['Sci-Fi', 'Drama'],
            'totalRevenue': 1570.93,
          },
        },
      ],
    });

    expect(response.success, isTrue);
    expect(response.data, hasLength(1));
    expect(response.data!.single.price, 199.0);
    expect(response.data!.single.contentPercentage, 0.0);
    expect(response.data!.single.movie!.languageList, ['Marathi', 'Hindi']);
    expect(response.data!.single.movie!.totalRevenue, 1570.93);
  });
}
