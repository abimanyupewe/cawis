import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../infrastructure/notification/notification_platform.dart';
import '../state_providers.dart';

class NotificationTrackingPage extends ConsumerStatefulWidget {
  const NotificationTrackingPage({super.key});

  @override
  ConsumerState<NotificationTrackingPage> createState() =>
      _NotificationTrackingPageState();
}

class _NotificationTrackingPageState
    extends ConsumerState<NotificationTrackingPage>
    with WidgetsBindingObserver {
  bool? _hasAccess;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh();
    }
  }

  Future<void> _refresh() async {
    try {
      final hasAccess = await NotificationPlatform.hasAccess();
      if (mounted) setState(() => _hasAccess = hasAccess);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Notification access is unavailable.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reviews = ref.watch(notificationReviewsProvider).value ?? const [];
    return FScaffold(
      header: FHeader.nested(
        title: const Text('Automatic Tracking'),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          FCard(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _hasAccess == true
                        ? 'Notification access is enabled.'
                        : 'Notification access is disabled.',
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'CAWIS reads transaction notifications to detect income and expenses. OTP and authentication messages are ignored. Review uncertain entries; provider formats can vary.',
                    style: TextStyle(fontSize: 12),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 12),
                  FButton(
                    onPress: () async {
                      await NotificationPlatform.openSettings();
                      await _refresh();
                    },
                    child: Text(
                      _hasAccess == true ? 'Manage access' : 'Enable access',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FCard(
            child: ListTile(
              title: const Text('Needs review'),
              subtitle: Text('${reviews.length} pending transaction(s)'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/tracking/reviews'),
            ),
          ),
        ],
      ),
    );
  }
}
