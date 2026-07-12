import 'package:flutter_test/flutter_test.dart';

import 'package:home_management_app/core/services/notification_service.dart';

void main() {
  test('NotificationService forwards valid payloads to the tap callback', () {
    final service = NotificationService();
    addTearDown(() => service.onTapCallback = null);

    var tappedItemId = '';
    service.onTapCallback = (itemId) => tappedItemId = itemId;

    service.handleNotificationPayload('item-123');

    expect(tappedItemId, 'item-123');
  });

  test('NotificationService ignores empty payloads safely', () {
    final service = NotificationService();
    addTearDown(() => service.onTapCallback = null);

    var callCount = 0;
    service.onTapCallback = (_) => callCount++;

    service.handleNotificationPayload(null);
    service.handleNotificationPayload('');

    expect(callCount, 0);
  });
}
