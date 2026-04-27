import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive/hive.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:vr_converter_appsgrid/app/modules/home/controllers/ads_controller.dart';
import 'package:vr_converter_appsgrid/app/modules/home/controllers/home_controller.dart';
import 'package:vr_converter_appsgrid/app/modules/home/views/image_library_view.dart';
import 'package:vr_converter_appsgrid/app/modules/home/views/video_library_view.dart';
import 'package:vr_converter_appsgrid/app/utils/app_analytics.dart';
import 'package:vr_converter_appsgrid/app/utils/extensions.dart';
import 'package:vr_converter_appsgrid/app/utils/functions.dart';
import 'package:vr_converter_appsgrid/app/utils/helpers.dart';
import 'package:vr_converter_appsgrid/app/widgets/playlist_bottom_sheets.dart';

class PlayListPage extends StatefulWidget {
  const PlayListPage({Key? key}) : super(key: key);

  @override
  State<PlayListPage> createState() => _PlayListPageState();
}

class _PlayListPageState extends State<PlayListPage> {
  static const String _lastPlayedLabel = "Last Played";

  final GoogleAdsController ads = Get.find();
  final HomeController controller = Get.find();
  final TextEditingController _playlistNameController = TextEditingController();

  Box? lastPlayedBox;
  Box? playlistItemsBox;
  Box? playlistsBox;

  bool _boxesReady = false;
  String _selectedFolder = _lastPlayedLabel;
  List<String> _playlistNames = [];
  List<Map<String, dynamic>> _visibleItems = [];

  @override
  void initState() {
    super.initState();
    _initBoxes();
    if (ads.bannerStatus == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ads.createPlaylistPageBanner(context);
        }
      });
    }
  }

  Future<void> _initBoxes() async {
    if (!Hive.isBoxOpen('last_played')) {
      await Hive.openBox('last_played');
    }
    if (!Hive.isBoxOpen('playlists')) {
      await Hive.openBox('playlists');
    }
    if (!Hive.isBoxOpen('playlist_items')) {
      await Hive.openBox('playlist_items');
    }

    lastPlayedBox = Hive.box('last_played');
    playlistsBox = Hive.box('playlists');
    playlistItemsBox = Hive.box('playlist_items');

    _refreshPlaylistNames();
    _refreshVisibleItems();

    if (!mounted) return;
    setState(() {
      _boxesReady = true;
    });
  }

  void _refreshPlaylistNames() {
    if (playlistsBox == null) return;
    final names = playlistsBox!.values
        .map((e) => (e["name"] ?? "").toString())
        .where((e) => e.trim().isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    _playlistNames = names;
    if (_selectedFolder != _lastPlayedLabel &&
        !_playlistNames.contains(_selectedFolder)) {
      _selectedFolder = _lastPlayedLabel;
    }
  }

  void _refreshVisibleItems() {
    if (lastPlayedBox == null || playlistItemsBox == null) return;

    final List<Map<String, dynamic>> rows;
    if (_selectedFolder == _lastPlayedLabel) {
      rows = lastPlayedBox!.keys.map((key) {
        final v = lastPlayedBox!.get(key);
        return _normalizedItem(v, key: key);
      }).toList();
    } else {
      rows = playlistItemsBox!.keys.map((key) {
        final v = playlistItemsBox!.get(key);
        return _normalizedItem(v, key: key);
      }).where((item) => item["playlist"] == _selectedFolder).toList();
    }

    rows.sort((a, b) =>
        ((b["createdAt"] ?? 0) as int).compareTo((a["createdAt"] ?? 0) as int));
    _visibleItems = rows;
  }

  Map<String, dynamic> _normalizedItem(dynamic raw, {required dynamic key}) {
    return {
      "key": key,
      "type": (raw["type"] ?? "local").toString(),
      "mediaId": (raw["mediaId"] ?? "").toString(),
      "sourceUrl": (raw["sourceUrl"] ?? "").toString(),
      "url": (raw["url"] ?? "").toString(),
      "title": (raw["title"] ?? "").toString(),
      "thumbnail": raw["thumbnail"],
      "isimage": raw["isimage"] == true,
      "assetId": (raw["assetId"] ?? "").toString(),
      "playlist": (raw["playlist"] ?? "").toString(),
      "createdAt": raw["createdAt"] is int ? raw["createdAt"] as int : 0,
    };
  }

  String _mediaIdFromItem(Map<String, dynamic> item) {
    final String sourceUrl = (item["sourceUrl"] ?? "").toString();
    final String assetId = (item["assetId"] ?? "").toString();
    final String path = (item["url"] ?? "").toString();
    if (sourceUrl.isNotEmpty) return "url:$sourceUrl";
    if (assetId.isNotEmpty) return "asset:$assetId";
    return "path:$path";
  }

  Future<void> _renamePlaylist(String oldName, [StateSetter? menuState]) async {
    final TextEditingController renameController = TextEditingController(text: oldName);
    final newName = await Get.dialog<String?>(
      Dialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Rename Playlist",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              20.SpaceX,
              TextField(
                controller: renameController,
                autofocus: true,
                contextMenuBuilder: (context, editableTextState) {
                  return AdaptiveTextSelectionToolbar.editableText(
                    editableTextState: editableTextState,
                  );
                },
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Enter new name",
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              20.SpaceX,
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    FocusScope.of(context).unfocus();
                    Get.back(result: renameController.text.trim());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorHelper.greenColor,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text("Rename"),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );

    if (newName != null && newName.isNotEmpty && newName != oldName) {
      final keys = playlistsBox!.keys.toList();
      for (final key in keys) {
        final val = playlistsBox!.get(key);
        if (val["name"] == oldName) {
          await playlistsBox!.put(key, {...val, "name": newName});
        }
      }
      final itemKeys = playlistItemsBox!.keys.toList();
      for (final key in itemKeys) {
        final val = playlistItemsBox!.get(key);
        if (val["playlist"] == oldName) {
          await playlistItemsBox!.put(key, {...val, "playlist": newName});
        }
      }
      _refreshPlaylistNames();
      if (menuState != null) {
        menuState(() {}); // Refresh the menu UI in real-time
      }
      setState(() {
        if (_selectedFolder == oldName) _selectedFolder = newName;
        _refreshVisibleItems();
      });
      Requests.snackBar("Renamed to '$newName'");
    }
  }

  Future<void> _deletePlaylist(String name, [StateSetter? menuState]) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text("Delete Playlist", style: TextStyle(color: Colors.white)),
        content: Text("Are you sure you want to delete '$name'?", style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text("Cancel")),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text("Delete", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final keys = playlistsBox!.keys.toList();
      for (final key in keys) {
        final val = playlistsBox!.get(key);
        if (val["name"] == name) {
          await playlistsBox!.delete(key);
        }
      }
      final itemKeys = playlistItemsBox!.keys.toList();
      for (final key in itemKeys) {
        final val = playlistItemsBox!.get(key);
        if (val["playlist"] == name) {
          await playlistItemsBox!.delete(key);
        }
      }
      _refreshPlaylistNames();
      if (menuState != null) {
        menuState(() {}); // Refresh the menu UI in real-time
      }
      setState(() {
        if (_selectedFolder == name) _selectedFolder = _lastPlayedLabel;
        _refreshVisibleItems();
      });
      Requests.snackBar("Playlist '$name' deleted");
    }
  }

  Future<void> _createPlaylistSheet([StateSetter? menuState]) async {
    final name = await PlaylistBottomSheets.showCreatePlaylistSheet(context);
    if (name == null || name.isEmpty) return;

    final exists = _playlistNames.any((e) => e.toLowerCase() == name.toLowerCase());
    if (exists) {
      Requests.snackBar("Playlist already exists");
      return;
    }

    await playlistsBox?.add({
      "name": name,
      "createdAt": DateTime.now().millisecondsSinceEpoch,
    });
    _refreshPlaylistNames();
    if (menuState != null) {
      menuState(() {}); // Refresh the menu UI in real-time
    }
    setState(() {
      _selectedFolder = name;
      _refreshVisibleItems();
    });
    Requests.snackBar("Playlist '$name' created");
  }

  Future<void> _onDropdownSelection(String value) async {
    if (value == "add_playlist") {
      AppAnalytics.createPlaylistClick();
      await _createPlaylistSheet();
      return;
    }
    setState(() {
      _selectedFolder = value;
      _refreshVisibleItems();
    });
  }

  String _mediaTitle(Map<String, dynamic> item) {
    final String title = (item["title"] ?? "").toString().trim();
    if (title.isNotEmpty) return title;
    final String sourceUrl = (item["sourceUrl"] ?? "").toString().trim();
    if (sourceUrl.isNotEmpty) return sourceUrl;
    final String path = (item["url"] ?? "").toString();
    if (path.isNotEmpty) return path.split('/').last;
    return "Untitled Media";
  }

  Future<void> _addToLastPlayed(Map<String, dynamic> item) async {
    if (lastPlayedBox == null) return;
    final mediaId = _mediaIdFromItem(item);
    for (final key in lastPlayedBox!.keys.toList()) {
      final value = lastPlayedBox!.get(key);
      if ((value["mediaId"] ?? "").toString() == mediaId) {
        await lastPlayedBox!.delete(key);
      }
    }
    await lastPlayedBox!.add({
      "type": item["type"] ?? "local",
      "mediaId": mediaId,
      "sourceUrl": item["sourceUrl"] ?? "",
      "url": item["url"],
      "title": item["title"],
      "thumbnail": item["thumbnail"],
      "isimage": item["isimage"] == true,
      "assetId": item["assetId"] ?? "",
      "createdAt": DateTime.now().millisecondsSinceEpoch,
    });
    _refreshVisibleItems();
  }

  Future<void> _addItemToPlaylistSheet(Map<String, dynamic> item) async {
    await PlaylistBottomSheets.showAddToPlaylistSheet(
      context: context,
      playlists: _playlistNames,
      onCreateNew: () async {
        await _createPlaylistSheet();
        // After creating, we can re-open the add sheet or just save to the new one.
        // For simplicity, let's just let them create it.
      },
      onPlaylistSelected: (selected) async {
        final String mediaId = _mediaIdFromItem(item);
        final alreadyExists = playlistItemsBox!.values.any((value) {
          return (value["playlist"] ?? "").toString() == selected &&
              (value["mediaId"] ?? "").toString() == mediaId;
        });

        if (alreadyExists) {
          Requests.snackBar("Already in '$selected'");
          return;
        }

        await playlistItemsBox!.add({
          "playlist": selected,
          "type": item["type"] ?? "local",
          "mediaId": mediaId,
          "sourceUrl": item["sourceUrl"] ?? "",
          "url": item["url"],
          "title": item["title"],
          "thumbnail": item["thumbnail"],
          "isimage": item["isimage"] == true,
          "assetId": item["assetId"] ?? "",
          "createdAt": DateTime.now().millisecondsSinceEpoch,
        });

        Requests.snackBar("Saved to $selected");
        setState(() {
          _refreshVisibleItems();
        });
      },
    );
  }

  Future<void> _deleteCurrentItem(Map<String, dynamic> item) async {
    if (_selectedFolder == _lastPlayedLabel) {
      await lastPlayedBox?.delete(item["key"]);
    } else {
      await playlistItemsBox?.delete(item["key"]);
    }
    AppAnalytics.playlistDeleteClick();
    setState(() {
      _refreshVisibleItems();
    });
  }

  Future<void> _openItem(Map<String, dynamic> item) async {
    final type = (item["type"] ?? "local").toString();
    if (type == "url") {
      final String sourceUrl = (item["sourceUrl"] ?? "").toString().trim();
      final String playableUrl = (item["url"] ?? "").toString().trim();
      if (sourceUrl.isEmpty && playableUrl.isEmpty) {
        Requests.snackBar("URL is not available");
        return;
      }
      if (playableUrl.startsWith("http")) {
        await controller.addLastPlayedUrl(
          sourceUrl: sourceUrl.isNotEmpty ? sourceUrl : playableUrl,
          localPath: playableUrl,
          isImage: false,
        );
        _refreshVisibleItems();
        Get.to(() => VideoPlayerPage(videoUrl: playableUrl));
        return;
      }
      try {
        Requests.showLoader();
        final file = await controller.downloadAndCheckFileType(sourceUrl);
        if (Get.isDialogOpen ?? false) Get.back();
        if (file == null) {
          if (controller.resolvedRemoteVideoUrl.isNotEmpty) {
            await controller.addLastPlayedUrl(
              sourceUrl: sourceUrl,
              localPath: controller.resolvedRemoteVideoUrl,
              isImage: false,
            );
            _refreshVisibleItems();
            Get.to(
              () => VideoPlayerPage(videoUrl: controller.resolvedRemoteVideoUrl),
            );
            return;
          }
          Requests.snackBar(controller.filemessage.isNotEmpty
              ? controller.filemessage
              : "Unable to load media from URL");
          return;
        }
        await controller.addLastPlayedUrl(
          sourceUrl: sourceUrl,
          localPath: file.path,
          isImage: controller.isImage,
        );
        _refreshVisibleItems();
        if (controller.isImage) {
          Get.to(() => ImagePlayerPage(path: file.path));
        } else {
          Get.to(() => VideoPlayerPage(filePath: file.path));
        }
      } catch (_) {
        if (Get.isDialogOpen ?? false) Get.back();
        Requests.snackBar("Unable to load media from URL");
      }
      return;
    }

    String path = (item["url"] ?? "").toString();
    final String assetId = (item["assetId"] ?? "").toString();
    File? file;
    if (path.isNotEmpty) {
      final f = File(path);
      if (f.existsSync()) file = f;
    }
    if (file == null && assetId.isNotEmpty) {
      final entity = await AssetEntity.fromId(assetId);
      final recovered = await entity?.file;
      if (recovered != null) {
        file = recovered;
        path = recovered.path;
      }
    }
    if (file == null) {
      Requests.snackBar("This file is no longer available on device");
      return;
    }

    await _addToLastPlayed({
      "type": "local",
      "sourceUrl": item["sourceUrl"] ?? "",
      "url": path,
      "title": item["title"],
      "thumbnail": item["thumbnail"],
      "isimage": item["isimage"] == true,
      "assetId": assetId,
    });

    if (item["isimage"] == true) {
      Get.to(() => ImagePlayerPage(path: path));
    } else {
      Get.to(() => VideoPlayerPage(filePath: path));
    }
  }

  Future<void> _openItemWithAd(Map<String, dynamic> item) async {
    ads.showselectintad(onAdDismissed: () => _openItem(item));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorHelper.greenColor,
        elevation: 0,
        leadingWidth: 120,
        leading: Row(
          children: [
            IconButton(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.arrow_back, color: ColorHelper.blackColor),
            ),
            Text(
              "Playlist",
              textScaleFactor: ScaleSize.textScaleFactor(context),
              style: const TextStyle(
                color: ColorHelper.blackColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          GestureDetector(
            onTap: _showPlaylistSelector,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    _selectedFolder,
                    style: const TextStyle(
                      color: ColorHelper.blackColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  4.SpaceY,
                  const Icon(Icons.keyboard_arrow_down, color: ColorHelper.blackColor),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(color: ColorHelper.blackColor),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: !_boxesReady
              ? const Center(
                  child: CircularProgressIndicator(color: ColorHelper.greenColor),
                )
              : _visibleItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.playlist_play, size: 80, color: Colors.white10),
                          20.SpaceX,
                          Text(
                            _selectedFolder == _lastPlayedLabel
                                ? "Your recently played items will appear here"
                                : "This playlist is empty",
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white54, fontSize: 16),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _visibleItems.length,
                      padding: const EdgeInsets.only(top: 10, bottom: 20),
                      itemBuilder: (context, index) {
                        final item = _visibleItems[index];
                        return _buildMediaCard(item);
                      },
                    ),
        ),
      ),
      // bottomNavigationBar: Obx(() {
      //   final bool subscribed = ads.isSubscribed.value;
      //   if (subscribed) return const SizedBox.shrink();
      //   return Container(
      //     height: Get.height * .075,
      //     alignment: Alignment.center,
      //     color: Colors.white,
      //     child: ads.isplaylistpagebannerloaded.isTrue
      //         ? AdWidget(ad: ads.playlistPageBanner)
      //         : ads.showApiPlaylistBanner.isTrue
      //             ? ads.getApiBannerWidget()
      //             : const Text(
      //                 "Advertisement",
      //                 style: TextStyle(
      //                   color: Colors.black54,
      //                   fontWeight: FontWeight.w600,
      //                 ),
      //               ),
      //   );
      // }),
   
    );
  }

  void _showPlaylistSelector() {
    Get.dialog(
      Stack(
        children: [
          Positioned(
            top: kToolbarHeight + MediaQuery.of(context).padding.top + 5,
            right: 10,
            child: Material(
              color: Colors.transparent,
              child: StatefulBuilder(
                builder: (context, setMenuState) {
                  final options = [_lastPlayedLabel, ..._playlistNames];
                  return Container(
                    width: 250,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: ColorHelper.greenColor, width: 1),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 10, offset: const Offset(0, 5)),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ...options.map((name) {
                          final isSelected = _selectedFolder == name;
                          return InkWell(
                            onTap: () {
                              _onDropdownSelection(name);
                              Get.back();
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              child: Row(
                                children: [
                                  Icon(
                                    isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                                    color: isSelected ? ColorHelper.greenColor : Colors.white38,
                                    size: 20,
                                  ),
                                  12.SpaceY,
                                  Expanded(
                                    child: Text(
                                      name,
                                      style: const TextStyle(color: Colors.white, fontSize: 15),
                                    ),
                                  ),
                                  if (name != _lastPlayedLabel)
                                    PopupMenuButton<String>(
                                      icon: const Icon(Icons.more_vert, color: Colors.white54, size: 20),
                                      color: const Color(0xFF2C2C2C),
                                      onSelected: (subVal) {
                                        if (subVal == "edit") {
                                          _renamePlaylist(name, setMenuState);
                                        } else if (subVal == "delete") {
                                          _deletePlaylist(name, setMenuState);
                                        }
                                      },
                                      itemBuilder: (ctx) => [
                                        const PopupMenuItem(
                                          value: "edit",
                                          child: Row(children: [Icon(Icons.edit, color: Colors.white, size: 16), SizedBox(width: 8), Text("Edit", style: TextStyle(color: Colors.white))]),
                                        ),
                                        const PopupMenuItem(
                                          value: "delete",
                                          child: Row(children: [Icon(Icons.delete, color: Colors.redAccent, size: 16), SizedBox(width: 8), Text("Delete", style: TextStyle(color: Colors.white))]),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          );
                        }),
                        const Divider(color: Colors.white10, height: 1),
                        InkWell(
                          onTap: () => _createPlaylistSheet(setMenuState),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                Icon(Icons.add, color: ColorHelper.greenColor, size: 24),
                                SizedBox(width: 12),
                                Text("New Playlist", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      barrierColor: Colors.transparent,
    );
  }

  Widget _buildMediaCard(Map<String, dynamic> item) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openItemWithAd(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: Row(
        children: [
          // Thumbnail - Square with border as per Figma
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white24, width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: item["thumbnail"] is Uint8List
                  ? Image.memory(
                      item["thumbnail"],
                      fit: BoxFit.cover,
                    )
                  : const Icon(Icons.image, color: Colors.white10, size: 40),
            ),
          ),
          16.SpaceY,
          // Title
          Expanded(
            child: Text(
              _mediaTitle(item),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          16.SpaceY,
          // Actions - Circular Neon Green Buttons
          Row(
            children: [
              GestureDetector(
                onTap: () => _addItemToPlaylistSheet(item),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: ColorHelper.greenColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, color: ColorHelper.blackColor, size: 24),
                ),
              ),
              8.SpaceY,
              GestureDetector(
                onTap: () => _deleteCurrentItem(item),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: ColorHelper.greenColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.delete, color: ColorHelper.blackColor, size: 24),
                ),
              ),
            ],
          ),
        ],
        ),
      ),
    );
  }
}
