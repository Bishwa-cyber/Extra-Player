import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:get_it/get_it.dart';
import 'package:media_kit/media_kit.dart';
import 'video_shared_features.dart';
class VideoSettingsSheet extends StatefulWidget {
  final Function(BoxFit)? onFitChanged;
  const VideoSettingsSheet({super.key, this.onFitChanged});
  @override
  State<VideoSettingsSheet> createState() => _VideoSettingsSheetState();
}
class _VideoSettingsSheetState extends State<VideoSettingsSheet> {
  BoxFit _currentFit = BoxFit.contain;
  void _showAudioSheet() {
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      builder: (c) => const SharedAudioTrackList(),
    );
  }
  void _showSubtitleSheet() {
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      builder: (c) => const SharedSubtitleTrackList(),
    );
  }
  void _showPlaylistSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.only(top: 20, bottom: 20),
        decoration: const BoxDecoration(
          color: Color(0xFF1E1E1E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Add to Playlist", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SharedPlaylistList(
              onCreateNew: () {
                Navigator.pop(ctx);
                _showCreatePlaylistDialog(context);
              },
            ),
          ],
        ),
      ),
    );
  }
  void _showCreatePlaylistDialog(BuildContext originalContext) {
    final TextEditingController controller = TextEditingController();
    final box = Hive.box('playlists');
    showModalBottomSheet(
      context: originalContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Color(0xFF1E1E1E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("New Playlist Name", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white54),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                cursorColor: Colors.blueAccent,
                decoration: InputDecoration(
                  hintText: "My Favorites...",
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.05),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.blueAccent)),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    final name = controller.text.trim();
                    if (name.isNotEmpty) {
                      if (box.containsKey(name)) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Playlist already exists!"), backgroundColor: Colors.red));
                      } else {
                        box.put(name, <String>[]);
                        Navigator.pop(context);
                        VideoLogic.addToPlaylist(originalContext, name);
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Create & Add", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
      decoration: const BoxDecoration(
        color: Color(0xCC000000),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(color: Colors.white54, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.count(
              crossAxisCount: 4,
              mainAxisSpacing: 20,
              crossAxisSpacing: 10,
              padding: const EdgeInsets.only(bottom: 20),
              children: [
                _buildGridItem(context, Symbols.music_note, "Audio Track", _showAudioSheet),
                _buildGridItem(context, Symbols.subtitles, "Subtitle", _showSubtitleSheet),
                _buildGridItem(context, Symbols.queue_music, "Playing Queue", () {}),
                _buildGridItem(context, Symbols.aspect_ratio, "Aspect Ratio", () {
                   setState(() {
                     _currentFit = VideoLogic.cycleAspectRatio(_currentFit);
                   });
                   if(widget.onFitChanged != null) widget.onFitChanged!(_currentFit);
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Fit Changed"), duration: Duration(milliseconds: 500)));
                }),
                _buildGridItem(context, Symbols.tune, "Display", () {}),
                _buildGridItem(context, Symbols.bookmark, "Bookmark", () {
                  VideoLogic.bookmarkPosition(context);
                  Navigator.pop(context);
                }),
                _buildGridItem(context, Symbols.content_cut, "Cut", () {}),
                _buildGridItem(context, Symbols.favorite, "Favourite", () {
                   VideoLogic.toggleFavorite(context);
                   Navigator.pop(context);
                }),
                _buildGridItem(context, Symbols.playlist_add, "+Playlist", () => _showPlaylistSelector(context)),
                _buildGridItem(context, Symbols.info, "Information", () {
                  VideoLogic.showFileInfo(context);
                }),
                _buildGridItem(context, Symbols.share, "Share", () {
                  VideoLogic.shareVideo();
                  Navigator.pop(context);
                }),
                _buildGridItem(context, Symbols.language, "Network", () {}),
                _buildGridItem(context, Symbols.lightbulb, "Tutorial", () {}),
                _buildGridItem(context, Symbols.chevron_right, "More", () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildGridItem(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white30),
              color: Colors.transparent,
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 11),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}