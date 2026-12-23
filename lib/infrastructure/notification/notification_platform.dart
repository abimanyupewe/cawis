import 'package:flutter/services.dart';

import '../../application/services/notification_parser.dart';

abstract final class NotificationPlatform {
  static const _methods = MethodChannel('com.cawis/notification_access');
  static const _events = EventChannel('com.cawis/notification_events');

  static Future<bool> hasAccess() async =>
      await _methods.invokeMethod<bool>('hasAccess') ?? false;

  static Future<void> openSettings() =>
      _methods.invokeMethod<void>('openSettings');

  static Future<List<IncomingNotification>> drainPending() async {
    try {
      final events =
          await _methods.invokeListMethod<Object?>('pending') ??
          const <Object?>[];
      return events.map(_fromEvent).toList();
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }

  static Future<void> ackPending(List<String> ids) async {
    await _methods.invokeMethod<void>('ackPending', ids);
  }

  static Stream<IncomingNotification> get notifications =>
      _events.receiveBroadcastStream().map(_fromEvent);

  static IncomingNotification _fromEvent(Object? event) {
    final data = Map<Object?, Object?>.from(event as Map);
    return IncomingNotification(
      id: data['id'] as String? ?? '',
      packageName: data['packageName']! as String,
      title: data['title'] as String? ?? '',
      text: data['text'] as String? ?? '',
      receivedAt: DateTime.fromMillisecondsSinceEpoch(
        data['receivedAt']! as int,
        isUtc: true,
      ),
    );
  }
}
