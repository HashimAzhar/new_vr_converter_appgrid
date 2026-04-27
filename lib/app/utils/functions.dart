import 'dart:io';
import 'dart:math';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vr_converter_appsgrid/app/utils/helpers.dart';

class Requests {
  static Future<bool> photoPermission() async {
    bool havePermission = false;

    if (Platform.isAndroid) {
      final DeviceInfoPlugin info = DeviceInfoPlugin();
      final AndroidDeviceInfo androidInfo = await info.androidInfo;
      debugPrint('releaseVersion : ${androidInfo.version.release}');
      final int androidVersion =
          int.tryParse(androidInfo.version.release) ?? 0;

      if (androidVersion >= 13) {
        final status = await Permission.photos.request();
        havePermission = status.isGranted;
        if (status.isPermanentlyDenied) {
          showPermissionSettingsDialog(
            title: "Photos Permission Required",
            message:
                "Photos permission is permanently denied. Please enable it from Settings.",
          );
        }
      } else {
        final status = await Permission.storage.request();
        havePermission = status.isGranted;
        if (status.isPermanentlyDenied) {
          showPermissionSettingsDialog(
            title: "Storage Permission Required",
            message:
                "Storage permission is permanently denied. Please enable it from Settings.",
          );
        }
      }
    } else {
      // iOS — always request in-app first.
      PermissionStatus status = await Permission.photos.request();
      debugPrint('iOS photos permission status after request: $status');
      havePermission = status.isGranted || status.isLimited;

      if (!havePermission) {
        if (status.isPermanentlyDenied) {
          showPermissionSettingsDialog(
            title: "Photos Permission Required",
            message:
                "Photos permission is permanently denied. Please enable it from Settings.",
          );
        } else {
          snackBar("Photos access is required to continue.");
        }
      }
    }

    return havePermission;
  }

  static Future<bool> videoPermission() async {
    bool havePermission = false;

    if (Platform.isAndroid) {
      final DeviceInfoPlugin info = DeviceInfoPlugin();
      final AndroidDeviceInfo androidInfo = await info.androidInfo;
      debugPrint('releaseVersion : ${androidInfo.version.release}');
      final int androidVersion =
          int.tryParse(androidInfo.version.release) ?? 0;

      if (androidVersion >= 13) {
        final status = await Permission.videos.request();
        havePermission = status.isGranted;
        if (status.isPermanentlyDenied) {
          showPermissionSettingsDialog(
            title: "Videos Permission Required",
            message:
                "Videos permission is permanently denied. Please enable it from Settings.",
          );
        }
      } else {
        final status = await Permission.storage.request();
        havePermission = status.isGranted;
        if (status.isPermanentlyDenied) {
          showPermissionSettingsDialog(
            title: "Storage Permission Required",
            message:
                "Storage permission is permanently denied. Please enable it from Settings.",
          );
        }
      }
    } else {
      // iOS — videos live in the photo library
      PermissionStatus status = await Permission.photos.request();
      debugPrint('iOS photos permission status after request (video): $status');
      havePermission = status.isGranted || status.isLimited;

      if (!havePermission) {
        if (status.isPermanentlyDenied) {
          showPermissionSettingsDialog(
            title: "Photos Permission Required",
            message:
                "Photos permission is permanently denied. Please enable it from Settings.",
          );
        } else {
          snackBar("Photos access is required to continue.");
        }
      }
    }

    return havePermission;
  }

  static void snackBar(String message) {
    Get.snackbar(
      'App Name'.tr,
      message,
      colorText: Colors.white,
      backgroundColor: ColorHelper.blackColor,
      icon: const Icon(
        Icons.add_alert,
        color: Colors.white,
      ),
    );
  }

  static bool isValidUrl(String url) {
    // More permissive regex for modern URLs (supports @, ?, &, =, etc.)
    RegExp urlRegExp = RegExp(
      r"^(http|https):\/\/[^\s$.?#].[^\s]*$",
      caseSensitive: false,
      multiLine: false,
    );

    return urlRegExp.hasMatch(url);
  }

  static void showLoader() {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  color: ColorHelper.greenColor,
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  static void showPermissionSettingsDialog({
    required String title,
    required String message,
  }) {
    Get.defaultDialog(
      title: title,
      middleText: message,
      textCancel: "Cancel",
      textConfirm: "Open Settings",
      confirmTextColor: Colors.white,
      onConfirm: () {
        Get.back();
        openAppSettings();
      },
      onCancel: () {},
    );
  }
}

class ScaleSize {
  static double textScaleFactor(BuildContext context,
      {double maxTextScaleFactor = 2.5}) {
    final width = MediaQuery.of(context).size.width;
    double val = (width / 1400) * maxTextScaleFactor;
    return max(1, min(val, maxTextScaleFactor));
  }
}
