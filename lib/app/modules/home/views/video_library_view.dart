import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:vr_converter_appsgrid/app/modules/home/controllers/ads_controller.dart';
import 'package:vr_converter_appsgrid/app/modules/home/controllers/home_controller.dart';
import 'package:vr_converter_appsgrid/app/utils/functions.dart';
import 'package:vr_converter_appsgrid/app/utils/helpers.dart';
import 'package:vr_player/vr_player.dart';

class VideoLibrary extends StatefulWidget {
  const VideoLibrary({super.key});

  @override
  _VideoLibraryState createState() => _VideoLibraryState();
}

class _VideoLibraryState extends State<VideoLibrary> {
  final List<Widget> _mediaList = [];

  GoogleAdsController ads = Get.find();
  int currentPage = 0;
  int lastPage = 0;
  @override
  void initState() {
    super.initState();
    _fetchNewMedia();

    if (ads.bannerStatus == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ads.createnativebanner(context);
        }
      });
    }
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
          onlyAll: true, type: RequestType.video);
      print(albums);
      if (albums.isNotEmpty) {
        List<AssetEntity> media =
            await albums[0].getAssetListPaged(page: currentPage, size: 20);
        print(media);
        List<Widget> temp = [];
        for (var asset in media) {
          temp.add(FutureBuilder(
            future: asset.thumbnailDataWithSize(const ThumbnailSize(200, 200)),
            builder: (BuildContext context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done &&
                  snapshot.data != null) {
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
                      false,
                      assetId: asset.id,
                    );
                    final openVideo = () {
                      Get.to(VideoPlayerPage(
                        filePath: file.path,
                      ));
                    };
                    ads.showselectintad(onAdDismissed: openVideo);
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
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8.0, right: 8),
                        child: Align(
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.play_arrow,
                            size: 32,
                          ),
                        ),
                      )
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
  }
  @override
  void dispose() {
    super.dispose();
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
        title: Text(
          "VIDEO LIBRARY",
          textScaleFactor: ScaleSize.textScaleFactor(context),
          style: const TextStyle(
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
              itemCount: _gridItemCount,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  mainAxisSpacing: 10, crossAxisSpacing: 10, crossAxisCount: 2),
              itemBuilder: (BuildContext context, int index) {
                if (_shouldShowAdCell && index == _adInsertIndex) {
                  if (ads.isnativebannerloaded.isTrue) {
                    return SizedBox(
                      height: 70,
                      width: MediaQuery.of(context).size.width,
                      child: AdWidget(ad: ads.nativebanner),
                    );
                  }
                  return ads.getApiBannerWidget();
                }

                final int mediaIndex =
                    (_shouldShowAdCell && index > _adInsertIndex)
                        ? index - 1
                        : index;

                if (mediaIndex < 0 || mediaIndex >= _mediaList.length) {
                  return const SizedBox.shrink();
                }

                return _mediaList[mediaIndex];
              }),
        ),
      ),
    );
  }

  int get _adInsertIndex => 5;

  bool get _shouldShowAdCell =>
      (ads.isnativebannerloaded.isTrue || ads.showApiHomeBanner.isTrue) &&
      _mediaList.length > _adInsertIndex;

  int get _gridItemCount => _mediaList.length + (_shouldShowAdCell ? 1 : 0);
}

class VideoPlayerPage extends StatefulWidget {
  const VideoPlayerPage({super.key, this.filePath, this.videoUrl});
  final String? filePath;
  final String? videoUrl;

  @override
  _VideoPlayerPageState createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage>
    with TickerProviderStateMixin {
  late VrPlayerController _viewPlayerController;
  late AnimationController _animationController;
  late Animation<double> _animation;
  bool _isShowingBar = false;
  bool _isPlaying = false;
  final bool _isFullScreen = true;
  bool _isVideoFinished = false;
  bool _isVolumeSliderShown = false;
  late double _playerWidth;
  late double _playerHeight;
  String? _duration;
  int? _intDuration;
  bool isVideoLoading = false;
  bool isVideoReady = false;
  String? _currentPosition;
  double _currentSliderValue = 0.1;
  double _seekPosition = 0;

  @override
  void initState() {
    _animationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _animation = Tween<double>(begin: 0, end: 1).animate(_animationController);
    _toggleShowingBar();
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [],
    );
  }

  void _toggleShowingBar() {
    switchVolumeSliderDisplay(show: false);

    _isShowingBar = !_isShowingBar;
    if (_isShowingBar) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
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

    _animationController.stop();
    _animation.removeListener(() {});
  }

  @override
  Widget build(BuildContext context) {
    _playerWidth = MediaQuery.of(context).size.width;
    _playerHeight =
        _isFullScreen ? MediaQuery.of(context).size.height : _playerWidth / 2;

    return Scaffold(
      body: GestureDetector(
        onTap: _toggleShowingBar,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: <Widget>[
            VrPlayer(
              x: 0,
              y: 0,
              onCreated: onViewPlayerCreated,
              width: _playerWidth,
              height: _playerHeight,
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _animation,
                child: ColoredBox(
                  color: Colors.black,
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        icon: Icon(
                          _isVideoFinished
                              ? Icons.replay
                              : _isPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                          color: Colors.white,
                        ),
                        onPressed: playAndPause,
                      ),
                      Text(
                        _currentPosition?.toString() ?? '00:00',
                        textScaleFactor: ScaleSize.textScaleFactor(context),
                        style: const TextStyle(color: Colors.white),
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: ColorHelper.greenColor,
                            inactiveTrackColor: Colors.grey,
                            trackHeight: 5,
                            thumbColor: Colors.white,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 8,
                            ),
                            overlayColor: Colors.purple.withAlpha(32),
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 14,
                            ),
                          ),
                          child: Slider(
                            value: _seekPosition,
                            max: _intDuration?.toDouble() ?? 0,
                            onChangeEnd: (value) {
                              _viewPlayerController.seekTo(value.toInt());
                            },
                            onChanged: (value) {
                              onChangePosition(value.toInt());
                            },
                          ),
                        ),
                      ),
                      Text(
                        _duration?.toString() ?? '99:99',
                        textScaleFactor: ScaleSize.textScaleFactor(context),
                        style: const TextStyle(color: Colors.white),
                      ),
                      // if (_isFullScreen || _isLandscapeOrientation)
                      //   IconButton(
                      //     icon: Icon(
                      //       _isVolumeEnabled
                      //           ? Icons.volume_up_rounded
                      //           : Icons.volume_off_rounded,
                      //       color: Colors.white,
                      //     ),
                      //     onPressed: () =>
                      //         switchVolumeSliderDisplay(show: true),
                      //   ),
                      // IconButton(
                      //   icon: Icon(
                      //     _isFullScreen
                      //         ? Icons.fullscreen_exit
                      //         : Icons.fullscreen,
                      //     color: Colors.white,
                      //   ),
                      //   onPressed: fullScreenPressed,
                      // ),
                      if (_isFullScreen)
                        IconButton(
                          icon: Image.asset(
                            ImageHelper.cardboard,
                            color: Colors.white,
                            height: 40,
                          ),
                          onPressed: cardBoardPressed,
                        )
                      else
                        Container(),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              height: 180,
              right: 4,
              top: MediaQuery.of(context).size.height / 4,
              child: _isVolumeSliderShown
                  ? RotatedBox(
                      quarterTurns: 3,
                      child: Slider(
                        value: _currentSliderValue,
                        divisions: 10,
                        onChanged: onChangeVolumeSlider,
                      ),
                    )
                  : const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }

  void cardBoardPressed() {
    _viewPlayerController.toggleVRMode();
  }

  Future<void> playAndPause() async {
    if (_isVideoFinished) {
      await _viewPlayerController.seekTo(0);
    }

    if (_isPlaying) {
      await _viewPlayerController.pause();
    } else {
      await _viewPlayerController.play();
    }
    if (mounted) {
      setState(() {
        _isPlaying = !_isPlaying;
        _isVideoFinished = false;
      });
    }
  }

  void onViewPlayerCreated(
    VrPlayerController controller,
    VrPlayerObserver observer,
  ) {
    _viewPlayerController = controller;
    observer
      ..onStateChange = onReceiveState
      ..onDurationChange = onReceiveDuration
      ..onPositionChange = onChangePosition
      ..onFinishedChange = onReceiveEnded;
    _viewPlayerController.loadVideo(
      videoPath: widget.filePath,
      videoUrl: widget.videoUrl,
    );
  }

  void onReceiveState(VrState state) {
    switch (state) {
      case VrState.loading:
        if (mounted) {
          setState(() {
            isVideoLoading = true;
          });
        }

        break;
      case VrState.ready:
        if (mounted) {
          setState(() {
            isVideoLoading = false;
            isVideoReady = true;
          });
        }
        break;
      case VrState.buffering:
      case VrState.idle:
        break;
    }
  }

  void onReceiveDuration(int millis) {
    if (mounted) {
      setState(() {
        _intDuration = millis;
        _duration = millisecondsToDateTime(millis);
      });
    }
  }

  void onChangePosition(int millis) {
    if (mounted) {
      setState(() {
        _currentPosition = millisecondsToDateTime(millis);
        _seekPosition = millis.toDouble();
      });
    }
  }

  // ignore: avoid_positional_boolean_parameters
  void onReceiveEnded(bool isFinished) {
    if (mounted) {
      setState(() {
        _isVideoFinished = isFinished;
      });
    }
  }

  void onChangeVolumeSlider(double value) {
    _viewPlayerController.setVolume(value);
    if (mounted) {
      setState(() {
        _currentSliderValue = value;
      });
    }
  }

  void switchVolumeSliderDisplay({required bool show}) {
    if (mounted) {
      setState(() {
        _isVolumeSliderShown = show;
      });
    }
  }

  String millisecondsToDateTime(int milliseconds) =>
      setDurationText(Duration(milliseconds: milliseconds));

  String setDurationText(Duration duration) {
    String twoDigits(int n) {
      if (n >= 10) return '$n';
      return '0$n';
    }

    final twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    final twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return '${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds';
  }
}
