import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
class PlayerTopBar extends StatelessWidget {
  final String videoTitle;
  final String decoderMode;
  final double playbackRate;
  final VoidCallback onBackPressed;
  final VoidCallback onDecoderPressed;
  final VoidCallback onAudioPressed;
  final VoidCallback onSubtitlePressed;
  final VoidCallback onSpeedPressed;
  final VoidCallback onScreenshotPressed;
  final VoidCallback onMenuPressed;
  const PlayerTopBar({
    super.key,
    required this.videoTitle,
    required this.decoderMode,
    required this.playbackRate,
    required this.onBackPressed,
    required this.onDecoderPressed,
    required this.onAudioPressed,
    required this.onSubtitlePressed,
    required this.onSpeedPressed,
    required this.onScreenshotPressed,
    required this.onMenuPressed,
  });
  @override
  Widget build(BuildContext context) {
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    final double iconSize = isPortrait ? 20.0 : 24.0;
    final VisualDensity density = isPortrait ? VisualDensity.compact : VisualDensity.standard;
    final EdgeInsets buttonPadding = isPortrait
        ? const EdgeInsets.symmetric(horizontal: 4)
        : const EdgeInsets.all(8);
    final BoxConstraints constraints = isPortrait
        ? const BoxConstraints()
        : const BoxConstraints(minWidth: 40, minHeight: 40);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isPortrait ? 4.0 : 16.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            iconSize: iconSize,
            onPressed: onBackPressed,
            visualDensity: density,
            padding: buttonPadding,
            constraints: constraints,
          ),
          Expanded(
            child: Text(
              videoTitle,
              style: TextStyle(
                color: Colors.white,
                fontSize: isPortrait ? 15 : 18,
                fontWeight: FontWeight.bold
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          TextButton(
            onPressed: onDecoderPressed,
            style: TextButton.styleFrom(
              backgroundColor: Colors.white10,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
              padding: isPortrait
                  ? const EdgeInsets.symmetric(horizontal: 6, vertical: 0)
                  : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: isPortrait ? Size.zero : null,
              tapTargetSize: isPortrait ? MaterialTapTargetSize.shrinkWrap : null,
            ),
            child: Text(
              decoderMode,
              style: TextStyle(
                color: Colors.blueAccent,
                fontWeight: FontWeight.bold,
                fontSize: isPortrait ? 12 : 14
              )
            ),
          ),
          SizedBox(width: isPortrait ? 0 : 8),
          IconButton(
            icon: Icon(Symbols.music_note, color: Colors.white, size: iconSize),
            onPressed: onAudioPressed,
            visualDensity: density,
            padding: buttonPadding,
            constraints: constraints,
          ),
          IconButton(
            icon: Icon(Symbols.subtitles, color: Colors.white, size: iconSize),
            onPressed: onSubtitlePressed,
            visualDensity: density,
            padding: buttonPadding,
            constraints: constraints,
          ),
          TextButton(
            onPressed: onSpeedPressed,
            style: TextButton.styleFrom(
              padding: buttonPadding,
              minimumSize: isPortrait ? Size.zero : null,
              tapTargetSize: isPortrait ? MaterialTapTargetSize.shrinkWrap : null,
            ),
            child: Text(
              "${playbackRate}x",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: isPortrait ? 13 : 15
              )
            ),
          ),
          IconButton(
            icon: Icon(Icons.camera_alt_outlined, color: Colors.white, size: iconSize),
            onPressed: onScreenshotPressed,
            visualDensity: density,
            padding: buttonPadding,
            constraints: constraints,
          ),
          IconButton(
            icon: Icon(Icons.more_vert, color: Colors.white, size: iconSize),
            onPressed: onMenuPressed,
            visualDensity: density,
            padding: buttonPadding,
            constraints: constraints,
          ),
        ],
      ),
    );
  }
}