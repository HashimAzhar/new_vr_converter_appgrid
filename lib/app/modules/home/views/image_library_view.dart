import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:panorama_viewer/panorama_viewer.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:vr_converter_appsgrid/app/modules/home/controllers/ads_controller.dart';
import 'package:vr_converter_appsgrid/app/modules/home/controllers/home_controller.dart';
import 'package:vr_converter_appsgrid/app/utils/functions.dart';
// import 'package:sensors_plus/sensors_plus.dart';
import 'package:vr_converter_appsgrid/app/utils/helpers.dart';

class ImageLibrary extends StatefulWidget {
  const ImageLibrary({super.key});

  @override
  _ImageLibraryState createState() => _ImageLibraryState();
}

class _ImageLibraryState extends State<ImageLibrary> {
    GoogleAdsController ads=Get.find();
  final List<Widget> _mediaList = [];
  int currentPage = 0;
  int lastPage = 0;
  @override
  void initState() {
    super.initState();
    _fetchNewMedia();

     if (ads.selectInt == null && ads.selectStatus == true) {
        ads.createselectintad();
      }
  }

  HomeController homeController = Get.put(HomeController());

  _handleScrollEvent(ScrollNotification scroll) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent > 0.33) {
      if (currentPage != lastPage) {
        _fetchNewMedia();
      }
    }
  }

  _fetchNewMedia() async {
    lastPage = currentPage;
    var result = await PhotoManager.requestPermissionExtend();
    if (result.isAuth) {
      // success

      List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
          onlyAll: true, type: RequestType.image);
      print(albums);
      List<AssetEntity> media =
          await albums[0].getAssetListPaged(page: currentPage, size: 20);
      print(media);
      List<Widget> temp = [];
      for (var asset in media) {
        temp.add(FutureBuilder(
          future: asset.thumbnailDataWithSize(const ThumbnailSize(200, 200)),
          builder: (BuildContext context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              return InkWell(
                onTap: () async {
                  File? file = await asset.file;
                  if (file == null) {
                    return;
                  }
                  homeController.checkExsitenceAndAdd(
                    file,
                    asset.title,
                    snapshot.data!,
                    true,
                    assetId: asset.id,
                  );
                  final openImage = () {
                    Get.to(ImagePlayerPage(
                      path: file.path,
                    ));
                  };
                  ads.showselectintad(onAdDismissed: openImage);
                },
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                            image: DecorationImage(
                                image: AssetImage(ImageHelper.homebuttonbg))),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.memory(
                            snapshot.data!,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            return Container();
          },
        ));
      }
      setState(() {
        _mediaList.addAll(temp);
        currentPage++;
      });
    } else {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorHelper.greenColor,
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
        ),
        title:  Text(
          "PICTURE LIBRARY",
          textScaleFactor: ScaleSize.textScaleFactor(context),
          style: TextStyle(
              color: ColorHelper.blackColor, fontWeight: FontWeight.w500),
        ),
      ),
      backgroundColor: ColorHelper.blackColor,
      body: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scroll) {
          _handleScrollEvent(scroll);
          return true;
        },
        child: Padding(
          padding: const EdgeInsets.only(top: 20, left: 12, right: 12),
          child: GridView.builder(
              itemCount: _mediaList.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  mainAxisSpacing: 10, crossAxisSpacing: 10, crossAxisCount: 2),
              itemBuilder: (BuildContext context, int index) {
                return _mediaList[index];
              }),
        ),
      ),
    );
  }
}

class ImagePlayerPage extends StatefulWidget {
  final String path;
  const ImagePlayerPage({super.key, required this.path});

  @override
  State<ImagePlayerPage> createState() => _ImagePlayerPageState();
}

class _ImagePlayerPageState extends State<ImagePlayerPage> {
  final double _currentLatitude = 0.0;
  final double _currentLongitude = 0.0;
  @override
  void initState() {
    super.initState();
    _initSensors();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [],
    );
  }

  @override
  void dispose() {
    super.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
  }

  void _initSensors() {
    // gyroscopeEventStream().listen(
    //   (GyroscopeEvent event) {
    //     print(event);
    //     setState(() {
    //       _currentLongitude += event.x;
    //       _currentLatitude += event.y;
    //     });
    //   },
    //   onError: (error) {
    //     // Logic to handle error
    //     // Needed for Android in case sensor is not available
    //   },
    //   cancelOnError: false,
    // );
  }
  void onViewChanged(longitude, latitude, tilt) {
    setState(() {
      _lon = longitude;
      _lat = latitude;
      _tilt = tilt;
    });
  }

  double _lon = 0;
  double _lat = 0;
  double _tilt = 0;
  @override
  Widget build(BuildContext context) {
    return PanoramaViewer(
      animSpeed: 0.1,
      sensorControl: SensorControl.orientation,
      onViewChanged: onViewChanged,
      hotspots: const [],
      child: Image.file(File(widget.path)),
    );
  }
}
