import 'package:get/get.dart';
import 'package:vr_converter_appsgrid/app/modules/home/views/home_view.dart';
import 'package:vr_converter_appsgrid/app/modules/home/views/subscription_view.dart';

import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/landing_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.LANDING;

  static final routes = [
     GetPage(
      name: _Paths.LANDING,
      page: () => const LandingView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.SUBSCRIPTION,
      page: () => const SubscriptionView(),
      binding: HomeBinding(),
    ),
  ];
}
