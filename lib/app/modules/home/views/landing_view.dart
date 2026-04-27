import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vr_converter_appsgrid/app/modules/home/controllers/ads_controller.dart';
import 'package:vr_converter_appsgrid/app/modules/home/controllers/openad_controller.dart';
import 'package:vr_converter_appsgrid/app/modules/home/widgets/language_picker.dart';
import 'package:vr_converter_appsgrid/app/routes/app_pages.dart';
import 'package:vr_converter_appsgrid/app/utils/extensions.dart';
import 'package:vr_converter_appsgrid/app/utils/functions.dart';
import 'package:vr_converter_appsgrid/app/utils/helpers.dart';
import 'package:vr_converter_appsgrid/main.dart';

class LandingView extends StatefulWidget {
  const LandingView({Key? key}) : super(key: key);

  @override
  State<LandingView> createState() => _LandingViewState();
}

class _LandingViewState extends State<LandingView> with WidgetsBindingObserver{

 AppOpenAdManager appOpenAdManager = AppOpenAdManager();
bool isLoading=true;
 GoogleAdsController ads=Get.find();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeSplash();
  }

  Future<void> _initializeSplash() async {
    await ads.restoreSubscriptionFromStore();
    if (!mounted) return;

    if (ads.startopenStatus == true) {
      appOpenAdManager.loadAd();
    }
    if (ads.openadStatus == true) {
      appOpenAdManager.showStartOpenAd();
    }
    if (ads.startint == null && ads.startintStatus == true) {
      ads.createstartint();
    }

    Future.delayed(const Duration(seconds: 6), () {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
    });
  }

  
  // bool isPaused = false;
  // @override
  // void didChangeAppLifecycleState(AppLifecycleState state) {
  //   super.didChangeAppLifecycleState(state);
  //   if (state == AppLifecycleState.paused) {
  //     isPaused = true;
  //   }
  //   if (state == AppLifecycleState.resumed && isPaused) {
  //     print("Resumed==========================");
  //     if (ads.openadStatus == true) {
  //       appOpenAdManager.showAdIfAvailable();
  //     }
  //     isPaused = false;
  //   }
  // }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ColorHelper.blackColor,
        body: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Column(children: [
              10.SpaceX,
              BounceInDown(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Container(
                    margin: const EdgeInsets.all(10),
                    height: 50,
                    width: 50,
                    decoration: const BoxDecoration(boxShadow: [
                      BoxShadow(
                        color: Colors.white,
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: Offset(0, 1),
                      ),
                    ], shape: BoxShape.circle, color: ColorHelper.greenColor),
                    child: IconButton(
                        onPressed: () async {

                           var value =
                                await LanguagePicker(context, prefs);
                            if (value == true) {
                              setState(() {});
                            }
                        }, icon: const Icon(Icons.translate)),
                  ),
                ),
              ),
              15.SpaceX,
              FadeInLeftBig(
                child: Align(
                  alignment: Alignment.topRight,
                  child: SizedBox(
                      height: Get.height * .33,
                      child: Image.asset(ImageHelper.landingLogo)),
                ),
              ),
              BounceInUp(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                          text: const TextSpan(
                              text: 'VR',
                              style: TextStyle(
                                  color: ColorHelper.greenColor,
                                  fontSize: 20,
                                  fontFamily: "Bruno"),
                              children: <TextSpan>[
                                TextSpan(
                                    text: ' VIDEO CONVERTER & PLAYER',
                                    style: TextStyle(
                                      color: ColorHelper.whiteColor,
                                    ))
                              ]),
                          textScaler: TextScaler.linear(
                              ScaleSize.textScaleFactor(context))),
                      15.SpaceX,
                      BounceInDown(
                        child: SizedBox(
                          width: Get.width * .7,
                          child: Text(
                            "Enjoy any video with your virtual really headset 2D OR 3D, 180 or 360, Side by Side",
                            textScaleFactor: ScaleSize.textScaleFactor(context),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      10.SpaceX,
                    ],
                  ),
                ),
              ),
              const Spacer(),
              BounceInDown(
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                          height: Get.height * .17,
                          child: Image.asset(ImageHelper.startBg)),
                      TextButton(
                        onPressed: () {
                          Get.toNamed(Routes.SUBSCRIPTION);
                        },
                        child: Text(
                          "START",
                          textScaleFactor: ScaleSize.textScaleFactor(context),
                          style: const TextStyle(
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.bold,
                              color: ColorHelper.blackColor,
                              fontSize: 20),
                        ),
                      )
                    ],
                  ),
                ),
              ),
              const Spacer(),
            ]),
          ),
        ));
  }
}
