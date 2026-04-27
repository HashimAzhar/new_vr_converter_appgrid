import "package:cached_network_image/cached_network_image.dart";
import "package:flutter/material.dart";
import "package:url_launcher/url_launcher.dart";
import "package:vr_converter_appsgrid/app/models/ad_id_model.dart";
import "package:vr_converter_appsgrid/app/utils/app_analytics.dart";

class CustomFallbackAdDialog extends StatelessWidget {
  final CustomAdModel ad;
  final VoidCallback? onDismissed;

  const CustomFallbackAdDialog({super.key, required this.ad, this.onDismissed});

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.shortestSide > 600;
    final imageUrl = (isTablet && ad.tabImage != null && ad.tabImage!.isNotEmpty)
        ? ad.tabImage!
        : ad.adImage;

    return Material(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.fill,
              errorWidget: (context, url, error) =>
                  Container(color: Colors.black87),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 65,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 20),
              child: ElevatedButton(
                onPressed: () async {
                  await AppAnalytics.customAdDownloadNowClick(ad.name);
                  final uri = Uri.tryParse(ad.link);
                  if (uri != null && await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(200, 40),
                ),
                child: const Text("Download Now!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Material(
              color: Colors.black.withValues(alpha: 0.72),
              shape: const CircleBorder(
                side: BorderSide(color: Colors.white, width: 1.5),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  Navigator.pop(context);
                  onDismissed?.call();
                },
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
