import 'dart:async';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:screen_brightness/screen_brightness.dart';
class GestureControlLayer extends StatefulWidget {
  final Player player;
  const GestureControlLayer({super.key, required this.player});
  @override
  State<GestureControlLayer> createState() => _GestureControlLayerState();
}
class _GestureControlLayerState extends State<GestureControlLayer> {
  double _volume = 50.0;
  double _brightness = 0.5;
  bool _showVolume = false;
  bool _showBrightness = false;
  Timer? _hideTimer;
  @override
  void initState() {
    super.initState();
    _volume = widget.player.state.volume;
    _initBrightness();
  }
  Future<void> _initBrightness() async {
    try {
      double bright = await ScreenBrightness().current;
      setState(() {
        _brightness = bright;
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }
  void _onVolumeDrag(DragUpdateDetails details) {
    double delta = details.primaryDelta! / -3.0;
    double newVol = (_volume + delta).clamp(0.0, 100.0);
    setState(() {
      _volume = newVol;
      _showVolume = true;
      _showBrightness = false;
    });
    widget.player.setVolume(newVol);
    _startHideTimer();
  }
  Future<void> _onBrightnessDrag(DragUpdateDetails details) async {
    double delta = details.primaryDelta! / -200.0;
    double newBright = (_brightness + delta).clamp(0.0, 1.0);
    setState(() {
      _brightness = newBright;
      _showBrightness = true;
      _showVolume = false;
    });
    try {
      await ScreenBrightness().setScreenBrightness(newBright);
    } catch (e) {
      debugPrint(e.toString());
    }
    _startHideTimer();
  }
  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _showVolume = false;
          _showBrightness = false;
        });
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragUpdate: _onBrightnessDrag,
                child: Container(color: Colors.transparent),
              ),
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragUpdate: _onVolumeDrag,
                child: Container(color: Colors.transparent),
              ),
            ),
          ],
        ),
        if (_showBrightness)
          _buildSlider(
            icon: Icons.wb_sunny,
            label: "${(_brightness * 100).toInt()}%",
            value: _brightness,
            isLeft: true
          ),
        if (_showVolume)
          _buildSlider(
            icon: Icons.volume_up,
            label: "${_volume.toInt()}",
            value: _volume / 100,
            isLeft: false
          ),
      ],
    );
  }
  Widget _buildSlider({
    required IconData icon,
    required String label,
    required double value,
    required bool isLeft
  }) {
    return Align(
      alignment: isLeft ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        width: 50,
        height: 180,
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: RotatedBox(
                  quarterTurns: -1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: value,
                      backgroundColor: Colors.white24,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isLeft ? Colors.orangeAccent : Colors.blueAccent
                      ),
                      minHeight: 6,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
          ],
        ),
      ),
    );
  }
}