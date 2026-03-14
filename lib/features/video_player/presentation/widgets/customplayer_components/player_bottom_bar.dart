import 'package:flutter/material.dart';
class PlayerBottomBar extends StatelessWidget {
  final Duration position;
  final Duration duration;
  final int fitIndex;
  final List<String> fitNames;
  final ValueChanged<double> onSeek;
  final VoidCallback onSeekStart;
  final VoidCallback onLock;
  final VoidCallback onCycleFit;
  final VoidCallback onRotate;
  final VoidCallback onPiP;
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final VoidCallback onRewind;
  final VoidCallback onForward;
  const PlayerBottomBar({
    super.key,
    required this.position,
    required this.duration,
    required this.fitIndex,
    required this.fitNames,
    required this.onSeek,
    required this.onSeekStart,
    required this.onLock,
    required this.onCycleFit,
    required this.onRotate,
    required this.onPiP,
    required this.isPlaying,
    required this.onPlayPause,
    required this.onRewind,
    required this.onForward,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(_formatDuration(position), style: const TextStyle(color: Colors.white, fontSize: 12)),
              Expanded(
                child: SizedBox(
                  height: 20,
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 2,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
                      activeTrackColor: Colors.blueAccent,
                      inactiveTrackColor: Colors.white24,
                      thumbColor: Colors.white,
                      trackShape: const RectangularSliderTrackShape(),
                    ),
                    child: Slider(
                      value: position.inSeconds.toDouble().clamp(0, duration.inSeconds.toDouble()),
                      min: 0,
                      max: duration.inSeconds.toDouble(),
                      onChangeStart: (_) => onSeekStart(),
                      onChanged: onSeek,
                    ),
                  ),
                ),
              ),
              Text(_formatDuration(duration), style: const TextStyle(color: Colors.white, fontSize: 12)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.lock_open_outlined, color: Colors.white),
                onPressed: onLock,
                tooltip: "Lock Controls",
              ),
              Row(
                children: [
                  IconButton(
                    iconSize: 34,
                    icon: const Icon(Icons.skip_previous, color: Colors.white),
                    onPressed: onRewind,
                  ),
                  const SizedBox(width: 15),
                  GestureDetector(
                    onTap: onPlayPause,
                    child: Container(
                      width: 55,
                      height: 55,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Icon(
                        isPlaying ? Icons.pause : Icons.play_arrow,
                        color: Colors.black,
                        size: 40
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  IconButton(
                    iconSize: 34,
                    icon: const Icon(Icons.skip_next, color: Colors.white),
                    onPressed: onForward,
                  ),
                ],
              ),
              IconButton(
                icon: Icon(fitIndex == 0 ? Icons.aspect_ratio : Icons.crop, color: Colors.white),
                onPressed: onCycleFit,
                tooltip: "Fit: ${fitNames[fitIndex]}",
              ),
            ],
          ),
        ),
      ],
    );
  }
  String _formatDuration(Duration d) {
    final min = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final sec = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "${d.inHours > 0 ? '${d.inHours}:' : ''}$min:$sec";
  }
}