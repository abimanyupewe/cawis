import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/use_case_providers.dart';
import '../../domain/entities/pocket.dart';
import '../state_providers.dart';
import '../widgets/error_text.dart';

class PocketFormPage extends ConsumerStatefulWidget {
  const PocketFormPage({super.key, this.pocketId});

  final String? pocketId;

  @override
  ConsumerState<PocketFormPage> createState() => _PocketFormPageState();
}

class _PocketFormPageState extends ConsumerState<PocketFormPage> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  Pocket? _existing;
  bool _initialized = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _initFrom(Pocket pocket) {
    _existing = pocket;
    _name.text = pocket.name;
    _description.text = pocket.description ?? '';
    _initialized = true;
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (_existing == null) {
        await ref.read(createPocketProvider)(
          name: _name.text,
          description: _description.text,
        );
      } else {
        await ref.read(updatePocketProvider)(
          _existing!,
          name: _name.text,
          description: _description.text,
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
    if (widget.pocketId != null && !_initialized) {
      final pocket = ref
          .watch(pocketsProvider)
          .value
          ?.where((p) => p.id == widget.pocketId)
          .firstOrNull;
      if (pocket != null) _initFrom(pocket);
    }

    return FScaffold(
      header: FHeader.nested(
        title: Text(_existing == null ? 'New Pocket' : 'Edit Pocket'),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          FTextField(
            control: FTextFieldControl.managed(controller: _name),
            label: const Text('Pocket name'),
            hint: 'e.g. Emergency Fund',
          ),
          const SizedBox(height: 12),
          FTextField(
            control: FTextFieldControl.managed(controller: _description),
            label: const Text('Description (optional)'),
            hint: 'e.g. 6 months of expenses',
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
