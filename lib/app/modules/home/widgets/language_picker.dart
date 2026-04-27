//language dialog

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vr_converter_appsgrid/app/utils/constants.dart';
import 'package:vr_converter_appsgrid/app/utils/helpers.dart';

Future LanguagePicker(BuildContext context,pref) async {

  showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.white24,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 610),
      transitionBuilder: (BuildContext context, Animation<double> a1,
              Animation<double> a2, Widget child) =>
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -1),
              end: Offset.zero,
            ).animate(a1),
            child: Dialog(
              backgroundColor: ColorHelper.blackColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    const SizedBox(height: 20),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            "Select Language".tr,
                            style: const TextStyle(
                              fontSize: 26,
                              fontFamily: "trajanbold",
                              fontWeight: FontWeight.bold,
                              color: ColorHelper.greenColor,
                            ),
                          ),
                          const SizedBox(
                            height: 35,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              for (int i = 0; i < list1.length; i++) ...[
                                InkWell(
                                  onTap: () async {
                                    selectedLang = list1[i]["code"];
                                    Get.updateLocale(
                                        Locale(list1[i]["locale"]));
                                    await pref.setString(
                                        'lang', list1[i]["locale"].toString());
                                   
                                    log(list1[i]["name"].toString());
                                    Get.back(result: true);
                                    // Restart.restartApp();
                                  },
                                  child: SizedBox(
                                    height: 65,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                            height: 40,
                                            width: 40,
                                            child:
                                                Image.asset(list1[i]["image"])),
                                        textwidget(list1[i]["name"])
                                      ],
                                    ),
                                  ),
                                ),
                              ]
                            ],
                          ),
                          const SizedBox(
                            height: 25,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              for (int i = 0; i < list2.length; i++) ...[
                                InkWell(
                                  onTap: () async {
                                    selectedLang = list2[i]["code"];
                                    Get.updateLocale(
                                        Locale(list2[i]["locale"]));
                                    await pref.setString(
                                        'lang', list2[i]["locale"].toString());
                                     Get.back(result: true);
                                    log(list2[i]["name"].toString());
                                  },
                                  child: SizedBox(
                                    height: 65,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                            height: 40,
                                            width: 40,
                                            child:
                                                Image.asset(list2[i]["image"])),
                                        textwidget(list2[i]["name"])
                                      ],
                                    ),
                                  ),
                                ),
                              ]
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 40,
                    )
                  ],
                ),
              ),
            ),
          ),
      pageBuilder: (context, anim1, anim2) {
        return Transform.rotate(
          angle: anim1.value,
        );
      });
}

Widget textwidget(String text) {
  return Text(
    text,
    style: const TextStyle(
       
        color: ColorHelper.greenColor,
        fontSize: 14,
        fontWeight: FontWeight.w400),
  );
}
String englangflag = 'assets/flags/england.png';
String germanyflag = 'assets/flags/germany.png';
String portugalflag = 'assets/flags/portugal.png';
String saudiarabiaflag = 'assets/flags/saudi-arabia.png';
String spainflag = 'assets/flags/spain.png';
String pakistanflag = 'assets/flags/pakistan.png';
String franceflag = 'assets/flags/france.png';
String indiaflag = 'assets/flags/india.png';

List list1 = [
  {"name": "English", "image": englangflag, "locale": 'en', "code": 'en'},
  {"name": "हिंदी", "image": indiaflag, "locale": 'hi', "code": 'hi'},
  {"name": "Français", "image": franceflag, "locale": 'fr', "code": 'fr'},
  {"name": "اردو", "image": pakistanflag, "locale": 'ur', "code": 'ur'},
];
List list2 = [
  {"name": "Española", "image": spainflag, "locale": 'es', "code": 'es'},
  {"name": "عربي", "image": saudiarabiaflag, "locale": 'ar', "code": 'ar'},
  {"name": "Português", "image": portugalflag, "locale": 'pt', "code": 'pt'},
  {"name": "Deutsch", "image": germanyflag, "locale": 'de', "code": 'de'},
];
