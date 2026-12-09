import 'package:flutter_test/flutter_test.dart';
import 'package:thiqa/features/reports/data/report_status_notification_body.dart';

void main() {
  test('keeps the identifier when the complete notification fits', () {
    expect(reportStatusNotificationBody('wallet-1', 'تمت المراجعة'),
        'wallet-1: تمت المراجعة');
  });

  test('preserves the full decision detail when the prefix exceeds the limit',
      () {
    final detail = List.filled(1000, 'x').join();

    expect(reportStatusNotificationBody(List.filled(200, 'y').join(), detail),
        detail);
  });
}
