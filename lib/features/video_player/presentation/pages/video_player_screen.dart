import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:get_it/get_it.dart';
import '../widgets/custom_player_controls.dart';
class VideoPlayerScreen extends StatefulWidget {
  final String videoPath;
  const VideoPlayerScreen({super.key, required this.videoPath});
  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}
class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late final Player player;
  late final VideoController controller;
  bool _isPlayerReady = false;
  BoxFit _currentFit = BoxFit.contain;
  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }
  void _initializePlayer() {
    player = Player();
    if (GetIt.I.isRegistered<Player>()) {
      GetIt.I.unregister<Player>();
    }
    GetIt.I.registerSingleton<Player>(player);
    controller = VideoController(player);
    player.open(Media(widget.videoPath));
    setState(() {
      _isPlayerReady = true;
    });
  }
  @override
  void dispose() {
    if (GetIt.I.isRegistered<Player>()) {
      GetIt.I.unregister<Player>();
    }
    player.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    if (!_isPlayerReady) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final title = widget.videoPath.split('/').last;
    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isFloating = constraints.maxWidth < 350 || constraints.maxHeight < 250;
          return Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 1.0,
                  maxScale: 5.0,
                  panEnabled: true,
                  child: Video(
                    controller: controller,
                    fit: _currentFit,
                    controls: NoVideoControls,
                    subtitleViewConfiguration: const SubtitleViewConfiguration(
                      style: TextStyle(
                        height: 1.4,
                        fontSize: 24.0,
                        letterSpacing: 0.0,
                        wordSpacing: 0.0,
                        color: Colors.white,
                        fontWeight: FontWeight.normal,
                        backgroundColor: Colors.black45,
                      ),
                      textAlign: TextAlign.center,
                      padding: EdgeInsets.all(24.0),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: isFloating
                  ? _buildMiniControls()
                  : CustomPlayerControls(
                      controller: controller,
                      videoTitle: title,
                      onBackPressed: () {
                        SystemChrome.setPreferredOrientations([]);
                        Navigator.pop(context);
                      },
                      onFitChanged: (newFit) {
                        setState(() {
                          _currentFit = newFit;
                        });
                      },
                    ),
              ),
            ],
          );
        },
      ),
    );
  }
  Widget _buildMiniControls() {
    return Container(
      color: Colors.transparent,
      child: Center(
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.black54,
            shape: BoxShape.circle,
          ),
          child: StreamBuilder<bool>(
            stream: player.stream.playing,
            builder: (context, snapshot) {
              final isPlaying = snapshot.data ?? false;
              return IconButton(
                iconSize: 40,
                color: Colors.white,
                icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: player.playOrPause,
              );
            },
          ),
        ),
      ),
    );
  }
}