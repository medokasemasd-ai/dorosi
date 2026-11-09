import 'package:flutter/material.dart';

import '../store.dart';
import 'payments_page.dart';
import 'schedule_page.dart';
import 'theme.dart';
import 'students_page.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

/// The open tab, so other pages can switch it.
final shellTab = ValueNotifier<int>(0);

class _ShellState extends State<Shell> {
  int get _tab => shellTab.value;

  @override
  void initState() {
    super.initState();
    shellTab.value = 0;
    shellTab.addListener(_changed);
  }

  @override
  void dispose() {
    shellTab.removeListener(_changed);
    super.dispose();
  }

  void _changed() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    if (!store.loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      body: IndexedStack(index: _tab, children: [const SchedulePage(), const StudentsPage(), const PaymentsPage()]),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (store.showcase)
            Material(
              color: AppColors.partialSoft,
              child: InkWell(
                onTap: () => store.setShowcase(false),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.visibility_outlined, size: 18, color: AppColors.partial),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'وضع العرض: دي بيانات تجريبية',
                          style: TextStyle(color: AppColors.partial, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        'خروج',
                        style: TextStyle(color: AppColors.partial, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => shellTab.value = i,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: 'الجدول',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people),
                label: 'الطلاب',
              ),
              NavigationDestination(
                icon: Icon(Icons.payments_outlined),
                selectedIcon: Icon(Icons.payments),
                label: 'الدفع',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
