import 'dart:io';

import 'package:animate_do/animate_do.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:vr_converter_appsgrid/app/modules/home/controllers/ads_controller.dart';
import 'package:vr_converter_appsgrid/app/modules/home/views/image_library_view.dart';
import 'package:vr_converter_appsgrid/app/modules/home/views/playlist_page.dart';
import 'package:vr_converter_appsgrid/app/modules/home/views/video_library_view.dart';
import 'package:vr_converter_appsgrid/app/modules/home/widgets/home_button.dart';
import 'package:vr_converter_appsgrid/app/utils/app_analytics.dart';
import 'package:vr_converter_appsgrid/app/utils/drawer.dart';
import 'package:vr_converter_appsgrid/app/utils/extensions.dart';
import 'package:vr_converter_appsgrid/app/utils/functions.dart';
import 'package:vr_converter_appsgrid/app/utils/helpers.dart';

import '../controllers/home_controller.dart';

class HomeView extends StatefulWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  GoogleAdsController ads = Get.find();
  HomeController controller = Get.find();
  @override
  void initState() {
    super.initState();

    if (ads.bannerStatus == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ads.createnativebanner(context);
        }
      });
    }
    if (ads.playlistInt == null && ads.playlistStatus == true) {
      ads.createplaylistintad();
    }
    if (controller.apps.isEmpty) {
      controller.getapps();
    }
  }

  int index = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: DrawerWidget(),
      key: _scaffoldKey,
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: ColorHelper.greenColor,
        leading: IconButton(
          onPressed: () {
            _scaffoldKey.currentState!.openDrawer();
          },
          icon: SvgPicture.asset(ImageHelper.drawer),
        ),
        title: Text(
          
          'Categories'.tr,
          textScaleFactor: ScaleSize.textScaleFactor(context),
          style: const TextStyle(
            color: ColorHelper.blackColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      backgroundColor: ColorHelper.blackColor,
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(8.0),
          child: Center(
            child: Column(
              children: [
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    BounceInDown(
                      child: HomeButton(
                        image: ImageHelper.photolibrary,
                        text: 'Photo Library',
                        ontap: () async {
                          if (!await _canProceedForCurrentUser(context)) return;
                          AppAnalytics.photoLibraryClick();
                          final permission = await Requests.photoPermission();
                          debugPrint('permission : $permission');
                          if (permission) {
                            // if (isPlaylistShown) {
                            //   if (ads.startintStatus == true &&
                            //       ads.startint != null) {
                            //     ads.showstartintad();
                            //   }
                            // } else {
                            //   if (ads.playlistStatus == true &&
                            //       ads.playlistInt != null) {
                            //     ads.showplaylistintad();
                            //     isPlaylistShown = true;
                            //   }
                            // }
                            Get.to(const ImageLibrary());
                          }
                        },
                      ),
                    ),
                    15.SpaceY,

                    BounceInDown(
                      child: HomeButton(
                        image: ImageHelper.videolibrary,
                        text: 'Video Library',
                        ontap: () async {
                          if (!await _canProceedForCurrentUser(context)) return;
                          AppAnalytics.videoLibraryClick();
                          final permission = await Requests.videoPermission();
                          debugPrint('permission : $permission');
                          if (permission) {
                            Get.to(const VideoLibrary());
                          }
                        },
                      ),
                    ),
                  ],
                ),
                15.SpaceX,
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    BounceInUp(
                      child: HomeButton(
                        image: ImageHelper.playlist,
                        text: 'Playlists',
                        ontap: () {
                          _canProceedForCurrentUser(context).then((canProceed) {
                            if (!canProceed) return;
                            AppAnalytics.playlistClick();
                            Get.to(const PlayListPage());
                          });
                        },
                      ),
                    ),

                    15.SpaceY,
                    BounceInUp(
                      child: HomeButton(
                        image: ImageHelper.download,
                        text: 'Download',
                        ontap: () async {
                          if (!await _canProceedForCurrentUser(context)) return;
                          AppAnalytics.downloadClick();
                          final bool hasInternet = await _hasWorkingInternet();
                          if (!hasInternet) {
                            _showInternetRequiredDialog(context);
                            return;
                          }
                          bool? result = await showCustomAlertDialog(context);
                          if (result == true &&
                              controller.urlController.text.isNotEmpty) {
                            bool validURL = Requests.isValidUrl(
                              controller.urlController.text,
                            );
                            if (validURL == true) {
                              final executeDownload = () async {
                                try {
                                  Requests.showLoader();
                                  log('Valid URL');
                                  controller.urlNode.unfocus();
                                  final enteredUrl = controller.urlController.text.trim();

                                  File? file = await controller
                                      .downloadAndCheckFileType(
                                        controller.urlController.text,
                                      );
                                  if (Get.isDialogOpen ?? false) {
                                    Get.back();
                                  }
                                  if (file == null) {
                                    if (controller.resolvedRemoteVideoUrl.isNotEmpty) {
                                      await controller.addLastPlayedUrl(
                                        sourceUrl: enteredUrl,
                                        localPath: controller.resolvedRemoteVideoUrl,
                                        isImage: false,
                                      );
                                      Get.to(
                                        VideoPlayerPage(
                                          videoUrl: controller.resolvedRemoteVideoUrl,
                                        ),
                                      );
                                    }
                                    return;
                                  }
                                  if (enteredUrl.isNotEmpty) {
                                    await controller.addLastPlayedUrl(
                                      sourceUrl: enteredUrl,
                                      localPath: file.path,
                                      isImage: controller.isImage,
                                    );
                                  }
                                  if (controller.isImage == true) {
                                    Get.to(ImagePlayerPage(path: file.path));
                                  } else if (controller.isImage == false) {
                                    Get.to(VideoPlayerPage(filePath: file.path));
                                  }
                                } catch (e) {
                                  if (Get.isDialogOpen ?? false) {
                                    Get.back();
                                  }
                                  debugPrint(e.toString());
                                } finally {
                                  controller.urlController.text = '';
                                }
                              };
                              if (ads.isSubscribed.value) {
                                await executeDownload();
                              } else {
                                ads.createRewardedAd(executeDownload, context);
                              }
                            } else {
                              Requests.snackBar('InValid Url'.tr);
                              log('InValid URL');
                              controller.urlController.text = '';
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
                // Expanded(
                //   child: Container(
                //     margin: const EdgeInsets.only(bottom: 20),
                //     child: ListView(
                //       children: [
                //         Obx(() {
                //           return controller.apps.isNotEmpty
                //               ? SizedBox(
                //                   width: double.infinity,
                //                   child: Column(
                //                     children: [
                //                       const SizedBox(height: 10),
                //                       Padding(
                //                         padding: const EdgeInsets.all(8.0),
                //                         child: Container(
                //                           decoration: BoxDecoration(
                //                             borderRadius: BorderRadius.circular(
                //                               17,
                //                             ),
                //                           ),
                //                           child: CarouselSlider.builder(
                //                             itemCount: controller.apps.length,
                //                             itemBuilder:
                //                                 (
                //                                   BuildContext context,
                //                                   int itemIndex,
                //                                   int pageViewIndex,
                //                                 ) {
                //                                   index = itemIndex;
                //                                   WidgetsBinding.instance
                //                                       .addPostFrameCallback((
                //                                         _,
                //                                       ) {
                //                                         setState(() {});
                //                                       });
                //                                   return AssetImageContainer(
                //                                     ontap: () {
                //                                       final Uri url = Uri.parse(
                //                                         controller
                //                                                 .apps[itemIndex]
                //                                                 .link ??
                //                                             '',
                //                                       );
                //                                       if (controller
                //                                               .apps[itemIndex]
                //                                               .link !=
                //                                           '') {
                //                                         launchUrl(
                //                                           url,
                //                                           mode: LaunchMode
                //                                               .externalApplication,
                //                                         );
                //                                       }
                //                                     },
                //                                     img:
                //                                         controller
                //                                             .apps[itemIndex]
                //                                             .ad ??
                //                                         '',
                //                                   );
                //                                 },
                //                             options: CarouselOptions(
                //                               enlargeCenterPage: true,
                //                               autoPlay: true,
                //                               aspectRatio: 16 / 9,
                //                               autoPlayCurve:
                //                                   Curves.fastOutSlowIn,
                //                               enableInfiniteScroll: true,
                //                               autoPlayAnimationDuration:
                //                                   const Duration(
                //                                     milliseconds: 800,
                //                                   ),
                //                               viewportFraction: 1.0,
                //                               disableCenter: true,
                //                             ),
                //                           ),
                //                         ),
                //                       ),
                //                       Center(
                //                         child: Container(
                //                           // margin: const EdgeInsets.only(left: 40),
                //                           alignment: Alignment.center,
                //                           width: 120,
                //                           height: 15,
                //                           child: Center(
                //                             child: ListView.builder(
                //                               scrollDirection: Axis.horizontal,
                //                               shrinkWrap: true,
                //                               itemCount: controller.apps.length,
                //                               itemBuilder: (context, i) {
                //                                 return Dots(
                //                                   isoutlined: i == index
                //                                       ? false
                //                                       : true,
                //                                 );
                //                               },
                //                             ),
                //                           ),
                //                         ),
                //                       ),
                //                     ],
                //                   ),
                //                 )
                //               : const SizedBox.shrink();
                //         }),
                //       ],
                //     ),
                //   ),
                // ),
           
           
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Obx(() {
        final bool subscribed = ads.isSubscribed.value;
        if (subscribed) {
          return const SizedBox.shrink();
        }
        return Container(
          height: Get.height * .075,
          alignment: Alignment.center,
          color: Colors.white,
          child: ads.isnativebannerloaded.isTrue
              ? AdWidget(ad: ads.nativebanner)
              : ads.showApiHomeBanner.isTrue
                  ? ads.getApiBannerWidget()
                  : const Text(
                      "Advertisement",
                      style: TextStyle(
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
        );
      }),
    );
  }

  Future<bool?> showCustomAlertDialog(BuildContext context) async {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          backgroundColor: const Color(0xFF263238),
          child: Container(
            width: Get.width * .72,
            padding: const EdgeInsets.all(14),
            child: Padding(
              padding: const EdgeInsets.all(2.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Center(
                    child: Text(
                      textAlign: TextAlign.center,
                      ads.isSubscribed.value
                          ? "Enter URL to download media.".tr
                          : "Watch Rewarded AD to use this feature.".tr,
                      textScaleFactor: ScaleSize.textScaleFactor(context),
                      style: GoogleFonts.merriweatherSans(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  10.SpaceX,
                  Text(
                    "Enter URL".tr,
                    textScaleFactor: ScaleSize.textScaleFactor(context),
                    style: GoogleFonts.merriweatherSans(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  8.SpaceX,
                  Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: Colors.white24,
                        width: 1,
                      ),
                    ),
                    child: TextFormField(
                      style: const TextStyle(color: Colors.white),
                      controller: controller.urlController,
                      focusNode: controller.urlNode,
                      contextMenuBuilder: (context, editableTextState) {
                        return AdaptiveTextSelectionToolbar.editableText(
                          editableTextState: editableTextState,
                        );
                      },
                      decoration: InputDecoration(
                        hintStyle: const TextStyle(color: Colors.white38),
                        border: InputBorder.none,
                        hintText: "Enter URL".tr,
                      ),
                    ),
                  ),
                  15.SpaceX,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      ElevatedButton(
                        onPressed: () {
                          // Perform "Watch Ad" action here
                          if (controller.urlController.text.trim().isNotEmpty) {
                            bool res = Requests.isValidUrl(
                              controller.urlController.text.trim(),
                            );
                            log(res.toString());
                            if (res == true) {
                              AppAnalytics.enterUrlClick();
                              controller.urlNode.unfocus();
                              Navigator.of(context).pop(true);
                            } else {
                              Requests.snackBar('Invalid URL try valid URL'.tr);
                              controller.urlController.clear();
                            }
                          } else {
                            Requests.snackBar('URL can\'t be empty'.tr);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: const Color(0xFF9DFF00),
                          foregroundColor: Colors.black,
                          minimumSize: const Size(84, 34),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: Text(
                          ads.isSubscribed.value ? 'Continue'.tr : 'Watch Ad'.tr,
                          textScaleFactor: ScaleSize.textScaleFactor(context),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          controller.urlController.text = '';
                          controller.urlNode.unfocus();
                          Navigator.of(context).pop(false); // Close the dialog
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white38, width: 1),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(78, 34),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: Text(
                          'Cancel'.tr,
                          textScaleFactor: ScaleSize.textScaleFactor(context),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<bool> _hasWorkingInternet() async {
    try {
      final response = await Dio().get(
        'https://clients3.google.com/generate_204',
        options: Options(
          receiveTimeout: const Duration(seconds: 3),
          sendTimeout: const Duration(seconds: 3),
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      return response.statusCode == 204;
    } catch (_) {
      return false;
    }
  }

  Future<void> _showInternetRequiredDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: const Color(0xFF161D22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: ColorHelper.greenColor, width: 1.2),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: ColorHelper.greenColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: ColorHelper.greenColor.withValues(alpha: 0.55),
                      width: 1.2,
                    ),
                  ),
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    color: ColorHelper.greenColor,
                    size: 28,
                  ),
                ),
                14.SpaceX,
                Text(
                  'Internet Required',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.merriweatherSans(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                10.SpaceX,
                Text(
                  'Internet is required to use this feature.\nPlease connect to internet and try again.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.merriweatherSans(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
                18.SpaceX,
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: ColorHelper.greenColor,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'OK',
                      style: GoogleFonts.merriweatherSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<bool> _canProceedForCurrentUser(BuildContext context) async {
    if (ads.isSubscribed.value) return true;
    final hasInternet = await _hasWorkingInternet();
    if (hasInternet) return true;
    await _showOnlineRequiredForFreeUsersDialog(context);
    return false;
  }

  Future<void> _showOnlineRequiredForFreeUsersDialog(
    BuildContext context,
  ) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: const Color(0xFF161D22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: ColorHelper.greenColor, width: 1.2),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: ColorHelper.greenColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: ColorHelper.greenColor.withValues(alpha: 0.55),
                      width: 1.2,
                    ),
                  ),
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    color: ColorHelper.greenColor,
                    size: 28,
                  ),
                ),
                14.SpaceX,
                Text(
                  'Internet Required',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.merriweatherSans(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                10.SpaceX,
                Text(
                  'Internet is required for free users to continue.\nPlease connect to internet or subscribe for offline access.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.merriweatherSans(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
                18.SpaceX,
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: ColorHelper.greenColor,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'OK',
                      style: GoogleFonts.merriweatherSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
