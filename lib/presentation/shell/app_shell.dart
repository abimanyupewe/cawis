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
        : location.startsWith('/pockets')
        ? 2
        : location.startsWith('/goals')
        ? 3
        : location.startsWith('/dashboard')
        ? 0
        : 4;

    return FScaffold(
      childPad: false,
      footer: FBottomNavigationBar(
        index: index,
        onChange: (i) => context.go(switch (i) {
          0 => '/dashboard',
          1 => '/transactions',
          2 => '/pockets',
          3 => '/goals',
          _ => '/profile',
        }),
        children: const [
          FBottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: Text('Home'),
          ),
          FBottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: Text('Transactions'),
          ),
          FBottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: Text('Pockets'),
          ),
          FBottomNavigationBarItem(
            icon: Icon(Icons.flag_outlined),
            label: Text('Goals'),
          ),
          FBottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: Text('Profile'),
          ),
        ],
      ),
      child: child,
    );
  }
}
