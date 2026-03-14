import 'package:flutter/material.dart';
class PlayerCenterControls extends StatelessWidget {
  final bool isPlaying;
  final VoidCallback onPlayPause;
  const PlayerCenterControls({
    super.key,
    required this.isPlaying,
    required this.onPlayPause,
  });
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
        child: IconButton(
          iconSize: 64,
          icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white),
          onPressed: onPlayPause,
        ),
      ),
    );
  }
}