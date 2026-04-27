import "dart:convert";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:http/http.dart" as http;
import "package:vr_converter_appsgrid/app/models/ad_id_model.dart";

class DynamicAdsService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Stream<DynamicAdIds?> getAdIds() {
    return firestore.collection("ADS").doc("Admob").snapshots().map(
      (event) => event.data() == null ? null : DynamicAdIds.fromMap(event.data()!),
    );
  }

  Stream<ApiConfig?> getApiConfig() {
    return firestore.collection("ADS").doc("khastech").snapshots().map((event) {
      final data = event.data();
      return data == null ? null : ApiConfig.fromMap(data);
    });
  }

  Future<List<CustomAdModel>> getInterstitialAds() async {
    const url = "https://appexsoft.appsgrid.co/json/3DVistaiOS-Intads.json";
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => CustomAdModel.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching custom interstitial ads: $e");
    }
    return [];
  }

  Future<List<CustomAdModel>> getBannerAds() async {
    const url = "https://appexsoft.appsgrid.co/json/3DVistaiOS-Banner.json";
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => CustomAdModel.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching custom banner ads: $e");
    }
    return [];
  }
}
