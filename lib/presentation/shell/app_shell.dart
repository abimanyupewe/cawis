import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child, required this.location});

  final Widget child;
  final String location;

  @override
  Widget build(BuildContext context) {
    final index = location.startsWith('/accounts')
        ? 1
        : location.startsWith('/categories')
        ? 2
        : 0;

    return FScaffold(
      childPad: false,
      footer: FBottomNavigationBar(
        index: index,
        onChange: (i) => context.go(switch (i) {
          0 => '/transactions',
          1 => '/accounts',
          _ => '/categories',
        }),
        children: [
          FBottomNavigationBarItem(
            icon: const Icon(Icons.receipt_long),
            label: const Text('Transactions'),
          ),
          FBottomNavigationBarItem(
            icon: const Icon(Icons.account_balance_wallet),
            label: const Text('Accounts'),
          ),
          FBottomNavigationBarItem(
            icon: const Icon(Icons.category),
            label: const Text('Categories'),
          ),
        ],
      ),
      child: child,
    );
  }
}
