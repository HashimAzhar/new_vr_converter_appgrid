import 'package:get/get.dart';
import 'package:vr_converter_appsgrid/app/modules/home/controllers/ads_controller.dart';

class AppOpenAdManager {
  final GoogleAdsController adController = Get.find<GoogleAdsController>();

  void showStartOpenAd() {
    adController.showStartOpenAd();
  }

  void loadAd() => adController.loadAd();

  void showAdIfAvailable() {
    adController.showAdIfAvailable();
  }
}
