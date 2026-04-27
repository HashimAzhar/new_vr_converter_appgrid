import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vr_converter_appsgrid/app/utils/helpers.dart';
import 'package:vr_converter_appsgrid/app/utils/extensions.dart';
import 'package:vr_converter_appsgrid/app/utils/functions.dart';

class PlaylistBottomSheets {
  static Future<String?> showCreatePlaylistSheet(BuildContext context) async {
    final TextEditingController nameController = TextEditingController();
    return await Get.dialog<String?>(
      Dialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "New Playlist",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              16.SpaceX,
              TextField(
                controller: nameController,
                autofocus: true,
                contextMenuBuilder: (context, editableTextState) {
                  return AdaptiveTextSelectionToolbar.editableText(
                    editableTextState: editableTextState,
                  );
                },
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Enter playlist name",
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: ColorHelper.greenColor),
                  ),
                ),
              ),
              24.SpaceX,
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isNotEmpty) {
                      Get.back(result: name);
                    } else {
                      Requests.snackBar("Playlist name cannot be empty");
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorHelper.greenColor,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Create",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  static Future<String?> showAddToPlaylistSheet({
    required BuildContext context,
    required List<String> playlists,
    required Function(String) onPlaylistSelected,
    required Function() onCreateNew,
  }) async {
    return await Get.bottomSheet<String?>(
      Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.7),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            20.SpaceX,
            const Text(
              "Save to Playlist",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            20.SpaceX,
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: ColorHelper.greenColor,
                child: Icon(Icons.add, color: Colors.black),
              ),
              title: const Text(
                "Create New Playlist",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
              ),
              onTap: () {
                Get.back();
                onCreateNew();
              },
            ),
            const Divider(color: Colors.white12),
            if (playlists.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30.0),
                child: Text(
                  "No playlists yet",
                  style: TextStyle(color: Colors.white38),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: playlists.length,
                  itemBuilder: (context, index) {
                    final name = playlists[index];
                    return ListTile(
                      leading: const Icon(Icons.playlist_add_check, color: ColorHelper.greenColor),
                      title: Text(
                        name,
                        style: const TextStyle(color: Colors.white),
                      ),
                      onTap: () {
                        Get.back();
                        onPlaylistSelected(name);
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}
