import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/providers.dart';
import '../../core/utils/currency.dart';
import '../../domain/enums/notification_review_status.dart';
import '../state_providers.dart';

class NotificationReviewsPage extends ConsumerWidget {
  const NotificationReviewsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = ref.watch(notificationReviewsProvider);
    return FScaffold(
      header: FHeader.nested(
        title: const Text('Transaction Reviews'),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: reviews.when(
        loading: () => const Center(child: FCircularProgress()),
        error: (error, stack) =>
            Center(child: Text('Could not load reviews: $error')),
        data: (items) => items.isEmpty
            ? const Center(child: Text('No transactions need review.'))
            : ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: FCard(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.packageName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.errorReason ??
                                    'Check transaction details.',
                              ),
                              if (item.parsedAmount != null)
                                Text(
                                  'Detected amount: ${formatRupiah(item.parsedAmount!)}',
                                ),
                              if (item.parsedDate != null)
                                Text(
                                  'Received: ${item.parsedDate!.toLocal()}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: FButton(
                                      onPress: () => context.push(
                                        '/tracking/reviews/${item.id}',
                                      ),
                                      child: const Text('Review'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  FButton(
                                    variant: .outline,
                                    onPress: () async {
                                      await ref
                                          .read(
                                            notificationReviewRepositoryProvider,
                                          )
                                          .setStatus(
                                            item.id,
                                            NotificationReviewStatus.dismissed,
                                          );
                                      ref.invalidate(
                                        notificationReviewsProvider,
                                      );
                                    },
                                    child: const Text('Ignore'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
