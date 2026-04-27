import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:vr_converter_appsgrid/app/utils/extensions.dart';
import 'package:vr_converter_appsgrid/app/utils/functions.dart';
import 'package:vr_converter_appsgrid/app/utils/helpers.dart';

class HomeButton extends StatelessWidget {
  const HomeButton(
      {super.key,
      required this.image,
      required this.text,
      required this.ontap});

  final String image;
  final String text;
  final VoidCallback ontap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        width: Get.width * .43,
        child: InkWell(
          onTap: ontap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(ImageHelper.homebuttonbg),
              Column(
                children: [
                  Container(
                    height: 70,
                    width: 70,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: ColorHelper.greenColor,
                        borderRadius: BorderRadius.circular(12)),
                    child: SvgPicture.asset(image),
                  ),
                  15.SpaceX,
                  Text(
                    text,
                    textScaleFactor: ScaleSize.textScaleFactor(context),
                    style: const TextStyle(
                        color: ColorHelper.greenColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w700),
                  )
                ],
              )
            ],
          ),
        ));
  }
}
