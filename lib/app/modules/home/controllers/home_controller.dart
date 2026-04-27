import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:vr_converter_appsgrid/app/modules/home/controllers/ads_controller.dart';
import 'package:vr_converter_appsgrid/app/modules/home/models/AppsModel.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

class HomeController extends GetxController {

RxList apps=[].obs;
  GoogleAdsController googleAdsController = Get.put(GoogleAdsController(), permanent: true);
  RxBool mIsLoading = true.obs;
  bool isImage = true;
  String filemessage = '';
  String selectedVidepPath = '';
  bool isYoutubeVideoDownloaded = false;
  String resolvedRemoteVideoUrl = '';
  final TextEditingController urlController = TextEditingController(text: '');
  FocusNode urlNode = FocusNode();
  final playlistBox = Hive.box('playlist');
  final lastPlayedBox = Hive.box('last_played');

  Future<void> createItem(Map<String, dynamic> newItem) async {
    await playlistBox.add(newItem); // update the UI
  }

  Future<void> _addLastPlayedItem(Map<String, dynamic> item) async {
    final String mediaId = (item["mediaId"] ?? "").toString();
    if (mediaId.isNotEmpty) {
      final keys = lastPlayedBox.keys.toList();
      for (final key in keys) {
        final value = lastPlayedBox.get(key);
        if ((value["mediaId"] ?? "").toString() == mediaId) {
          await lastPlayedBox.delete(key);
        }
      }
    }
    await lastPlayedBox.add({
      ...item,
      "createdAt": DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> addLastPlayedUrl({
    required String sourceUrl,
    required String localPath,
    required bool isImage,
  }) async {
    await _addLastPlayedItem({
      "type": "url",
      "mediaId": "url:$sourceUrl",
      "sourceUrl": sourceUrl,
      "url": localPath,
      "title": sourceUrl,
      "isimage": isImage,
      "assetId": "",
      "thumbnail": null,
    });
  }

  void checkExsitenceAndAdd(
    File file,
    title,
    Uint8List thumbnail,
    isimage, {
    String? assetId,
  }) async {
    bool found = false;

    final data = playlistBox.keys.map((key) {
      final value = playlistBox.get(key);
      return {"key": key, "url": value["url"]};
    }).toList();
    var list = data;
    if (list.isNotEmpty) {
      for (var items in list) {
        if (items["url"].toString() == file.path) {
          found = true;
        }
      }
    }
    if (found == false) {
      await createItem({
        "url": file.path,
        "title": title,
        "thumbnail": thumbnail,
        "isimage": isimage,
        "assetId": assetId ?? "",
      });
    }
    await _addLastPlayedItem({
      "type": "local",
      "mediaId": (assetId != null && assetId.isNotEmpty)
          ? "asset:$assetId"
          : "path:${file.path}",
      "url": file.path,
      "sourceUrl": "",
      "title": title,
      "thumbnail": thumbnail,
      "isimage": isimage,
      "assetId": assetId ?? "",
    });
  }


  Future getapps() async {
    if (apps.isNotEmpty) {
    } else {
      var response = await http.get(Uri.parse("http://134.209.85.218/json///Json%20Files/3DVista-androidads.json"));

      if (response.statusCode == 200) {
        for (var data in jsonDecode(response.body)) {
          apps.add(AppsModel.fromJson(data));
          apps.refresh();
        }
       
      } else {
      
          log(response.reasonPhrase.toString());
        
      }
    }
  }
  Future<File?> downloadAndCheckFileType(String url) async {
    try {
      resolvedRemoteVideoUrl = '';
      var dio = Dio();
      var response = await dio.head(url);

      if (response.headers['content-type']?.first == 'image/jpeg' ||
          response.headers['content-type']?.first == 'image/png' ||
          response.headers['content-type']?.first == 'image/jpg') {
        isImage = true;
        log("It's an image");
      } else if (response.headers['content-type']!.first.startsWith('video')) {
        if (response.headers['content-length'] != null &&
            int.parse(response.headers['content-length']!.first) >
                40 * 1024 * 1024) {
          log("Video size exceeds 50 MB limit");
          filemessage = 'Error too big file not supported';
          return null;
        }
        isImage = false;
        resolvedRemoteVideoUrl = url;
        log("It's a video");
      } else if (url.contains("youtube.com") || url.contains("youtu.be")) {
        log("It's a YouTube video");
        // Handle YouTube video logic here
        File? file = await downloadVideoFromYouTube(url);
        isImage = false;
        isYoutubeVideoDownloaded = true;
        if (file != null) {
          selectedVidepPath = file.path;
          return file;
        } else {
          selectedVidepPath = '';
          // For large YouTube media, downloader returns null and sets stream URL.
          if (resolvedRemoteVideoUrl.isNotEmpty) {
            return null;
          }
          filemessage = filemessage.isNotEmpty
              ? filemessage
              : 'Unable to load YouTube media';
          return null;
        }

      } else {
        log("Initial check didn't find direct video, trying deep extraction...");
        return await _forceDeepExtractVideo(url);
      }
    } catch (e) {
      log("Initial check errored, falling back to deep extraction: $e");
      return await _forceDeepExtractVideo(url);
    }
    return null;
  }

  Future<File?> _forceDeepExtractVideo(String url) async {
    resolvedRemoteVideoUrl = ""; // Reset
    try {
      log("--- STARTING FORCE EXTRACT v2 ---");
      log("Target: $url");

      // --- ENGINE 1: TikTok Specialized Resolver ---
      if (url.contains("tiktok.com")) {
        try {
          final res = await http.get(Uri.parse("https://www.tikwm.com/api/?url=$url"));
          if (res.statusCode == 200) {
            final data = json.decode(res.body);
            if (data['code'] == 0 && data['data'] != null) {
              String playUrl = data['data']['play'];
              log("TikTok Success via Engine 1");
              resolvedRemoteVideoUrl = playUrl;
              isImage = false;
              return null; // Play via stream
            }
          }
        } catch (e) { log("Engine 1 failed, trying Engine 2..."); }
      }

      // --- ENGINE 2: Official Instagram + alternative mirrors ---
      if (url.contains("instagram.com")) {
        try {
          log("Using Instagram multi-engine resolver...");
          final shortcode = _extractInstagramShortcode(url);
          final normalizedUrl = shortcode != null
              ? "https://www.instagram.com/reel/$shortcode/"
              : url;

          final instagramCandidates = <String>[
            "$normalizedUrl?__a=1&__d=dis",
            "${normalizedUrl}embed/captioned/",
            normalizedUrl,
            "https://r.jina.ai/http://www.instagram.com/reel/${shortcode ?? ''}/",
            "https://r.jina.ai/http://instagram.com/reel/${shortcode ?? ''}/",
          ];

          if (shortcode != null) {
            instagramCandidates.add("https://ddinstagram.com/reel/$shortcode/");
            instagramCandidates.add("https://www.ddinstagram.com/reel/$shortcode/");
            instagramCandidates.add(
                "https://r.jina.ai/http://ddinstagram.com/reel/$shortcode/");
          }

          for (final candidate in instagramCandidates) {
            final extracted = await _extractPlayableVideoUrlFromWebPage(candidate);
            if (extracted != null &&
                (extracted.contains('.mp4') || extracted.contains('video'))) {
              log("Instagram Success via: $candidate");
              resolvedRemoteVideoUrl = extracted;
              isImage = false;
              return null;
            }
          }
          log("Instagram resolver did not find playable stream.");
        } catch (e) { log("Embed Scraper failed: $e"); }
      }

      // --- ENGINE 3: Facebook resolver ---
      if (url.contains("facebook.com") || url.contains("fb.watch")) {
        try {
          log("Using Facebook multi-engine resolver...");
          final fbCandidates = _buildFacebookCandidateUrls(url);
          for (final candidate in fbCandidates) {
            final extracted = await _extractPlayableVideoUrlFromWebPage(candidate);
            if (extracted != null &&
                (extracted.contains('.mp4') ||
                    extracted.contains('video') ||
                    extracted.contains('.m3u8'))) {
              log("Facebook Success via: $candidate");
              resolvedRemoteVideoUrl = extracted;
              isImage = false;
              return null;
            }
          }
          log("Facebook resolver did not find playable stream.");
        } catch (e) {
          log("Facebook resolver failed: $e");
        }
      }

      // --- ENGINE 4: Dailymotion resolver ---
      if (url.contains("dailymotion.com") || url.contains("dai.ly")) {
        try {
          log("Using Dailymotion resolver...");
          final String? videoId = await _extractDailymotionVideoId(url);
          if (videoId != null && videoId.isNotEmpty) {
            final metadataUrl =
                "https://www.dailymotion.com/player/metadata/video/$videoId";
            final res = await Dio().get(
              metadataUrl,
              options: Options(headers: {
                'User-Agent':
                    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
                'Accept': 'application/json,text/plain,*/*',
              }),
            );
            final data = res.data;
            if (data is Map<String, dynamic>) {
              final qualities = data["qualities"];
              if (qualities is Map) {
                const qualityOrder = [
                  "auto",
                  "1080",
                  "720",
                  "480",
                  "380",
                  "240",
                  "144"
                ];
                for (final q in qualityOrder) {
                  final streams = qualities[q];
                  if (streams is List && streams.isNotEmpty) {
                    for (final s in streams) {
                      if (s is Map && s["url"] is String) {
                        final candidate = (s["url"] as String).trim();
                        if (candidate.startsWith("http")) {
                          log("Dailymotion Success via metadata ($q)");
                          resolvedRemoteVideoUrl = candidate;
                          isImage = false;
                          return null;
                        }
                      }
                    }
                  }
                }
              }
            }
          }

          final dmCandidates = <String>[
            url,
            "https://r.jina.ai/http://$url",
          ];
          for (final candidate in dmCandidates) {
            final extracted = await _extractPlayableVideoUrlFromWebPage(candidate);
            if (extracted != null &&
                (extracted.contains(".mp4") ||
                    extracted.contains(".m3u8") ||
                    extracted.contains("video"))) {
              log("Dailymotion Success via page extraction: $candidate");
              resolvedRemoteVideoUrl = extracted;
              isImage = false;
              return null;
            }
          }

          log("Dailymotion resolver did not find playable stream.");
        } catch (e) {
          log("Dailymotion resolver failed: $e");
        }
      }

      // --- ENGINE 5: Specialized Universal API (Last Resort) ---
      try {
        log("Trying Universal API (Final Fallback)...");
        final apiRes = await http.get(Uri.parse("https://api.v06.xyz/api/tiktok/info?url=$url"));
        if (apiRes.statusCode == 200) {
          final data = json.decode(apiRes.body);
          if (data['status'] == true && data['data'] != null) {
            String? videoUrl = data['data']['video'] ?? data['data']['play'];
            if (videoUrl != null) {
              log("Universal Success via Final Fallback!");
              resolvedRemoteVideoUrl = videoUrl;
              isImage = false;
              return null;
            }
          }
        }
      } catch (e) { log("Final Fallback failed: $e"); }

      // --- ENGINE 6: Specialized TikTok Fallback (Known working domain) ---
      if (url.contains("tiktok.com")) {
        try {
          final res = await http.get(Uri.parse("https://www.tikwm.com/api/?url=$url"));
          if (res.statusCode == 200) {
            final data = json.decode(res.body);
            if (data['code'] == 0 && data['data'] != null) {
              String playUrl = data['data']['play'];
              log("TikTok Success via Engine 3");
              resolvedRemoteVideoUrl = playUrl;
              isImage = false;
              return null;
            }
          }
        } catch (e) { log("Engine 3 failed: $e"); }
      }
      final headers = {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
        'Referer': 'https://www.google.com/',
      };
      final response = await http.get(Uri.parse(url), headers: headers);
      if (response.statusCode == 200) {
        final html = response.body;
        final pattern = RegExp(r'property="og:video" content="([^"]+)"');
        final match = pattern.firstMatch(html);
        if (match != null) {
          log("Success via Raw Scrape");
          resolvedRemoteVideoUrl = match.group(1)!.replaceAll('&amp;', '&');
          isImage = false;
          return null;
        }
      }

      filemessage = 'Unable to extract video. Post might be private.';
      return null;
    } catch (e) {
      log("All Extraction Engines Failed: $e");
      filemessage = 'Service busy. Please try again later.';
      return null;
    }
  }

  String? _extractInstagramShortcode(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final segments = uri.pathSegments;
    for (var i = 0; i < segments.length - 1; i++) {
      final segment = segments[i].toLowerCase();
      if (segment == 'reel' || segment == 'p' || segment == 'tv') {
        final code = segments[i + 1].trim();
        if (code.isNotEmpty) return code;
      }
    }
    return null;
  }

  List<String> _buildFacebookCandidateUrls(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return [url];

    final cleanedUri = uri.replace(fragment: '');
    final normalized = cleanedUri.toString();
    final query = cleanedUri.hasQuery ? '?${cleanedUri.query}' : '';
    final fullPathWithQuery = '${cleanedUri.path}$query';
    final candidates = <String>{
      url,
      normalized,
      "https://m.facebook.com$fullPathWithQuery",
      "https://mbasic.facebook.com$fullPathWithQuery",
      "https://www.facebook.com/plugins/video.php?href=${Uri.encodeComponent(normalized)}",
      "https://r.jina.ai/http://${cleanedUri.host}$fullPathWithQuery",
      "https://r.jina.ai/http://m.facebook.com$fullPathWithQuery",
      "https://r.jina.ai/http://mbasic.facebook.com$fullPathWithQuery",
    };

    // If URL is /reel/<id>, add common watch endpoints too.
    final segments = cleanedUri.pathSegments;
    if (segments.length >= 2 && segments.first.toLowerCase() == 'reel') {
      final reelId = segments[1];
      candidates.add("https://www.facebook.com/watch/?v=$reelId");
      candidates.add("https://m.facebook.com/watch/?v=$reelId");
      candidates.add("https://mbasic.facebook.com/watch/?v=$reelId");
      candidates.add("https://www.facebook.com/video.php?v=$reelId");
      candidates.add("https://m.facebook.com/video.php?v=$reelId");
    }

    // If URL is /watch/?v=<id>, add direct /video.php and watch variants.
    if (segments.isNotEmpty && segments.first.toLowerCase() == 'watch') {
      final watchId = cleanedUri.queryParameters['v'];
      if (watchId != null && watchId.isNotEmpty) {
        candidates.add("https://www.facebook.com/video.php?v=$watchId");
        candidates.add("https://m.facebook.com/video.php?v=$watchId");
        candidates.add("https://mbasic.facebook.com/video.php?v=$watchId");
        candidates.add("https://www.facebook.com/watch/?v=$watchId");
        candidates.add("https://m.facebook.com/watch/?v=$watchId");
        candidates.add("https://mbasic.facebook.com/watch/?v=$watchId");
      }
    }

    return candidates.toList();
  }

  Future<String?> _extractDailymotionVideoId(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;

    final host = uri.host.toLowerCase();
    if (host.contains('dai.ly')) {
      if (uri.pathSegments.isNotEmpty) {
        return uri.pathSegments.first;
      }
    }

    if (host.contains('dailymotion.com')) {
      final segments = uri.pathSegments;
      for (var i = 0; i < segments.length - 1; i++) {
        if (segments[i].toLowerCase() == 'video') {
          return segments[i + 1];
        }
      }
    }
    return null;
  }

  Future<String?> _extractPlayableVideoUrlFromWebPage(String pageUrl) async {
    try {
      final response = await Dio().get<String>(
        pageUrl,
        options: Options(
          responseType: ResponseType.plain,
          headers: {
            'User-Agent':
                'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1',
            'Accept':
                'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
            'Accept-Language': 'en-US,en;q=0.9',
            'Referer': 'https://www.google.com/',
          },
          followRedirects: true,
          validateStatus: (status) => status != null && status >= 200 && status < 400,
        ),
      );
      final html = response.data ?? '';
      if (html.isEmpty) return null;

      // JSON responses often carry the direct URL in video_url fields.
      final jsonPatterns = <RegExp>[
        RegExp(r'"video_url"\s*:\s*"([^"]+)"', caseSensitive: false),
        RegExp(r'"video_versions"\s*:\s*\[\s*\{\s*"url"\s*:\s*"([^"]+)"',
            caseSensitive: false),
      ];
      for (final pattern in jsonPatterns) {
        final match = pattern.firstMatch(html);
        if (match == null) continue;
        var cleaned = (match.group(1) ?? '')
            .replaceAll(r'\/', '/')
            .replaceAll(r'\u0026', '&')
            .replaceAll('&amp;', '&')
            .trim();
        if (cleaned.startsWith('http://') || cleaned.startsWith('https://')) {
          return cleaned;
        }
      }

      final patterns = <RegExp>[
        RegExp(r'''<meta[^>]+property=["']og:video(?::url)?["'][^>]+content=["']([^"']+)["']''', caseSensitive: false),
        RegExp(r'''<meta[^>]+name=["']twitter:player:stream["'][^>]+content=["']([^"']+)["']''', caseSensitive: false),
        RegExp(r'"contentUrl"\s*:\s*"([^"]+)"', caseSensitive: false),
        RegExp(r'"playback_url"\s*:\s*"([^"]+)"', caseSensitive: false),
        RegExp(r'"playable_url(?:_quality_hd)?"\s*:\s*"([^"]+)"', caseSensitive: false),
        RegExp(r'"(?:hd|sd)_src(?:_no_ratelimit)?"\s*:\s*"([^"]+)"', caseSensitive: false),
        RegExp(r'''https?:\\?/\\?/[^"']+\.(?:m3u8|mp4)[^"']*''', caseSensitive: false),
      ];

      for (final pattern in patterns) {
        final match = pattern.firstMatch(html);
        if (match == null) continue;
        final raw = match.group(1) ?? match.group(0) ?? '';
        var cleaned = raw.replaceAll(r'\/', '/').replaceAll('&amp;', '&');
        cleaned = cleaned.replaceAll('"', '').trim();
        if (cleaned.startsWith('//')) {
          cleaned = 'https:$cleaned';
        }
        if (cleaned.startsWith('http://') || cleaned.startsWith('https://')) {
          return cleaned;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<File?> downloadVideoFromYouTube(String videoUrl) async {
    final youtube = YoutubeExplode();
    try {
      // Get video details
      var video = await youtube.videos.get(videoUrl);
      var videoTitle = video.title;
      log('Video Title: $videoTitle');

      // Get the best video stream
      var videoStreamManifest =
          await youtube.videos.streamsClient.getManifest(video.id);
      var videoStreamInfo = videoStreamManifest.muxed.withHighestBitrate();
      log('Video Stream Got');

      var dio = Dio(BaseOptions(
        persistentConnection: true,
      ));

      // Send a HEAD request to retrieve the content size without downloading the entire file
      var response = await dio.head(
        videoStreamInfo.url.toString(),
        options: Options(
          persistentConnection: true,
        ),
      );

      // Check the content size (video file size) from the response headers
      var contentSizeHeader = response.headers.value('content-length');
      var videoFileSizeInBytes = int.tryParse(contentSizeHeader ?? '') ?? 0;
      var videoFileSizeInMB = videoFileSizeInBytes / (1024 * 1024);
      log('Video File Size: $videoFileSizeInMB MB');

      // Proceed with the download only if the video file size is within the limit
      if (videoFileSizeInMB <= 50.0) {
        response = await dio.get(
          videoStreamInfo.url.toString(),
          options: Options(responseType: ResponseType.bytes),
        );

        Directory dir = await getApplicationDocumentsDirectory();
        var savePath =
            '${dir.path}/${DateTime.now().millisecondsSinceEpoch}.mp4';

        // Save the video to the local file
        File file = await File(savePath).writeAsBytes(response.data);

        // Add file to the list and update the UI
        // Add your code to handle the downloaded video file as needed

        isYoutubeVideoDownloaded = true;
        log('All Done');
        return file;
      } else {
        // For larger videos, stream directly instead of failing.
        log('Video file size exceeds 50 MB. Falling back to streaming URL.');
        resolvedRemoteVideoUrl = videoStreamInfo.url.toString();
        isImage = false;
        filemessage = '';
        return null;
      }
    } catch (error) {
      log('Error while downloading: $error');
      filemessage = 'Unable to load YouTube media right now';
      // Handle errors as needed
      return null;
    } finally {
      youtube.close();
    }
  }

  @override
  void onInit() {
    super.onInit();
    getapps();
  }
}
