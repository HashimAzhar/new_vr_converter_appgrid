import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vr_converter_appsgrid/app/modules/home/controllers/ads_controller.dart';
import 'package:vr_converter_appsgrid/app/routes/app_pages.dart';
import 'package:vr_converter_appsgrid/app/utils/functions.dart';
import 'package:vr_converter_appsgrid/app/utils/helpers.dart';

class SubscriptionView extends StatefulWidget {
  const SubscriptionView({super.key});

  @override
  State<SubscriptionView> createState() => _SubscriptionViewState();
}

class _SubscriptionViewState extends State<SubscriptionView> {
  static const String _subscriptionProductId = "adfree_vr_video";
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  final GoogleAdsController _ads = Get.find();
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  ProductDetails? _productDetails;
  bool _storeAvailable = false;
  bool _isLoadingProduct = true;
  bool _isPlanSelected = false;
  bool _isBuying = false;

  @override
  void initState() {
    super.initState();
    _initStore();
  }

  Future<void> _initStore() async {
    try {
      _purchaseSubscription = _inAppPurchase.purchaseStream.listen(
        _listenToPurchaseUpdated,
        onDone: () => _purchaseSubscription?.cancel(),
        onError: (_) {
          if (mounted) {
            setState(() {
              _isBuying = false;
            });
          }
        },
      );
      _storeAvailable = await _inAppPurchase.isAvailable();
      if (!_storeAvailable) {
        if (mounted) {
          setState(() {
            _isLoadingProduct = false;
          });
        }
        return;
      }
      final ProductDetailsResponse response = await _inAppPurchase
          .queryProductDetails({_subscriptionProductId});
      if (mounted) {
        setState(() {
          _productDetails = response.productDetails.isNotEmpty
              ? response.productDetails.first
              : null;
          _isLoadingProduct = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _storeAvailable = false;
          _isLoadingProduct = false;
          _isBuying = false;
        });
      }
    }
  }

  Future<void> _listenToPurchaseUpdated(
    List<PurchaseDetails> purchaseDetailsList,
  ) async {
    for (final PurchaseDetails purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.productID != _subscriptionProductId) {
        continue;
      }
      if (purchaseDetails.status == PurchaseStatus.purchased ||
          purchaseDetails.status == PurchaseStatus.restored) {
        await _ads.setSubscriptionStatus(true);
        if (mounted) {
          Requests.snackBar("Subscription activated");
        }
      } else if (purchaseDetails.status == PurchaseStatus.error) {
        if (mounted) {
          Requests.snackBar(
            purchaseDetails.error?.message ?? "Purchase failed. Try again.",
          );
        }
      }
      if (purchaseDetails.pendingCompletePurchase) {
        await _inAppPurchase.completePurchase(purchaseDetails);
      }
      if (mounted && purchaseDetails.status != PurchaseStatus.pending) {
        setState(() {
          _isBuying = false;
        });
      }
    }
  }

  Future<void> _buySubscription() async {
    if (_isBuying) {
      return;
    }
    if (!_isPlanSelected) {
      Requests.snackBar("Please select subscription plan first");
      return;
    }
    if (_productDetails == null) {
      Requests.snackBar("Subscription plan not available from store");
      return;
    }
    setState(() {
      _isBuying = true;
    });
    try {
      final PurchaseParam purchaseParam = PurchaseParam(
        productDetails: _productDetails!,
      );
      await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
    } catch (_) {
      if (mounted) {
        setState(() {
          _isBuying = false;
        });
      }
      Requests.snackBar("Unable to start purchase. Please try again.");
    }
  }

  Future<void> _openExternalUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      Requests.snackBar("Invalid link");
      return;
    }
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      Requests.snackBar("Unable to open link");
    }
  }

  Future<void> _restorePurchase() async {
    if (_ads.isSubscribed.value) {
      Requests.snackBar("You are already subscribed");
      return;
    }
    try {
      await _inAppPurchase.restorePurchases();
      Requests.snackBar("Checking previous purchases...");
    } catch (_) {
      Requests.snackBar("Unable to restore purchases right now.");
    }
  }

  @override
  void dispose() {
    _purchaseSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool subscribed = _ads.isSubscribed.value;
    return Scaffold(
      backgroundColor: ColorHelper.blackColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IconButton(
                onPressed: () => Get.back(),
                alignment: Alignment.centerLeft,
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              const SizedBox(height: 16),
              const Text(
                "Upgrade to the Full\nVR Experience",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorHelper.greenColor,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                "Get unlimited access to advanced VR creation tools and features.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                ),
              ),
              if (subscribed) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B5E20),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.greenAccent, width: 1),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.verified, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "You already have an active subscription.",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: subscribed
                    ? null
                    : () {
                        setState(() {
                          _isPlanSelected = !_isPlanSelected;
                        });
                      },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: subscribed
                              ? Colors.green
                              : (_isPlanSelected
                                  ? ColorHelper.greenColor
                                  : Colors.white38),
                          width: subscribed || _isPlanSelected ? 2 : 1,
                        ),
                        gradient: LinearGradient(
                          colors: subscribed
                              ? const [Color(0xFF1E3A23), Color(0xFF254A2D)]
                              : const [Color(0xFF0D1720), Color(0xFF1F252A)],
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(
                                subscribed
                                    ? Icons.check_circle
                                    : (_isPlanSelected
                                        ? Icons.radio_button_checked
                                        : Icons.circle_outlined),
                                color: subscribed
                                    ? Colors.greenAccent
                                    : (_isPlanSelected
                                        ? ColorHelper.greenColor
                                        : Colors.white54),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _productDetails?.title.split('(').first.trim() ??
                                      "Premium Purchase",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              if (_isLoadingProduct)
                                const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: ColorHelper.greenColor,
                                  ),
                                )
                              else
                                Text(
                                  _productDetails?.price ?? "N/A",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          const Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: ColorHelper.greenColor,
                                child: Text(
                                  "AD",
                                  style: TextStyle(
                                    color: ColorHelper.blackColor,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                "Ad Free",
                                style: TextStyle(color: Colors.white, fontSize: 20),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: ColorHelper.greenColor,
                                child: Icon(
                                  Icons.wifi_off,
                                  color: ColorHelper.blackColor,
                                  size: 16,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                "Offline Access",
                                style: TextStyle(color: Colors.white, fontSize: 20),
                              ),
                            ],
                          ),
                          if (!_storeAvailable || _productDetails == null)
                            const Padding(
                              padding: EdgeInsets.only(top: 12),
                              child: Text(
                                "Store plan not available right now.",
                                style: TextStyle(color: Colors.white70),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (subscribed)
                      Positioned(
                        top: -6,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(8),
                              topRight: Radius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "SUBSCRIBED",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(24, 8, 0, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Subscription automatically renews unless auto-renew is turned off at least 24 hours before the end of the current period.',
                      style: TextStyle(fontSize: 13, color: Colors.white),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Privacy Policy:',
                      style: TextStyle(fontSize: 13, color: Colors.white),
                    ),
                    GestureDetector(
                      onTap: () => _openExternalUrl(
                        'https://sites.google.com/view/3d-vr-converter/home',
                      ),
                      child: const Text(
                        'https://sites.google.com/view/3d-vr-converter/home',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Terms of Use:',
                      style: TextStyle(fontSize: 13, color: Colors.white),
                    ),
                    GestureDetector(
                      onTap: () => _openExternalUrl(
                        'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/',
                      ),
                      child: const Text(
                        'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),
              Obx(() {
                final bool subscribed = _ads.isSubscribed.value;
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Get.offNamed(Routes.HOME);
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.white70),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              subscribed ? "Continue" : "Cancel",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              if (subscribed) {
                                Requests.snackBar("You are already subscribed");
                                return;
                              }
                              await _buySubscription();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ColorHelper.greenColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              subscribed ? "Subscribed" : "Subscribe",
                              style: const TextStyle(
                                color: ColorHelper.blackColor,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    ElevatedButton(
                      onPressed: () async {
                        await _restorePurchase();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorHelper.greenColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        subscribed ? "Restore" : "Restore",
                        style: const TextStyle(
                          color: ColorHelper.blackColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
