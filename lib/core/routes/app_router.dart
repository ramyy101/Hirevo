import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_view.dart';
import '../../features/auth/presentation/pages/register_view.dart';
import '../../features/home/presentation/pages/home_view.dart';
import '../../features/onboarding/presentation/pages/onboarding_view.dart';
import '../../features/splash/presentation/pages/splash_view.dart';

class AppRouter {
  static const splash = "/";
  static const onboarding = "/onboarding";
  static const login = "/login";
  static const register = "/register";
  static const home = "/home";

  static final router = GoRouter(
    initialLocation: splash,
    routes: [
      GoRoute(path: splash, builder: (context, state) => const SplashView()),
      GoRoute(
        path: onboarding,
        builder: (context, state) => const OnboardingView(),
      ),
      GoRoute(path: login, builder: (context, state) => const LoginView()),
      GoRoute(
        path: register,
        builder: (context, state) => const RegisterView(),
      ),
      GoRoute(path: home, builder: (context, state) => const HomeView()),
    ],
  );
}
