// import 'dart:convert';
// import 'package:http/http.dart' as http;

// class GraphService {
//   static Future<List<Map<String, dynamic>>> getGraphData({
//     required int promoterId,
//     bool isWeek = false,
//     bool isMonth = false,
//     bool isYear = false,
//     DateTime? startDate,
//     DateTime? endDate,
//   }) async {
//     final uri = Uri.parse(
//             'http://ec2-13-233-173-37.ap-south-1.compute.amazonaws.com:8080/ott/api/promotersLineCharts/userCountChart')
//         .replace(queryParameters: {
//       'promoterId': promoterId.toString(),
//       'isWeek': isWeek.toString(),
//       'isMonth': isMonth.toString(),
//       'isYear': isYear.toString(),
//       if (startDate != null) 'startDate': startDate.toIso8601String(),
//       if (endDate != null) 'endDate': endDate.toIso8601String(),
//     });

//     final res = await http.get(uri);
//     if (res.statusCode == 200) {
//       final json = jsonDecode(res.body);
//       if (json['success'] == true && json['data'] != null) {
//         return List<Map<String, dynamic>>.from(json['data']);
//       }
//     }
//     return [];
//   }
// }
