import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/customers/view_models/customers_cubit.dart';
import '../../features/customers/views/customers_list_view.dart';
import '../../features/dashboard/view_models/dashboard_cubit.dart';
import '../../features/dashboard/views/dashboard_view.dart';
import '../../features/orders/view_models/orders_cubit.dart';
import '../../features/orders/views/orders_list_view.dart';
import '../../features/products/view_models/products_cubit.dart';
import '../../features/products/views/products_list_view.dart';
import '../../features/settings/views/more_menu_view.dart';
import '../constants/app_colors.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  void _switchTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => DashboardCubit()..load()),
        BlocProvider(create: (_) => OrdersCubit()..load()),
        BlocProvider(create: (_) => ProductsCubit()..load()),
        BlocProvider(create: (_) => CustomersCubit()..load()),
      ],
      child: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            DashboardView(onSwitchTab: _switchTab),
            const OrdersListView(),
            const ProductsListView(),
            const CustomersListView(),
            const MoreMenuView(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _switchTab,
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.primaryLight,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded, color: AppColors.primaryDark),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded, color: AppColors.primaryDark),
              label: 'Orders',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2_rounded, color: AppColors.primaryDark),
              label: 'Products',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline_rounded),
              selectedIcon: Icon(Icons.people_rounded, color: AppColors.primaryDark),
              label: 'Customers',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_rounded),
              selectedIcon: Icon(Icons.menu_open_rounded, color: AppColors.primaryDark),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }
}
