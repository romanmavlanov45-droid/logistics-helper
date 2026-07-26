import 'package:flutter/material.dart';

import '../../features/auth/login_screen.dart';
import '../../features/auth/otp_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/cargo/cargo_list_screen.dart';
import '../../features/cargo/order_detail_screen.dart';
import '../../features/navigation/map_screen.dart';
import '../../features/payments/payment_screen.dart';
import '../../features/ai/chat_screen.dart';
import '../../features/ocr/scan_screen.dart';
import '../../features/contracts/contract_list_screen.dart';
import '../../features/subscription/subscription_screen.dart';
import '../../features/referrals/referral_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../widgets/home_shell.dart';

class AppRoutes {
  AppRoutes._();

  static const login = '/login';
  static const otp = '/otp';
  static const home = '/home';
  static const profile = '/profile';
  static const cargo = '/cargo';
  static const orderDetail = '/cargo/detail';
  static const map = '/map';
  static const payments = '/payments';
  static const chat = '/chat';
  static const scan = '/scan';
  static const contracts = '/contracts';
  static const subscription = '/subscription';
  static const referrals = '/referrals';
  static const settings = '/settings';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case otp:
        final phone = routeSettings.arguments as String? ?? '';
        return MaterialPageRoute(builder: (_) => OtpScreen(phone: phone));
      case home:
        return MaterialPageRoute(builder: (_) => const HomeShell());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case cargo:
        return MaterialPageRoute(builder: (_) => const CargoListScreen());
      case orderDetail:
        final orderId = routeSettings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => OrderDetailScreen(orderId: orderId),
        );
      case map:
        return MaterialPageRoute(builder: (_) => const MapScreen());
      case payments:
        return MaterialPageRoute(builder: (_) => const PaymentScreen());
      case chat:
        return MaterialPageRoute(builder: (_) => const ChatScreen());
      case scan:
        return MaterialPageRoute(builder: (_) => const ScanScreen());
      case contracts:
        return MaterialPageRoute(builder: (_) => const ContractListScreen());
      case subscription:
        return MaterialPageRoute(builder: (_) => const SubscriptionScreen());
      case referrals:
        return MaterialPageRoute(builder: (_) => const ReferralScreen());
      case settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      default:
        return MaterialPageRoute(builder: (_) => const HomeShell());
    }
  }
}
