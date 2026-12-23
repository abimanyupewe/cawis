import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child, required this.location});

  final Widget child;
  final String location;

  @override
  Widget build(BuildContext context) {
    final index = location.startsWith('/transactions')
        ? 1
        : location.startsWith('/accounts')
        ? 2
        : location.startsWith('/categories')
        ? 3
        : 0;

    return FScaffold(
      childPad: false,
      footer: FBottomNavigationBar(
        index: index,
        onChange: (i) => context.go(switch (i) {
          0 => '/dashboard',
          1 => '/transactions',
          2 => '/accounts',
          _ => '/categories',
        }),
        children: const [
          FBottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: Text('Dashboard'),
          ),
          FBottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: Text('Transactions'),
          ),
          FBottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: Text('Accounts'),
          ),
          FBottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: Text('Categories'),
          ),
        ],
      ),
      child: child,
    );
  }
}
