import 'dart:async';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:screen_brightness/screen_brightness.dart';
class VideoGestureControls extends StatefulWidget {
  final Player player;
  final double screenWidth;
  const VideoGestureControls({
    super.key,
    required this.player,
    required this.screenWidth,
  });
  @override
  State<VideoGestureControls> createState() => _VideoGestureControlsState();
}
class _VideoGestureControlsState extends State<VideoGestureControls> {
  double _startBrightness = 0.5;
  double _startVolume = 50.0;
  Duration _startPosition = Duration.zero;
  bool _isVisible = false;
  IconData _displayIcon = Icons.info;
  String _displayText = "";
  Timer? _hideTimer;
  static const double _verticalSensitivity = 300.0;
  static const double _horizontalSensitivity = 1000.0;
  void _onVerticalDragStart(DragStartDetails details) async {
    _startVolume = widget.player.state.volume;
    try {
      _startBrightness = await ScreenBrightness().current;
    } catch (e) {
      _startBrightness = 0.5;
    }
    setState(() {
      _isVisible = true;
    });
  }
  void _onVerticalDragUpdate(DragUpdateDetails details) async {
    bool isRightSide = details.globalPosition.dx > (widget.screenWidth / 2);
    double delta = -details.primaryDelta! / _verticalSensitivity;
    if (isRightSide) {
      double newVol = (_startVolume + (delta * 100)).clamp(0.0, 100.0);
      widget.player.setVolume(newVol);
      setState(() {
        _startVolume = newVol;
        _displayIcon = newVol == 0 ? Icons.volume_off : Icons.volume_up;
        _displayText = "${newVol.toInt()}%";
      });
    } else {
      double newBright = (_startBrightness + delta).clamp(0.0, 1.0);
      try {
        await ScreenBrightness().setScreenBrightness(newBright);
      } catch (_) {}
      setState(() {
        _startBrightness = newBright;
        _displayIcon = Icons.wb_sunny;
        _displayText = "${(newBright * 100).toInt()}%";
      });
    }
  }
  void _onHorizontalDragStart(DragStartDetails details) {
    _startPosition = widget.player.state.position;
    setState(() {
      _isVisible = true;
      _displayIcon = Icons.fast_forward;
    });
  }
  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    double dragSensitivity = 1.0;
    double deltaSeconds = (details.primaryDelta! / widget.screenWidth) * 90;
    Duration current = widget.player.state.position;
    Duration newPos = current + Duration(seconds: deltaSeconds.toInt());
    if (newPos < Duration.zero) newPos = Duration.zero;
    if (newPos > widget.player.state.duration) newPos = widget.player.state.duration;
    widget.player.seek(newPos);
    setState(() {
      _displayIcon = deltaSeconds > 0 ? Icons.fast_forward : Icons.fast_rewind;
      _displayText = "${_formatDuration(newPos)} / ${_formatDuration(widget.player.state.duration)}";
    });
  }
  void _onDragEnd(DragEndDetails details) {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _isVisible = false;
        });
      }
    });
  }
  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragStart: _onVerticalDragStart,
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onDragEnd,
      onHorizontalDragStart: _onHorizontalDragStart,
      onHorizontalDragUpdate: _onHorizontalDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(color: Colors.transparent),
          if (_isVisible)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_displayIcon, color: Colors.white, size: 48),
                  const SizedBox(height: 8),
                  Text(
                    _displayText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}