class AdIdModel {
  final String adId;
  final bool status;

  AdIdModel({required this.adId, required this.status});
}

String _safeString(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value == null) return "";
  return value.toString();
}

bool _safeBool(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value == null) return false;
  if (value is bool) return value;
  if (value is String) return value.toLowerCase() == "true";
  return false;
}

class DynamicAdIds {
  final AdIdModel banner;
  final AdIdModel openAd;
  final AdIdModel rewardedAd;
  final AdIdModel selectInt;

  DynamicAdIds({
    required this.banner,
    required this.openAd,
    required this.rewardedAd,
    required this.selectInt,
  });

  factory DynamicAdIds.fromMap(Map<String, dynamic> map) {
    return DynamicAdIds(
      banner: AdIdModel(
        adId: _safeString(map, "Banner_ID"),
        status: _safeBool(map, "Banner_Status"),
      ),
      openAd: AdIdModel(
        adId: _safeString(map, "OpenAd_ID"),
        status: _safeBool(map, "OpenAd_Status"),
      ),
      rewardedAd: AdIdModel(
        adId: _safeString(map, "RewardedAd_ID"),
        status: _safeBool(map, "RewardedAd_Status"),
      ),
      selectInt: AdIdModel(
        adId: _safeString(map, "SelectInt_ID"),
        status: _safeBool(map, "SelectInt_Status"),
      ),
    );
  }
}

class ApiConfig {
  final bool apiBanner;
  final bool apiInterstitial;

  ApiConfig({required this.apiBanner, required this.apiInterstitial});

  factory ApiConfig.fromMap(Map<String, dynamic> map) {
    final legacyInterstitial = map["apiinterstetial"];
    final correctInterstitial = map["apiinterstitial"];
    final camelInterstitial = map["apiInterstitial"];

    final bool parsedInterstitial =
        legacyInterstitial == true ||
        correctInterstitial == true ||
        camelInterstitial == true ||
        (legacyInterstitial is String &&
            legacyInterstitial.toLowerCase() == "true") ||
        (correctInterstitial is String &&
            correctInterstitial.toLowerCase() == "true") ||
        (camelInterstitial is String &&
            camelInterstitial.toLowerCase() == "true");

    return ApiConfig(
      apiBanner: _safeBool(map, "apibanner"),
      apiInterstitial: parsedInterstitial,
    );
  }
}

class CustomAdModel {
  final String? name;
  final String adImage;
  final String? tabImage;
  final String link;

  CustomAdModel({
    this.name,
    required this.adImage,
    this.tabImage,
    required this.link,
  });

  factory CustomAdModel.fromJson(Map<String, dynamic> json) {
    return CustomAdModel(
      name: json["Name"],
      adImage: json["Ad"],
      tabImage: json["Tab"],
      link: json["Link"],
    );
  }
}
