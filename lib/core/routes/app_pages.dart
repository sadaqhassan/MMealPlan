import 'package:get/get.dart';
import 'package:mmealplan/core/routes/app_routes.dart';
import 'package:mmealplan/modules/auth/bindings/auth_binding.dart';
import 'package:mmealplan/modules/auth/views/login_view.dart';
import 'package:mmealplan/modules/auth/views/register_view.dart';
import 'package:mmealplan/modules/auth/views/splash_view.dart';
import 'package:mmealplan/modules/auth/views/onboarding_view.dart';
import 'package:mmealplan/modules/home/bindings/home_binding.dart';
import 'package:mmealplan/modules/home/views/dashboard_view.dart';

class AppPages {
  static const initial = AppRoutes.splash;

  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardView(),
      binding: HomeBinding(),
    ),
  ];
}
