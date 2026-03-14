import 'dart:async';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
class DoubleTapSeekLayer extends StatefulWidget {
  final Player player;
  final VoidCallback onTap;
  const DoubleTapSeekLayer({
    super.key,
    required this.player,
    required this.onTap,
  });
  @override
  State<DoubleTapSeekLayer> createState() => _DoubleTapSeekLayerState();
}
class _DoubleTapSeekLayerState extends State<DoubleTapSeekLayer> with TickerProviderStateMixin {
  int _seekAmount = 0;
  Timer? _resetTimer;
  late AnimationController _leftController;
  late AnimationController _rightController;
  bool _showLeft = false;
  bool _showRight = false;
  @override
  void initState() {
    super.initState();
    _leftController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _rightController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _leftController.addStatusListener((status) {
      if (status == AnimationStatus.completed) setState(() => _showLeft = false);
    });
    _rightController.addStatusListener((status) {
      if (status == AnimationStatus.completed) setState(() => _showRight = false);
    });
  }
  @override
  void dispose() {
    _leftController.dispose();
    _rightController.dispose();
    _resetTimer?.cancel();
    super.dispose();
  }
  void _handleSeek(bool isForward) {
    _resetTimer?.cancel();
    setState(() {
      if ((isForward && _seekAmount < 0) || (!isForward && _seekAmount > 0)) {
        _seekAmount = 0;
      }
      _seekAmount += isForward ? 5 : -5;
      if (isForward) {
        _showRight = true;
        _rightController.forward(from: 0.0);
      } else {
        _showLeft = true;
        _leftController.forward(from: 0.0);
      }
    });
    final currentPos = widget.player.state.position;
    final targetPos = currentPos + Duration(seconds: isForward ? 5 : -5);
    widget.player.seek(targetPos);
    _resetTimer = Timer(const Duration(seconds: 1), () {
      setState(() => _seekAmount = 0);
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
                onTap: widget.onTap,
                onDoubleTap: () => _handleSeek(false),
                child: Container(color: Colors.transparent),
              ),
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: widget.onTap,
                onDoubleTap: () => _handleSeek(true),
                child: Container(color: Colors.transparent),
              ),
            ),
          ],
        ),
        if (_showLeft) _buildRipple(isForward: false),
        if (_showRight) _buildRipple(isForward: true),
      ],
    );
  }
  Widget _buildRipple({required bool isForward}) {
    return Align(
      alignment: isForward ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.5,
        height: double.infinity,
        color: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FadeTransition(
              opacity: isForward ? _rightController : _leftController,
              child: Icon(
                isForward ? Icons.fast_forward : Icons.fast_rewind,
                color: Colors.white,
                size: 40,
                shadows: const [
                  Shadow(blurRadius: 10, color: Colors.black, offset: Offset(0, 2))
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "${_seekAmount.abs()}s",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
                shadows: [
                  Shadow(blurRadius: 10, color: Colors.black, offset: Offset(0, 2))
                ]
              ),
            ),
          ],
        ),
      ),
    );
  }
}