import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:media_kit/media_kit.dart';
import 'package:gal/gal.dart';
import 'customplayer_components/video_side_menu.dart';
import '../widgets/video_settings_sheet.dart';
import '../widgets/video_shared_features.dart';
import 'customplayer_components/../video_gesture_controls.dart';
import 'customplayer_components/player_top_bar.dart';
import 'customplayer_components/player_center_controls.dart';
import 'customplayer_components/player_bottom_bar.dart';
import 'customplayer_components/side_menu_contents.dart';
import 'customplayer_components/double_tap_seek_layer.dart';
import 'customplayer_components/../equalizer_sheet.dart';
class CustomPlayerControls extends StatefulWidget {
  final VideoController controller;
  final String videoTitle;
  final VoidCallback onBackPressed;
  final Function(BoxFit) onFitChanged;
  const CustomPlayerControls({
    super.key,
    required this.controller,
    required this.videoTitle,
    required this.onBackPressed,
    required this.onFitChanged,
  });
  @override
  State<CustomPlayerControls> createState() => _CustomPlayerControlsState();
}
class _CustomPlayerControlsState extends State<CustomPlayerControls> {
  Player get player => widget.controller.player;
  bool _isVisible = true;
  bool _isLocked = false;
  Timer? _hideTimer;
  bool _isPlaying = false;
  bool _isLooping = false;
  bool _isBackgroundPlay = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  String? _activeSideMenu;
  String _decoderMode = "HW";
  int _fitIndex = 0;
  final List<BoxFit> _fitModes = [BoxFit.contain, BoxFit.fill, BoxFit.cover, BoxFit.none];
  final List<String> _fitNames = ["Fit", "Stretch", "Crop", "100%"];
  late final StreamSubscription<bool> _playingSub;
  late final StreamSubscription<Duration> _positionSub;
  late final StreamSubscription<Duration> _durationSub;
  @override
  void initState() {
    super.initState();
    _playingSub = player.stream.playing.listen((event) => setState(() => _isPlaying = event));
    _positionSub = player.stream.position.listen((event) => setState(() => _position = event));
    _durationSub = player.stream.duration.listen((event) => setState(() => _duration = event));
    _startHideTimer();
  }
  @override
  void dispose() {
    _hideTimer?.cancel();
    _playingSub.cancel();
    _positionSub.cancel();
    _durationSub.cancel();
    SystemChrome.setPreferredOrientations([]);
    super.dispose();
  }
  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _isVisible && _isPlaying && !_isLocked && _activeSideMenu == null) {
        setState(() => _isVisible = false);
      }
    });
  }
  void _toggleControls() {
    if (_activeSideMenu != null) {
      setState(() => _activeSideMenu = null);
    } else {
      setState(() => _isVisible = !_isVisible);
      if (_isVisible) _startHideTimer();
    }
  }
  void _onUserInteraction() {
    if (!_isVisible) setState(() => _isVisible = true);
    _startHideTimer();
  }
  void _changeSpeed() {
    final current = player.state.rate;
    double newRate = (current == 1.0) ? 1.5 : (current == 1.5) ? 2.0 : (current == 2.0) ? 2.5 : 1.0;
    player.setRate(newRate);
    _showToast("Speed: ${newRate}x");
  }
  void _toggleLoop() {
    setState(() => _isLooping = !_isLooping);
    player.setPlaylistMode(_isLooping ? PlaylistMode.single : PlaylistMode.none);
    _showToast(_isLooping ? "Loop On" : "Loop Off");
  }
  void _toggleBackgroundPlay() {
    setState(() => _isBackgroundPlay = !_isBackgroundPlay);
    _showToast(_isBackgroundPlay ? "Background Play Enabled" : "Background Play Disabled");
  }
  void _cycleFitMode() {
    setState(() => _fitIndex = (_fitIndex + 1) % _fitModes.length);
    widget.onFitChanged(_fitModes[_fitIndex]);
    _showToast("Display: ${_fitNames[_fitIndex]}");
  }
  Future<void> _takeScreenshot() async {
    try {
      final bytes = await player.screenshot();
      if (bytes != null) {
        if (!await Gal.hasAccess()) {
          await Gal.requestAccess();
        }
        await Gal.putImageBytes(
          Uint8List.fromList(bytes),
          name: "screenshot_${DateTime.now().millisecondsSinceEpoch}",
        );
        _showToast("Saved to Gallery");
      } else {
        _showToast("Capture Failed: No Frame");
      }
    } on GalException catch (e) {
      _showToast("Gallery Error: ${e.type.message}");
    } catch (e) {
      _showToast("Error: $e");
    }
  }
  void _rotateScreen() {
    final current = MediaQuery.of(context).orientation;
    if (current == Orientation.portrait) {
      SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
      _showToast("Landscape");
    } else {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      _showToast("Portrait");
    }
  }
  Future<void> _enterPiP() async {
    const platform = MethodChannel('com.example.extra_player/pip');
    try {
      await platform.invokeMethod('enterPiP');
    } catch (e) {
      _showToast("PiP Failed: $e");
    }
  }
  void _showEqualizer() {
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    if (isPortrait) {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (context) => EqualizerSheet(player: player),
      );
    } else {
      setState(() => _activeSideMenu = 'equalizer');
    }
  }
  void _showDecoderDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Select decoder", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ["HW decoder", "HW+ decoder", "SW decoder"].map((mode) {
            String shortMode = mode.split(" ")[0];
            return RadioListTile<String>(
              title: Text(mode, style: const TextStyle(color: Colors.white)),
              value: shortMode,
              groupValue: _decoderMode,
              activeColor: Colors.blueAccent,
              onChanged: (val) {
                setState(() => _decoderMode = val!);
                Navigator.pop(ctx);
                _showToast("Switched to $mode");
              },
            );
          }).toList(),
        ),
      ),
    );
  }
  void _openMoreMenu(BuildContext context) {
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    if (isPortrait) {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (context) => VideoSettingsSheet(onFitChanged: widget.onFitChanged),
      );
    } else {
      setState(() => _activeSideMenu = 'more');
    }
  }
  void _showToast(String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(milliseconds: 600), behavior: SnackBarBehavior.floating),
    );
  }
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isSmallWindow = constraints.maxWidth < 320 || constraints.maxHeight < 250;
        if (isSmallWindow) return _buildMiniOverlay();
        final screenWidth = MediaQuery.of(context).size.width;
        return Stack(
          children: [
            Positioned.fill(
              child: VideoGestureControls(
                player: player,
                screenWidth: screenWidth,
              ),
            ),
            Positioned.fill(
                child: DoubleTapSeekLayer(player: player, onTap: _toggleControls)
            ),
            if (_isVisible) _buildNormalOverlay(),
            if (_isLocked) _buildLockedOverlay(),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              right: _activeSideMenu != null ? 0 : -450,
              top: 0, bottom: 0,
              width: 420,
              child: _activeSideMenu != null ? _buildSideMenuContent() : const SizedBox(),
            ),
          ],
        );
      },
    );
  }
  Widget _buildSideMenuContent() {
    switch (_activeSideMenu) {
      case 'audio':
        return VideoSideMenu(
          title: "Audio Track",
          onClose: () => setState(() => _activeSideMenu = null),
          child: SharedAudioTrackList(onTrackSelected: () => setState(() => _activeSideMenu = null)),
        );
      case 'subtitle':
        return VideoSideMenu(
          title: "Subtitle",
          onClose: () => setState(() => _activeSideMenu = null),
          child: SharedSubtitleTrackList(onTrackSelected: () => setState(() => _activeSideMenu = null)),
        );
      case 'equalizer':
        return VideoSideMenu(
          title: "Equalizer",
          onClose: () => setState(() => _activeSideMenu = null),
          child: EqualizerSheet(player: player),
        );
      case 'more':
        return VideoSideMenu(
          title: "Settings",
          onClose: () => setState(() => _activeSideMenu = null),
          child: LandscapeGridMenu(
            onSwitchMenu: (menu) => setState(() => _activeSideMenu = menu),
            onFitChanged: widget.onFitChanged,
          ),
        );
      default:
        return const SizedBox();
    }
  }
  Widget _buildNormalOverlay() {
    return Container(
      color: Colors.black38,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PlayerTopBar(
              videoTitle: widget.videoTitle,
              decoderMode: _decoderMode,
              playbackRate: player.state.rate,
              onBackPressed: widget.onBackPressed,
              onDecoderPressed: _showDecoderDialog,
              onAudioPressed: () => setState(() => _activeSideMenu = 'audio'),
              onSubtitlePressed: () => setState(() => _activeSideMenu = 'subtitle'),
              onSpeedPressed: () {},
              onScreenshotPressed: () {},
              onMenuPressed: () => _openMoreMenu(context),
            ),
            QuickActionsBar(
              onRotate: _rotateScreen,
              onSpeed: _changeSpeed,
              onPip: _enterPiP,
              onBackground: _toggleBackgroundPlay,
              onEqualizer: _showEqualizer,
              onLoop: _toggleLoop,
              onCapture: _takeScreenshot,
              onCast: () => _showToast("Cast feature coming soon"),
            ),
            const Spacer(),
            PlayerBottomBar(
              position: _position,
              duration: _duration,
              fitIndex: _fitIndex,
              fitNames: _fitNames,
              onSeekStart: _onUserInteraction,
              onSeek: (v) { _onUserInteraction(); player.seek(Duration(seconds: v.toInt())); },
              onLock: () { setState(() { _isLocked = true; _isVisible = true; }); },
              onCycleFit: _cycleFitMode,
              onRotate: () {},
              onPiP: () {},
              isPlaying: _isPlaying,
              onPlayPause: () { player.playOrPause(); _onUserInteraction(); },
              onRewind: () { player.seek(_position - const Duration(seconds: 10)); _onUserInteraction(); },
              onForward: () { player.seek(_position + const Duration(seconds: 10)); _onUserInteraction(); },
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildMiniOverlay() {
    return GestureDetector(
      onTap: () { player.playOrPause(); _onUserInteraction(); },
      behavior: HitTestBehavior.opaque,
      child: Container(
        color: Colors.transparent,
        child: Center(
          child: AnimatedOpacity(
            opacity: _isPlaying ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
              child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 30),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildLockedOverlay() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: FloatingActionButton(
          onPressed: () { setState(() { _isLocked = false; _isVisible = true; }); _startHideTimer(); },
          backgroundColor: Colors.white,
          mini: true,
          child: const Icon(Icons.lock, color: Colors.black),
        ),
      ),
    );
  }
}
class QuickActionsBar extends StatefulWidget {
  final VoidCallback onRotate;
  final VoidCallback onSpeed;
  final VoidCallback onPip;
  final VoidCallback onBackground;
  final VoidCallback onEqualizer;
  final VoidCallback onLoop;
  final VoidCallback onCapture;
  final VoidCallback onCast;
  const QuickActionsBar({
    super.key,
    required this.onRotate,
    required this.onSpeed,
    required this.onPip,
    required this.onBackground,
    required this.onEqualizer,
    required this.onLoop,
    required this.onCapture,
    required this.onCast,
  });
  @override
  State<QuickActionsBar> createState() => _QuickActionsBarState();
}
class _QuickActionsBarState extends State<QuickActionsBar> {
  bool _isExpanded = false;
  void _toggleExpand() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }
  @override
  Widget build(BuildContext context) {
    final allItems = [
      _ActionItem(icon: Icons.camera_alt, label: "Capture", onTap: widget.onCapture),
      _ActionItem(icon: Icons.cast, label: "Cast", onTap: widget.onCast),
      _ActionItem(icon: Icons.screen_rotation, label: "Rotation", onTap: widget.onRotate),
      _ActionItem(icon: Icons.speed, label: "Speed", onTap: widget.onSpeed),
      _ActionItem(icon: Icons.picture_in_picture_alt, label: "PIP", onTap: widget.onPip),
      _ActionItem(icon: Icons.headset, label: "Background", onTap: widget.onBackground),
      _ActionItem(icon: Icons.graphic_eq, label: "Equalizer", onTap: widget.onEqualizer),
      _ActionItem(icon: Icons.repeat, label: "Loop", onTap: widget.onLoop),
    ];
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.zero,
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: _isExpanded
          ? _buildExpandedList(allItems)
          : _buildCollapsedRow(allItems),
    );
  }
  Widget _buildCollapsedRow(List<_ActionItem> items) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildIcon(items[0]),
        const SizedBox(width: 20),
        _buildIcon(items[1]),
        const SizedBox(width: 20),
        IconButton(
          onPressed: _toggleExpand,
          icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
          tooltip: "Show More",
        ),
      ],
    );
  }
  Widget _buildExpandedList(List<_ActionItem> items) {
    return ListView(
      scrollDirection: Axis.horizontal,
      children: [
        IconButton(
          onPressed: _toggleExpand,
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          tooltip: "Show Less",
        ),
        const SizedBox(width: 10),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(right: 24.0),
          child: _buildIcon(item),
        )),
      ],
    );
  }
  Widget _buildIcon(_ActionItem item) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(item.icon, color: Colors.white, size: 24),
          const SizedBox(height: 2),
          Text(
            item.label,
            style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
class _ActionItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  _ActionItem({required this.icon, required this.label, required this.onTap});
}