import 'package:get/get.dart';
import '../modules/auth/auth_binding.dart';
import '../modules/auth/login_view.dart';
import '../modules/auth/register_view.dart';
import '../modules/auth/splash_view.dart';
import '../modules/customer/customer_binding.dart';
import '../modules/customer/customer_detail_view.dart';
import '../modules/customer/customer_form_view.dart';
import '../modules/customer/customer_list_view.dart';
import '../modules/dashboard/dashboard_binding.dart';
import '../modules/dashboard/dashboard_view.dart';
import '../modules/debt/debt_binding.dart';
import '../modules/debt/debt_detail_view.dart';
import '../modules/debt/debt_form_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.SPLASH,
      page: () => const SplashView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.LOGIN,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.REGISTER,
      page: () => const RegisterView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.DASHBOARD,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: AppRoutes.CUSTOMERS,
      page: () => const CustomerListView(),
      binding: CustomerBinding(),
    ),
    GetPage(
      name: AppRoutes.CUSTOMER_FORM,
      page: () => const CustomerFormView(),
      binding: CustomerBinding(),
    ),
    GetPage(
      name: AppRoutes.CUSTOMER_DETAIL,
      page: () => const CustomerDetailView(),
      binding: CustomerBinding(),
    ),
    GetPage(
      name: AppRoutes.DEBT_FORM,
      page: () => const DebtFormView(),
      binding: DebtBinding(),
    ),
    GetPage(
      name: AppRoutes.DEBT_DETAIL,
      page: () => const DebtDetailView(),
      binding: DebtBinding(),
    ),
  ];
}