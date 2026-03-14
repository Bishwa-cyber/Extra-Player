import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../video_shared_features.dart';
class LandscapeGridMenu extends StatefulWidget {
  final Function(String)? onSwitchMenu;
  final Function(BoxFit)? onFitChanged;
  const LandscapeGridMenu({super.key, this.onSwitchMenu, this.onFitChanged});
  @override
  State<LandscapeGridMenu> createState() => _LandscapeGridMenuState();
}
class _LandscapeGridMenuState extends State<LandscapeGridMenu> {
  BoxFit _currentFit = BoxFit.contain;
  void _showCreatePlaylistSheet(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    final box = Hive.box('playlists');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Color(0xFF1E1E1E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 20)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("New Playlist", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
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
                  hintText: "Give it a name...",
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
                        box.put(name, []);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Playlist '$name' created")));
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Create Playlist", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
    return Column(
      children: [
        Expanded(
          child: GridView.count(
            crossAxisCount: 4,
            mainAxisSpacing: 25,
            crossAxisSpacing: 10,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            children: [
              _buildGridItem(context, Symbols.music_note, "Audio Track", () {
                if(widget.onSwitchMenu != null) widget.onSwitchMenu!('audio');
              }),
              _buildGridItem(context, Symbols.subtitles, "Subtitle", () {
                if(widget.onSwitchMenu != null) widget.onSwitchMenu!('subtitle');
              }),
              _buildGridItem(context, Symbols.queue_music, "Playing Queue", () {}),
              _buildGridItem(context, Symbols.aspect_ratio, "Aspect Ratio", () {
                 setState(() => _currentFit = VideoLogic.cycleAspectRatio(_currentFit));
                 if(widget.onFitChanged != null) widget.onFitChanged!(_currentFit);
              }),
              _buildGridItem(context, Symbols.tune, "Display", () {}),
              _buildGridItem(context, Symbols.bookmark, "Bookmark", () {
                 VideoLogic.bookmarkPosition(context);
              }),
              _buildGridItem(context, Symbols.content_cut, "Cut", () {}),
              _buildGridItem(context, Symbols.favorite, "Favourite", () {
                 VideoLogic.toggleFavorite(context);
              }),
              _buildGridItem(context, Symbols.playlist_add, "+Playlist", () => _showCreatePlaylistSheet(context)),
              _buildGridItem(context, Symbols.info, "Information", () {
                 VideoLogic.showFileInfo(context);
              }),
              _buildGridItem(context, Symbols.share, "Share", () {
                 VideoLogic.shareVideo();
              }),
              _buildGridItem(context, Symbols.language, "Network", () {}),
              _buildGridItem(context, Symbols.lightbulb, "Tutorial", () {}),
              _buildGridItem(context, Symbols.chevron_right, "More", () {}),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildSwitchItem(String title, bool value) {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(title, style: const TextStyle(color: Colors.white, fontSize: 15)), SizedBox(height: 24, width: 40, child: Switch(value: value, activeColor: Colors.blueAccent, activeTrackColor: Colors.blueAccent.withOpacity(0.4), inactiveThumbColor: Colors.grey, inactiveTrackColor: Colors.white24, onChanged: (v) {}))]));
  }
  Widget _buildGridItem(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white38, width: 1.5), color: Colors.transparent),
            child: Icon(icon, color: Colors.white, size: 22)
          ),
          const SizedBox(height: 6),
          Flexible(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 10, height: 1.0, fontWeight: FontWeight.w400), maxLines: 2, overflow: TextOverflow.ellipsis)),
        ]
      ),
    );
  }
}