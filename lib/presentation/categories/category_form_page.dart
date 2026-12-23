import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/use_case_providers.dart';
import '../../domain/entities/category.dart';
import '../../domain/enums/category_type.dart';
import '../state_providers.dart';
import '../widgets/labels.dart';
import '../widgets/error_text.dart';

class CategoryFormPage extends ConsumerStatefulWidget {
  const CategoryFormPage({super.key, this.categoryId, this.initialType});

  final String? categoryId;
  final CategoryType? initialType;

  @override
  ConsumerState<CategoryFormPage> createState() => _CategoryFormPageState();
}

class _CategoryFormPageState extends ConsumerState<CategoryFormPage> {
  final _name = TextEditingController();
  final _icon = TextEditingController();
  final _color = TextEditingController();
  CategoryType _type = CategoryType.expense;
  Category? _existing;
  bool _initialized = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType ?? CategoryType.expense;
  }

  @override
  void dispose() {
    _name.dispose();
    _icon.dispose();
    _color.dispose();
    super.dispose();
  }

  void _initFrom(Category category) {
    _existing = category;
    _name.text = category.name;
    _icon.text = category.icon ?? '';
    _color.text = category.color ?? '';
    _type = category.type;
    _initialized = true;
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final icon = _icon.text.trim().isEmpty ? null : _icon.text.trim();
      final color = _color.text.trim().isEmpty ? null : _color.text.trim();
      if (_existing == null) {
        await ref.read(createCategoryProvider)(
          name: _name.text,
          type: _type,
          icon: icon,
          color: color,
        );
      } else {
        await ref.read(updateCategoryProvider)(
          _existing!,
          name: _name.text,
          icon: icon,
          color: color,
        );
      }
      invalidateFinanceData(ref);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Invalid argument(s): ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.categoryId != null && !_initialized) {
      final category = ref
          .watch(categoriesProvider)
          .value
          ?.where((c) => c.id == widget.categoryId)
          .firstOrNull;
      if (category != null) _initFrom(category);
    }

    return FScaffold(
      header: FHeader.nested(
        title: Text(_existing == null ? 'New Category' : 'Edit Category'),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          FTextField(
            control: FTextFieldControl.managed(controller: _name),
            label: const Text('Category name'),
          ),
          const SizedBox(height: 12),
          if (_existing == null)
            FSelect<CategoryType>(
              items: {for (final t in CategoryType.values) t.label: t},
              control: FSelectControl.managed(
                initial: _type,
                onChange: (value) {
                  if (value != null) _type = value;
                },
              ),
              label: const Text('Type'),
            )
          else
            Text('Type: ${_existing!.type.label}'),
          const SizedBox(height: 12),
          FTextField(
            control: FTextFieldControl.managed(controller: _icon),
            label: const Text('Icon (optional)'),
            hint: 'e.g. food, transport',
          ),
          const SizedBox(height: 12),
          FTextField(
            control: FTextFieldControl.managed(controller: _color),
            label: const Text('Color (optional)'),
            hint: 'e.g. #FF5722',
          ),
          const SizedBox(height: 16),
          ErrorText(_error),
          FButton(
            onPress: _saving ? null : _save,
            child: Text(_saving ? 'Saving...' : 'Save'),
          ),
        ],
      ),
    );
  }
}
