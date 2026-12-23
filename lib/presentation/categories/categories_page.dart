import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/use_case_providers.dart';
import '../../domain/enums/category_type.dart';
import '../state_providers.dart';
import '../widgets/common.dart';
import '../widgets/labels.dart';

class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    String id,
    String name,
  ) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete category?',
      message:
          'Category "$name" will be deleted. Categories used by existing '
          'transactions cannot be deleted.',
    );
    if (!ok) return;
    try {
      await ref.read(deleteCategoryProvider)(id);
      invalidateFinanceData(ref);
    } catch (e) {
      if (context.mounted) {
        await showMessageDialog(
          context,
          title: 'Cannot delete category',
          message: e.toString().replaceFirst('Invalid argument(s): ', ''),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);

    return FScaffold(
      header: FHeader(
        title: const Text(
          'Categories',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        suffixes: [
          FHeaderAction(
            icon: const Icon(Icons.add),
            semanticsLabel: 'Add category',
            onPress: () => context.push('/categories/new'),
          ),
        ],
      ),
      child: categories.when(
        loading: () => const Center(child: FCircularProgress()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) {
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (final type in CategoryType.values) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    '${type.label} categories',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                for (final category in items.where((c) => c.type == type))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FCard(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => context.push(
                                  '/categories/${category.id}/edit',
                                ),
                                child: Text(
                                  category.isDefault
                                      ? '${category.name} (default)'
                                      : category.name,
                                ),
                              ),
                            ),
                            FHeaderAction(
                              icon: const Icon(Icons.edit),
                              semanticsLabel: 'Edit category',
                              onPress: () => context.push(
                                '/categories/${category.id}/edit',
                              ),
                            ),
                            FHeaderAction(
                              icon: const Icon(Icons.delete_outline),
                              semanticsLabel: 'Delete category',
                              onPress: () => _delete(
                                context,
                                ref,
                                category.id,
                                category.name,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
