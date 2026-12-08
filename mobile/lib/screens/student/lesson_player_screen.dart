import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/theme.dart';
import '../../viewmodels/lesson_player_view_model.dart';

/// Full-screen lesson player.
///
/// Google Drive lessons are streamed straight into a native video player, so
/// the Drive page (download, share, "open in Drive") is never shown. Direct
/// video files use the same native player; YouTube lessons fall back to the
/// embedded YouTube player because it cannot be streamed natively.
class LessonPlayerScreen extends StatefulWidget {
  const LessonPlayerScreen({
    super.key,
    required this.title,
    required this.url,
    this.provider,
  });

  final String title;
  final String url;
  final String? provider;

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  late final LessonPlayerViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = LessonPlayerViewModel(url: widget.url, provider: widget.provider);
    _vm.start();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _vm,
          builder: (context, _) {
            final video = _vm.video;
            if (_vm.fullscreen && video != null) {
              return _NativeVideo(
                controller: video,
                onClose: _vm.exitFullscreen,
                fullscreen: true,
                title: widget.title,
              );
            }
            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
                  color: Colors.black,
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyStrong.copyWith(
                            color: Colors.white,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (!_vm.fullscreen)
                        IconButton(
                          tooltip: 'Fullscreen',
                          onPressed: _vm.toggleFullscreen,
                          icon: const Icon(
                            Icons.fullscreen_rounded,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: _vm.videoError != null
                      ? _PlayerError(
                          message: _vm.videoError!,
                          onRetry: _vm.retry,
                        )
                      : video != null
                      ? _NativeVideo(
                          controller: video,
                          onClose: () => Navigator.of(context).maybePop(),
                          fullscreen: false,
                          title: widget.title,
                        )
                      : _buildWeb(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildWeb() {
    final web = _vm.web;
    if (web == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accent),
      );
    }
    return Stack(
      children: [
        WebViewWidget(controller: web),
        if (_vm.webLoading)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(
              minHeight: 2,
              color: AppColors.accent,
              backgroundColor: Colors.transparent,
            ),
          ),
        if (_vm.webLoading && _vm.webError == null)
          const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          ),
        if (_vm.webError != null)
          _PlayerError(message: _vm.webError!, onRetry: _vm.retry),
      ],
    );
  }
}

void _applyToggle(VideoPlayerController controller, VideoPlayerValue value) {
  if (value.isCompleted) {
    controller.seekTo(Duration.zero);
    controller.play();
  } else if (value.isPlaying) {
    controller.pause();
  } else {
    controller.play();
  }
}

void _retryPlayback(VideoPlayerController controller) {
  controller.seekTo(Duration.zero);
  controller.play();
}

class _NativeVideo extends StatelessWidget {
  const _NativeVideo({
    required this.controller,
    required this.onClose,
    this.fullscreen = false,
    required this.title,
  });

  final VideoPlayerController controller;
  final VoidCallback onClose;
  final bool fullscreen;
  final String title;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        if (value.hasError) {
          return _PlayerError(
            message: value.errorDescription ?? 'The video could not be played.',
            onRetry: () => _retryPlayback(controller),
          );
        }
        if (!value.isInitialized) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          );
        }
        if (fullscreen) {
          return _FullscreenPlayer(
            controller: controller,
            value: value,
            title: title,
            onClose: onClose,
          );
        }
        return _PortraitPlayer(controller: controller, value: value);
      },
    );
  }
}

class _PortraitPlayer extends StatelessWidget {
  const _PortraitPlayer({required this.controller, required this.value});

  final VideoPlayerController controller;
  final VideoPlayerValue value;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _applyToggle(controller, value),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: value.aspectRatio,
              child: VideoPlayer(controller),
            ),
          ),
          if (value.isBuffering)
            const Center(
              child: CircularProgressIndicator(color: Colors.white70),
            ),
          if (!value.isPlaying && !value.isBuffering)
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  value.isCompleted
                      ? Icons.replay_rounded
                      : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 38,
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _VideoControls(controller: controller, value: value),
          ),
        ],
      ),
    );
  }
}

class _FullscreenPlayer extends StatefulWidget {
  const _FullscreenPlayer({
    required this.controller,
    required this.value,
    required this.title,
    required this.onClose,
  });

  final VideoPlayerController controller;
  final VideoPlayerValue value;
  final String title;
  final VoidCallback onClose;

  @override
  State<_FullscreenPlayer> createState() => _FullscreenPlayerState();
}

class _FullscreenPlayerState extends State<_FullscreenPlayer> {
  static const _hideAfter = Duration(seconds: 2);

  Timer? _hideTimer;
  bool _controlsVisible = true;

  @override
  void initState() {
    super.initState();
    _controlsVisible = true;
    if (widget.value.isPlaying) _armHideTimer();
  }

  @override
  void didUpdateWidget(covariant _FullscreenPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value.isPlaying && !oldWidget.value.isPlaying) {
      _armHideTimer();
    }
    if (!widget.value.isPlaying) {
      _hideTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _armHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(_hideAfter, () {
      if (mounted) setState(() => _controlsVisible = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (!mounted) return;
            setState(() => _controlsVisible = true);
            _armHideTimer();
            _applyToggle(widget.controller, widget.value);
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: AspectRatio(
                  aspectRatio: widget.value.aspectRatio,
                  child: VideoPlayer(widget.controller),
                ),
              ),
              if (widget.value.isBuffering)
                const Center(
                  child: CircularProgressIndicator(color: Colors.white70),
                ),
              if (!widget.value.isPlaying && !widget.value.isBuffering)
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.value.isCompleted
                          ? Icons.replay_rounded
                          : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (_controlsVisible)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
              color: Colors.black.withValues(alpha: 0.55),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Close',
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyStrong.copyWith(
                        color: Colors.white,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Exit fullscreen',
                    onPressed: widget.onClose,
                    icon: const Icon(
                      Icons.fullscreen_exit_rounded,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            ignoring: !_controlsVisible,
            child: AnimatedOpacity(
              opacity: _controlsVisible ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              child: _VideoControls(
                controller: widget.controller,
                value: widget.value,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _VideoControls extends StatelessWidget {
  const _VideoControls({required this.controller, required this.value});

  final VideoPlayerController controller;
  final VideoPlayerValue value;

  String _time(Duration value) {
    final hours = value.inHours;
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0
        ? '$hours:$minutes:$seconds'
        : '${value.inMinutes}:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 18, 12, 8),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black87],
        ),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: value.isPlaying ? 'Pause' : 'Play',
            onPressed: () => _applyToggle(controller, value),
            icon: Icon(
              value.isCompleted
                  ? Icons.replay_rounded
                  : value.isPlaying
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
              color: Colors.white,
            ),
          ),
          Text(
            _time(value.position),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: VideoProgressIndicator(
              controller,
              allowScrubbing: true,
              padding: const EdgeInsets.symmetric(vertical: 8),
              colors: const VideoProgressColors(
                playedColor: AppColors.accent,
                bufferedColor: Colors.white30,
                backgroundColor: Colors.white12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _time(value.duration),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerError extends StatelessWidget {
  const _PlayerError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.play_disabled_rounded,
            color: Colors.white70,
            size: 44,
          ),
          const SizedBox(height: 14),
          Text(
            'This video is not available right now.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyStrong.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: onRetry,
            style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}
