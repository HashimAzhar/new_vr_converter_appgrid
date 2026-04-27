import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:vr_converter_appsgrid/app/modules/home/controllers/home_controller.dart';
import 'package:vr_converter_appsgrid/app/routes/app_pages.dart';
import 'package:vr_converter_appsgrid/app/utils/Languages.dart';
import 'package:vr_converter_appsgrid/app/utils/constants.dart';

late SharedPreferences prefs;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase init — wrapped so a config mismatch doesn't crash the app
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init failed (app will continue without it): $e');
  }

  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

  prefs = await SharedPreferences.getInstance();
  selectedLang = prefs.getString('lang') ?? "en";

  await initialize();
  await Hive.initFlutter();
  await Hive.openBox('playlist');
  await Hive.openBox('favourites');
  await Hive.openBox('last_played');
  await Hive.openBox('playlists');
  await Hive.openBox('playlist_items');

  // MobileAds init — wrapped so an AdMob ID mismatch doesn't crash the app
  try {
    await MobileAds.instance.initialize();
    if (kDebugMode) {
      MobileAds.instance.initialize().then((initializationStatus) {
        initializationStatus.adapterStatuses.forEach((key, value) {
          debugPrint('Adapter status for $key: ${value.description}');
        });
      });
      await MobileAds.instance
          .updateRequestConfiguration(RequestConfiguration(testDeviceIds: [
        '00F9C1E18D6642E1EA79D573ED05E529',
        '9875567375D8E0F2A1FE0D7ED9C69CBD',
        'C73D349CE612F252E7CC24ACCDD193EB',
        '207F634965BDB8A1770F48FCBDCC687E',
        '608354B9C20C9712E0DDD21BF1B87519',
        '259B8E84159393A011811CF8414D3001',
        'DC70E32DDC2878521A736B5CF7868630',
        '00ef33fa-9a30-4cd7-9cfb-0653f3de2b83'
      ]));
    }
  } catch (e) {
    debugPrint('MobileAds init failed (app will continue without ads): $e');
  }

  Get.put(HomeController(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      translations: Languages(),
      locale: Locale(selectedLang.toString()),
      fallbackLocale: const Locale('en', 'US'),
      builder: (BuildContext context, Widget? child) {
        final MediaQueryData data = MediaQuery.of(context);
        return MediaQuery(
          data: data.copyWith(
            textScaler: const TextScaler.linear(1.0),
          ),
          child: child!,
        );
      },
      title: 'App Name'.tr,
      navigatorKey: navigatorKey,
      getPages: AppPages.routes,
      initialRoute: AppPages.INITIAL,
      theme: ThemeData(fontFamily: "Candara"),
    );
  }
}
