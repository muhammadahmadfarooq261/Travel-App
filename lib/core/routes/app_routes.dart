import 'package:material_ui/material_ui.dart';
import '../../data/models/destination.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/verify_email_screen.dart';
import '../../features/detail/destination_detail_screen.dart';
import '../../features/favorites/favorites_screen.dart';
import '../../features/main/main_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/profile/add_card_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/help_support_screen.dart';
import '../../features/profile/my_bookings_screen.dart';
import '../../features/profile/payment_methods_screen.dart';
import '../../features/profile/privacy_policy_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String onboarding = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String verifyEmail = '/verify-email';
  static const String forgotPassword = '/forgot-password';
  static const String main = '/main';
  static const String detail = '/detail';
  static const String favorites = '/favorites';
  static const String editProfile = '/edit-profile';
  static const String paymentMethods = '/payment-methods';
  static const String addCard = '/add-card';
  static const String myBookings = '/my-bookings';
  static const String help = '/help';
  static const String privacy = '/privacy';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case onboarding:
        return _route(OnboardingScreen(), settings);
      case login:
        return _route(LoginScreen(), settings);
      case verifyEmail:
        return _route( VerifyEmailScreen(), settings);
      case register:
        return _route( RegisterScreen(), settings);
      case forgotPassword:
        return _route(
          ForgotPasswordScreen(initialEmail: (settings.arguments as String?) ?? ''),
          settings,
        );
      case main:
        return _route(MainScreen(), settings);
      case detail:
        return _route(DestinationDetailScreen(destination: settings.arguments as Destination), settings);
      case favorites:
        return _route( FavoritesScreen(), settings);
      case editProfile:
        return _route( EditProfileScreen(), settings);
      case paymentMethods:
        return _route(PaymentMethodsScreen(), settings);
      case addCard:
        return _route( AddCardScreen(), settings);
      case myBookings:
        return _route(MyBookingsScreen(), settings);
      case help:
        return _route(HelpSupportScreen(), settings);
      case privacy:
        return _route( PrivacyPolicyScreen(), settings);
      default:
        return _route(Scaffold(body: Center(child: Text('Page not found'))), settings);
    }
  }

  static Route<T> _route<T>(Widget page, [RouteSettings? settings]) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 350),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0.08, 0), end: Offset.zero)
                .animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
