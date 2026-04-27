import "dart:async";
import "dart:io";
import "dart:math" as math;

import "package:flutter/material.dart";
import "package:get/get.dart";
import "package:in_app_purchase/in_app_purchase.dart";
import "package:google_mobile_ads/google_mobile_ads.dart";
import "package:nb_utils/nb_utils.dart";
import "package:vr_converter_appsgrid/app/models/ad_id_model.dart";
import "package:vr_converter_appsgrid/app/services/adservice.dart";
import "package:vr_converter_appsgrid/app/widgets/api_banner_ad.dart";
import "package:vr_converter_appsgrid/app/widgets/custom_fallback_ad_dialog.dart";

class GoogleAdsController extends GetxController {
  static const String subscriptionProductId = "adfree_vr_video";
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  String bannerAdUnitId = Platform.isAndroid
      ? "ca-app-pub-3940256099942544/6300978111"
      : "ca-app-pub-6044006890313003/6121923934";
  String selectIntAdId = Platform.isAndroid
      ? "ca-app-pub-3940256099942544/1033173712"
      : "ca-app-pub-6044006890313003/6250128478";
  String rewardedAdId = Platform.isAndroid
      ? "ca-app-pub-3940256099942544/5224354917"
      : "ca-app-pub-6044006890313003/2309823970";
  String appopenAdId = Platform.isAndroid
      ? "ca-app-pub-3940256099942544/9257395921"
      : "ca-app-pub-6044006890313003/9658890446";

  bool bannerStatus = true;
  bool selectStatus = true;
  bool rewardedStatus = true;
  bool openadStatus = true;

  bool startintStatus = true;
  bool playlistStatus = true;
  bool startopenStatus = true;
  RxBool isSubscribed = false.obs;
  bool _serverBannerStatus = true;
  bool _serverSelectStatus = true;
  bool _serverRewardedStatus = true;
  bool _serverOpenAdStatus = true;
  String startOpenAdID = "";
  String startintAdId = "";
  String playlistIntAdid = "";

  late BannerAd nativebanner;
  late BannerAd playlistPageBanner;
  RxBool isnativebannerloaded = false.obs;
  RxBool isplaylistpagebannerloaded = false.obs;
  RxBool showApiHomeBanner = false.obs;
  RxBool showApiPlaylistBanner = false.obs;

  InterstitialAd? startint;
  InterstitialAd? selectInt;
  InterstitialAd? playlistInt;
  RewardedAd? rewardedAd;
  AppOpenAd? _appOpenAd;
  bool _isShowingOpenAd = false;

  DynamicAdIds? adIds;
  ApiConfig? apiConfig;
  List<CustomAdModel> customInterstitialAds = [];
  List<CustomAdModel> bannerAds = [];
  int _customAdIndex = 0;
  int _numInterstitialLoadAttempts = 0;
  final int maxFailedLoadAttempts = 3;
  bool _restoreInProgress = false;

  static const AdRequest request = AdRequest(
    keywords: <String>["foo", "bar"],
    contentUrl: "http://foo.com/bar.html",
    nonPersonalizedAds: true,
  );

  @override
  void onInit() {
    super.onInit();
    isSubscribed.value = getBoolAsync("is_subscribed", defaultValue: false);
    _applyAdVisibilityRules();
    fetchData();
  }

  Future<void> setSubscriptionStatus(bool value) async {
    isSubscribed.value = value;
    await setValue("is_subscribed", value);
    _applyAdVisibilityRules();
    update();
  }

  Future<void> restoreSubscriptionFromStore() async {
    if (_restoreInProgress || isSubscribed.value) return;
    _restoreInProgress = true;

    StreamSubscription<List<PurchaseDetails>>? purchaseSubscription;
    final completer = Completer<void>();
    bool hasRestored = false;

    try {
      final bool storeAvailable = await _inAppPurchase.isAvailable();
      if (!storeAvailable) {
        return;
      }

      purchaseSubscription = _inAppPurchase.purchaseStream.listen(
        (purchaseDetailsList) async {
          for (final purchase in purchaseDetailsList) {
            if (purchase.productID != subscriptionProductId) continue;
            if (purchase.status == PurchaseStatus.purchased ||
                purchase.status == PurchaseStatus.restored) {
              hasRestored = true;
              await setSubscriptionStatus(true);
            }
            if (purchase.pendingCompletePurchase) {
              await _inAppPurchase.completePurchase(purchase);
            }
          }
          if (!completer.isCompleted) {
            completer.complete();
          }
        },
        onError: (_) {
          if (!completer.isCompleted) {
            completer.complete();
          }
        },
      );

      await _inAppPurchase.restorePurchases();
      await Future.any([
        completer.future,
        Future.delayed(const Duration(seconds: 4)),
      ]);
    } catch (_) {
      // Keep app usable even if store restore fails.
    } finally {
      await purchaseSubscription?.cancel();
      if (!hasRestored && !isSubscribed.value) {
        await setSubscriptionStatus(false);
      }
      _restoreInProgress = false;
    }
  }

  void _syncApiBannerFallbackFlags() {
    final bool canShowApiBanner =
        !isSubscribed.value && apiConfig?.apiBanner == true && bannerAds.isNotEmpty;
    // If AdMob banner is disabled by remote config, directly use API banner path.
    if (!bannerStatus && canShowApiBanner) {
      showApiHomeBanner.value = true;
      showApiPlaylistBanner.value = true;
    }
  }

  void _applyAdVisibilityRules() {
    if (isSubscribed.value) {
      bannerStatus = false;
      selectStatus = false;
      rewardedStatus = false;
      openadStatus = false;
      startintStatus = false;
      playlistStatus = false;
      startopenStatus = false;
      showApiHomeBanner.value = false;
      showApiPlaylistBanner.value = false;
      isnativebannerloaded.value = false;
      isplaylistpagebannerloaded.value = false;
      return;
    }

    bannerStatus = _serverBannerStatus;
    selectStatus = _serverSelectStatus;
    rewardedStatus = _serverRewardedStatus;
    openadStatus = _serverOpenAdStatus;
    startintStatus = selectStatus;
    playlistStatus = selectStatus;
    startopenStatus = openadStatus;
    _syncApiBannerFallbackFlags();
  }

  Future<void> fetchData() async {
    DynamicAdsService().getAdIds().listen((data) {
      if (data == null) return;
      adIds = data;
      bannerAdUnitId = data.banner.adId.isNotEmpty ? data.banner.adId : bannerAdUnitId;
      selectIntAdId =
          data.selectInt.adId.isNotEmpty ? data.selectInt.adId : selectIntAdId;
      rewardedAdId =
          data.rewardedAd.adId.isNotEmpty ? data.rewardedAd.adId : rewardedAdId;

      _serverBannerStatus = data.banner.status;
      _serverSelectStatus = data.selectInt.status;
      _serverRewardedStatus = data.rewardedAd.status;
      _serverOpenAdStatus = data.openAd.status;
      _applyAdVisibilityRules();
      update();
    });

    DynamicAdsService().getApiConfig().listen((config) {
      apiConfig = config;
      _syncApiBannerFallbackFlags();
      update();
    });

    customInterstitialAds = await DynamicAdsService().getInterstitialAds();
    bannerAds = await DynamicAdsService().getBannerAds();
    _syncApiBannerFallbackFlags();
    update();
  }

  Future<AnchoredAdaptiveBannerAdSize?> fullbanner(BuildContext context) async {
    return AdSize.getAnchoredAdaptiveBannerAdSize(
      Orientation.portrait,
      MediaQuery.of(context).size.width.truncate(),
    );
  }

  Future<void> createbannersize(BuildContext context) async {}

  Future<void> createnativebanner(BuildContext context) async {
    if (isSubscribed.value) return;
    showApiHomeBanner.value = false;
    final size = await fullbanner(context);
    nativebanner = BannerAd(
      size: size ?? AdSize.banner,
      adUnitId: bannerAdUnitId,
      request: request,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          isnativebannerloaded.value = true;
          showApiHomeBanner.value = false;
        },
        onAdFailedToLoad: (ad, error) {
          isnativebannerloaded.value = false;
          ad.dispose();
          showApiHomeBanner.value = apiConfig?.apiBanner == true && bannerAds.isNotEmpty;
        },
      ),
    );
    nativebanner.load();
  }

  Future<void> createPlaylistPageBanner(BuildContext context) async {
    if (isSubscribed.value) return;
    showApiPlaylistBanner.value = false;
    final size = await fullbanner(context);
    playlistPageBanner = BannerAd(
      size: size ?? AdSize.banner,
      adUnitId: bannerAdUnitId,
      request: request,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          isplaylistpagebannerloaded.value = true;
          showApiPlaylistBanner.value = false;
        },
        onAdFailedToLoad: (ad, error) {
          isplaylistpagebannerloaded.value = false;
          ad.dispose();
          showApiPlaylistBanner.value =
              apiConfig?.apiBanner == true && bannerAds.isNotEmpty;
        },
      ),
    );
    playlistPageBanner.load();
  }

  Widget getApiBannerWidget() {
    if (isSubscribed.value) return const SizedBox();
    if (apiConfig?.apiBanner != true || bannerAds.isEmpty) return const SizedBox();
    final banner = bannerAds[math.Random().nextInt(bannerAds.length)];
    return ApiBannerWidget(ad: banner);
  }

  void createstartint() => createplaylistintad();

  void createselectintad() {
    _loadSelectInterstitial((ad) => selectInt = ad);
  }

  void createplaylistintad() {
    _loadSelectInterstitial((ad) => playlistInt = ad);
  }

  void _loadSelectInterstitial(void Function(InterstitialAd ad) onLoaded) {
    if (!selectStatus) return;
    InterstitialAd.load(
      adUnitId: selectIntAdId,
      request: request,
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _numInterstitialLoadAttempts = 0;
          ad.setImmersiveMode(true);
          onLoaded(ad);
        },
        onAdFailedToLoad: (LoadAdError error) {
          _numInterstitialLoadAttempts += 1;
          if (_numInterstitialLoadAttempts < maxFailedLoadAttempts) {
            _loadSelectInterstitial(onLoaded);
          }
        },
      ),
    );
  }

  void showstartintad() => showselectintad();

  void showplaylistintad() => showselectintad();

  void showselectintad({VoidCallback? onAdDismissed}) {
    if (!selectStatus) {
      _showApiInterstitial(onDismissed: onAdDismissed);
      return;
    }
    if (selectInt != null) {
      _showLoadedInterstitial(selectInt!, onAdDismissed: onAdDismissed);
      selectInt = null;
      createselectintad();
      return;
    }
    InterstitialAd.load(
      adUnitId: selectIntAdId,
      request: request,
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _showLoadedInterstitial(ad, onAdDismissed: onAdDismissed),
        onAdFailedToLoad: (error) {
          _showApiInterstitial(onDismissed: onAdDismissed);
        },
      ),
    );
  }

  void _showLoadedInterstitial(InterstitialAd ad, {VoidCallback? onAdDismissed}) {
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        onAdDismissed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _showApiInterstitial(onDismissed: onAdDismissed);
      },
    );
    ad.show();
  }

  void createRewardedAd(VoidCallback afterAd, BuildContext context) {
    if (!rewardedStatus) {
      _showApiInterstitial(onDismissed: afterAd);
      return;
    }
    RewardedAd.load(
      adUnitId: rewardedAdId,
      request: request,
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          rewardedAd = ad;
          bool didEarnReward = false;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              rewardedAd = null;
              // Run gated action only after ad is fully closed.
              if (didEarnReward) {
                afterAd();
              }
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              rewardedAd = null;
              _showApiInterstitial(onDismissed: afterAd);
            },
          );
          ad.show(onUserEarnedReward: (adWithoutUse, rewardWithoutUse) {
            didEarnReward = true;
          });
        },
        onAdFailedToLoad: (LoadAdError error) {
          _showApiInterstitial(onDismissed: afterAd);
        },
      ),
    );
  }

  void loadAd() {
    if (!openadStatus) return;
    AppOpenAd.load(
      adUnitId: appopenAdId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd = ad;
        },
        onAdFailedToLoad: (error) {
          _appOpenAd = null;
        },
      ),
    );
  }

  void showStartOpenAd() {
    if (!openadStatus) return;
    AppOpenAd.load(
      adUnitId: appopenAdId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) => ad.show(),
        onAdFailedToLoad: (_) {
          _showApiInterstitial();
        },
      ),
    );
  }

  void showAdIfAvailable() {
    if (!openadStatus) return;
    if (_appOpenAd == null || _isShowingOpenAd) {
      loadAd();
      return;
    }
    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) => _isShowingOpenAd = true,
      onAdDismissedFullScreenContent: (ad) {
        _isShowingOpenAd = false;
        ad.dispose();
        _appOpenAd = null;
        loadAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _isShowingOpenAd = false;
        ad.dispose();
        _appOpenAd = null;
        _showApiInterstitial();
      },
    );
    _appOpenAd!.show();
  }

  void _showApiInterstitial({VoidCallback? onDismissed}) {
    if (isSubscribed.value) {
      onDismissed?.call();
      return;
    }
    final bool apiInterstitialEnabled = apiConfig?.apiInterstitial ?? true;
    if (!apiInterstitialEnabled || customInterstitialAds.isEmpty) {
      onDismissed?.call();
      return;
    }
    final context = Get.context;
    if (context == null) {
      onDismissed?.call();
      return;
    }
    final ad = customInterstitialAds[_customAdIndex];
    _customAdIndex = (_customAdIndex + 1) % customInterstitialAds.length;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CustomFallbackAdDialog(
        ad: ad,
        onDismissed: onDismissed,
      ),
    );
  }
}
