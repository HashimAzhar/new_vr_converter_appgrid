import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vr_converter_appsgrid/app/modules/home/widgets/language_picker.dart';
import 'package:vr_converter_appsgrid/app/routes/app_pages.dart';
import 'package:vr_converter_appsgrid/app/utils/helpers.dart';
import 'package:vr_converter_appsgrid/main.dart';

class DrawerWidget extends StatefulWidget {
  const DrawerWidget({super.key});

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
  static final Uri _privacyPolicyUrl = Uri.parse(
    'https://sites.google.com/view/3d-vr-converter/home',
  );
  static final Uri _iosAppsUrl = Uri.parse(
    'https://apps.apple.com/us/developer/usman-ashraf/id1844331540',
  );
  static final Uri _androidAppUrl = Uri.parse(
    'https://play.google.com/store/apps/details?id=com.appsgrid.vr.video.player&hl=en&gl=US',
  );

  @override
  Widget build(BuildContext context) {
    double myheight = MediaQuery.of(context).size.height;
    double mywidth = MediaQuery.of(context).size.width;

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topRight: Radius.circular(60),
        bottomRight: Radius.circular(60),
      ),
      child: Container(
        width: mywidth * 0.75,
        decoration: const BoxDecoration(
          border: GradientBoxBorder(
            gradient: LinearGradient(
              begin: Alignment.bottomRight,
              end: Alignment.topRight,
              colors: [Colors.black, Colors.black],
            ),
            width: 3,
          ),
          borderRadius: BorderRadius.all(Radius.circular(55)),
        ),
        child: Drawer(
          backgroundColor: ColorHelper.greenColor,
          child: SafeArea(
            child: Stack(
              children: [
                ListView(
                  shrinkWrap: true,
                  physics:
                      const NeverScrollableScrollPhysics(), // Disable scrolling effect
                  children: [
                    const SizedBox(height: 15),

                    Column(
                      children: [
                        Container(
                          alignment: Alignment.center,
                          margin: const EdgeInsets.only(top: 8),
                          child: Text(
                            'App Name'.tr,
                            style: TextStyle(
                              letterSpacing: 1,
                              color: Colors.black,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(50)),

                          child: Center(
                            child: Container(
                              height: myheight * 0.1,

                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(50),
                                ),
                              ),
                              child: Image.asset(
                                'assets/images/app-icon.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        Container(
                          child: Text(
                            '${'Version'.tr} 1.0.6',
                            style: const TextStyle(color: Colors.black),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // const Divider(),
                    Container(
                      height: myheight,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.only(
                          bottomRight: Radius.circular(49),
                        ),
                        color: Color(0xff283638),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),

                          ListTile(
                            leading: const Icon(
                              Icons.workspace_premium,
                              color: Colors.white,
                            ),
                            title: const Text(
                              'Subscription',
                              style: TextStyle(color: Colors.white),
                            ),
                            onTap: () {
                              Navigator.of(context).pop();
                              Get.toNamed(Routes.SUBSCRIPTION);
                            },
                          ),

                          ListTile(
                            leading: const Icon(
                              Icons.language,
                              color: Colors.white,
                            ),
                            title: Text(
                              'Drawer Languages'.tr,
                              style: const TextStyle(color: Colors.white),
                            ),
                            onTap: () async {
                              await LanguagePicker(context, prefs);
                            },
                          ),

                          ListTile(
                            leading: const Icon(
                              Icons.lock,
                              color: Colors.white,
                            ),
                            title: Text(
                              'Privacy Policy'.tr,
                              style: const TextStyle(color: Colors.white),
                            ),
                            onTap: () async {
                              await launchUrl(
                                _privacyPolicyUrl,
                                mode: LaunchMode.externalApplication,
                              );
                            },
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.share,
                              color: Colors.white,
                            ),
                            title: Text(
                              'Share app'.tr,
                              style: const TextStyle(color: Colors.white),
                            ),
                            onTap: () async {
                              final Uri shareUrl = Platform.isIOS
                                  ? _iosAppsUrl
                                  : _androidAppUrl;
                              final renderBox =
                                  context.findRenderObject() as RenderBox?;
                              final shareOrigin = renderBox != null
                                  ? (renderBox.localToGlobal(Offset.zero) &
                                        renderBox.size)
                                  : null;
                              if (Platform.isAndroid) {
                                await Share.share(
                                  'Best VR video converter app: $shareUrl',
                                  sharePositionOrigin: shareOrigin,
                                );
                              } else if (Platform.isIOS) {
                                await Share.share(
                                  'Best VR video converter app: $shareUrl',
                                  sharePositionOrigin: shareOrigin,
                                );
                              }
                            },
                          ),
                          // ListTile(
                          //   leading: const Icon(
                          //     Icons.thumb_up,
                          //     color: Colors.black,
                          //   ),
                          //   title: Text(
                          //     'Rate App'.tr,
                          //     style: const TextStyle(
                          //       color: Colors.black,
                          //     ),
                          //   ),
                          //   onTap: () async {
                          //     if (Platform.isAndroid) {
                          //       await launchUrl(_androidAppUrl,
                          //           mode: LaunchMode.externalApplication);
                          //     } else if (Platform.isIOS) {
                          //       await launchUrl(_iosAppsUrl,
                          //           mode: LaunchMode.externalApplication);
                          //     }
                          //   },
                          // ),
                          ListTile(
                            leading: const Icon(
                              Icons.apps,
                              color: Colors.white,
                            ),
                            title: Text(
                              'Try More Apps'.tr,
                              style: const TextStyle(color: Colors.white),
                            ),
                            onTap: () async {
                              final Uri moreAppsUrl = Platform.isIOS
                                  ? _iosAppsUrl
                                  : _androidAppUrl;
                              await launchUrl(
                                moreAppsUrl,
                                mode: LaunchMode.externalApplication,
                              );
                            },
                          ),

                          ListTile(
                            leading: const Icon(
                              Icons.feedback,
                              color: Colors.white,
                            ),
                            title: Text(
                              'Feedback'.tr,
                              style: const TextStyle(color: Colors.white),
                            ),
                            onTap: () async {
                              if (Platform.isAndroid) {
                                String email = Uri.encodeComponent(
                                  "Khastechdeveloper@gmail.com",
                                );
                                String subject = Uri.encodeComponent(
                                  "${'App Name'.tr} Feedback",
                                );
                                String body = Uri.encodeComponent(
                                  "Hi! I'm a ${'App Name'.tr} user.",
                                );
                                debugPrint(subject); //output: Instrument%20App
                                Uri mail = Uri.parse(
                                  "mailto:$email?subject=$subject&body=$body",
                                );
                                if (await launchUrl(mail)) {
                                  //email app opened
                                } else {
                                  //email app is not opened
                                }
                              } else if (Platform.isIOS) {
                                String email = Uri.encodeComponent(
                                  "Khastechdeveloper@gmail.com",
                                );
                                String subject = Uri.encodeComponent(
                                  "${'App Name'.tr} Feedback",
                                );
                                String body = Uri.encodeComponent(
                                  "Hi! I'm a ${'App Name'.tr} user.",
                                );
                                debugPrint(subject); //output: Instrument%20App
                                Uri mail = Uri.parse(
                                  "mailto:$email?subject=$subject&body=$body",
                                );
                                if (await launchUrl(mail)) {
                                  //email app opened
                                } else {
                                  //email app is not opened
                                }
                              }
                            },
                          ),

                          ListTile(
                            leading: const Icon(
                              Icons.exit_to_app,
                              color: Colors.white,
                            ),
                            title: Text(
                              'Exit'.tr,
                              style: const TextStyle(color: Colors.white),
                            ),
                            onTap: () {
                              _showExitDialog();
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  //============ Exit Dialog ======================
  // Exit Dialog=========
  Future<bool> _showExitDialog() async {
    return await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.ltr,
        child: AlertDialog(
          backgroundColor: ColorHelper.greenColor,

          title: Text(
            "Exit app".tr,
            style: const TextStyle(color: Colors.black),
          ),
          content: Text(
            "Do you want to Exit this app?".tr,
            style: const TextStyle(color: Colors.black),
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              icon: const Icon(Icons.cancel, color: Colors.black),
              label: Text('No'.tr, style: const TextStyle(color: Colors.black)),
            ),
            TextButton.icon(
              onPressed: () {
                SystemNavigator.pop();
              },
              icon: const Icon(Icons.logout, color: Colors.black),
              label: Text(
                'Yes'.tr,
                style: const TextStyle(color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
