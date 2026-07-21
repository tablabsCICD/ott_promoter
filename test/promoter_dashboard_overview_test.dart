import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/data/models/response/promoter_dashboard_overview.dart';

void main() {
  test('parses dashboard overview and recent activity safely', () {
    final overview = PromoterDashboardOverview.fromJson({
      'totalEarnings': '24680.00',
      'thisMonthEarnings': 8560,
      'clicks': '12450',
      'signups': 842,
      'paidViews': 236,
      'commission': '8560.50',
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

    expect(overview.totalEarnings, 24680);
    expect(overview.clicks, 12450);
    expect(overview.recentActivities.single.type, 'SIGNUP');
    expect(overview.recentActivities.single.amount, 10);
  });
}
