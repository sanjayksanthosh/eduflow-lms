import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'base_view_model.dart';

/// ViewModel for the full-screen lesson player.
///
/// Owns the media controller lifecycle (native video or embedded web player)
/// plus the loading / error / fullscreen state. The View only renders the
/// controllers this exposes and forwards user intents (retry, fullscreen)
/// back here.
class LessonPlayerViewModel extends BaseViewModel {
  LessonPlayerViewModel({required this.url, this.provider});

  final String url;
  final String? provider;

  VideoPlayerController? video;
  WebViewController? web;

  bool webLoading = true;
  String? webError;
  String? videoError;
  bool fullscreen = false;

  bool _disposed = false;

  bool get isYouTube =>
      provider == 'YOUTUBE' ||
      url.contains('youtube.com') ||
      url.contains('youtu.be');

  static String? driveId(String value) {
    final match =
        RegExp(r'/file/d/([A-Za-z0-9_-]+)').firstMatch(value) ??
        RegExp(r'[?&]id=([A-Za-z0-9_-]+)').firstMatch(value);
    return match?.group(1);
  }

  /// Drive's public file endpoint supports HTTP range requests, which is what
  /// AVPlayer/ExoPlayer need for smooth, seekable playback.
  static String driveStreamUrl(String id) =>
      'https://drive.usercontent.google.com/download'
      '?id=$id&export=download&confirm=t';

  static bool looksLikeVideoFile(String value) {
    final path = Uri.tryParse(value)?.path.toLowerCase() ?? '';
    return RegExp(r'\.(mp4|mov|m4v|webm|ogg|m3u8)$').hasMatch(path);
  }

  /// Picks the right player for the lesson source and starts loading it.
  Future<void> start() async {
    final id = driveId(url);
    if (isYouTube) {
      _initWebPlayer();
    } else if (id != null) {
      await _initVideoPlayer(driveStreamUrl(id));
    } else if (looksLikeVideoFile(url)) {
      await _initVideoPlayer(url);
    } else {
      _initWebPlayer();
    }
  }

  Future<void> _initVideoPlayer(String source) async {
    final controller = VideoPlayerController.networkUrl(Uri.parse(source));
    video = controller;
    _notify();
    try {
      await controller.initialize();
      await controller.play();
      videoError = null;
    } on Object {
      videoError = 'The video could not be loaded. It may not be shared yet.';
    } finally {
      _notify();
    }
  }

  void _initWebPlayer() {
    webLoading = true;
    webError = null;
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            webLoading = false;
            _notify();
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame != true) return;
            webLoading = false;
            webError = error.description;
            _notify();
          },
          onNavigationRequest: (_) => NavigationDecision.navigate,
        ),
      )
      ..loadRequest(Uri.parse(url));
    web = controller;
    _notify();
  }

  Future<void> retry() async {
    final oldVideo = video;
    final oldWeb = web;
    video = null;
    web = null;
    videoError = null;
    webError = null;
    webLoading = true;
    _notify();
    await oldVideo?.dispose();
    oldWeb?.clearCache();
    final id = driveId(url);
    if (isYouTube || (id == null && !looksLikeVideoFile(url))) {
      _initWebPlayer();
    } else if (id != null) {
      await _initVideoPlayer(driveStreamUrl(id));
    } else {
      await _initVideoPlayer(url);
    }
  }

  void toggleFullscreen() {
    fullscreen = !fullscreen;
    _notify();
  }

  void exitFullscreen() {
    if (!fullscreen) return;
    fullscreen = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    video?.dispose();
    web = null;
    super.dispose();
  }
}
