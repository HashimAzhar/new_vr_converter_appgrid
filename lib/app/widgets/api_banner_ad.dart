import "package:cached_network_image/cached_network_image.dart";
import "package:flutter/material.dart";
import "package:url_launcher/url_launcher.dart";
import "package:vr_converter_appsgrid/app/models/ad_id_model.dart";
import "package:vr_converter_appsgrid/app/utils/app_analytics.dart";

class ApiBannerWidget extends StatelessWidget {
  final CustomAdModel ad;

  const ApiBannerWidget({super.key, required this.ad});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await AppAnalytics.customAdDownloadNowClick(ad.name);
        final uri = Uri.tryParse(ad.link);
        if (uri != null && await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      child: Container(
        width: double.infinity,
        height: 50,
        color: Colors.white,
        alignment: Alignment.center,
        child: CachedNetworkImage(
          imageUrl: ad.adImage,
          fit: BoxFit.fill,
          errorWidget: (context, url, error) => const SizedBox(),
        ),
      ),
    );
  }
}
