import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/audit_logs/view_models/audit_logs_cubit.dart';
import '../../features/audit_logs/views/audit_logs_view.dart';
import '../../features/customers/models/customer_model.dart';
import '../../features/customers/view_models/customer_form_cubit.dart';
import '../../features/customers/view_models/customer_ledger_cubit.dart';
import '../../features/customers/views/customer_form_view.dart';
import '../../features/customers/views/customer_ledger_view.dart';
import '../../features/orders/view_models/create_order_cubit.dart';
import '../../features/orders/view_models/order_detail_cubit.dart';
import '../../features/orders/views/create_order_view.dart';
import '../../features/orders/views/order_detail_view.dart';
import '../../features/payments/view_models/payments_cubit.dart';
import '../../features/payments/views/payments_list_view.dart';
import '../../features/products/models/product_model.dart';
import '../../features/products/view_models/product_detail_cubit.dart';
import '../../features/products/view_models/product_form_cubit.dart';
import '../../features/products/views/product_detail_view.dart';
import '../../features/products/views/product_form_view.dart';
import '../../features/reports/view_models/reports_cubit.dart';
import '../../features/reports/views/reports_view.dart';
import '../../features/settings/view_models/settings_cubit.dart';
import '../../features/settings/views/settings_view.dart';
import '../../features/staff/view_models/staff_cubit.dart';
import '../../features/staff/views/staff_list_view.dart';
import '../../view_models/auth/sign_in_cubit.dart';
import '../../view_models/auth/sign_up_cubit.dart';
import '../../view_models/onboarding/onboarding_cubit.dart';
import '../../view_models/splash/splash_cubit.dart';
import '../../views/auth/sign_in_view.dart';
import '../../views/auth/sign_up_view.dart';
import '../../views/onboarding/onboarding_view.dart';
import '../../views/splash/splash_view.dart';
import 'app_routes.dart';
import 'main_shell.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => SplashCubit()..initializeApp(),
            child: const SplashView(),
          ),
        );
      case AppRoutes.onboarding:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => OnboardingCubit()..loadSlides(),
            child: const OnboardingView(),
          ),
        );
      case AppRoutes.signIn:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => SignInCubit(),
            child: const SignInView(),
          ),
        );
      case AppRoutes.signUp:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => SignUpCubit(),
            child: const SignUpView(),
          ),
        );
      case AppRoutes.mainShell:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShell(),
        );
      case AppRoutes.productDetail:
        final productId = settings.arguments as String;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => ProductDetailCubit(productId: productId)..load(),
            child: const ProductDetailView(),
          ),
        );
      case AppRoutes.productForm:
        final existing = settings.arguments as ProductModel?;
        return MaterialPageRoute<ProductModel?>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => ProductFormCubit(),
            child: ProductFormView(existing: existing),
          ),
        );
      case AppRoutes.customerLedger:
        final customerId = settings.arguments as String;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => CustomerLedgerCubit(customerId: customerId)..load(),
            child: const CustomerLedgerView(),
          ),
        );
      case AppRoutes.customerForm:
        final existing = settings.arguments as CustomerModel?;
        return MaterialPageRoute<CustomerModel?>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => CustomerFormCubit(),
            child: CustomerFormView(existing: existing),
          ),
        );
      case AppRoutes.createOrder:
        final customerId = settings.arguments as String?;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) =>
                CreateOrderCubit(initialCustomerId: customerId)..load(),
            child: const CreateOrderView(),
          ),
        );
      case AppRoutes.orderDetail:
        final orderId = settings.arguments as String;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => OrderDetailCubit(orderId: orderId)..load(),
            child: const OrderDetailView(),
          ),
        );
      case AppRoutes.payments:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => PaymentsCubit()..load(),
            child: const PaymentsListView(),
          ),
        );
      case AppRoutes.staff:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => StaffCubit()..load(),
            child: const StaffListView(),
          ),
        );
      case AppRoutes.reports:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => ReportsCubit()..load(),
            child: const ReportsView(),
          ),
        );
      case AppRoutes.auditLogs:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => AuditLogsCubit()..load(),
            child: const AuditLogsView(),
          ),
        );
      case AppRoutes.settings:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => SettingsCubit(),
            child: const SettingsView(),
          ),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Route not found'),
            ),
          ),
        );
    }
  }
}
