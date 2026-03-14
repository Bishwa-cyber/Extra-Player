
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../video_player/presentation/pages/video_player_screen.dart';
import 'favorites_screen.dart';
class PlaylistsScreen extends StatelessWidget {
  final String? videoPathToAdd;
  const PlaylistsScreen({super.key, this.videoPathToAdd});
  void _showCreateSheet(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    final box = Hive.box('playlists');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final secondaryTextColor = isDark ? Colors.white54 : Colors.black54;
    final hintColor = isDark ? Colors.white38 : Colors.black38;
    final inputFillColor = isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.1);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black54 : Colors.black12,
                blurRadius: 20
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Text(
                    "New Playlist",
                    style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold)
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: secondaryTextColor),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                autofocus: true,
                style: TextStyle(color: textColor, fontSize: 16),
                cursorColor: Colors.blueAccent,
                decoration: InputDecoration(
                  hintText: "Give it a name...",
                  hintStyle: TextStyle(color: hintColor),
                  filled: true,
                  fillColor: inputFillColor,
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
                        if (videoPathToAdd != null) {
                           box.put(name, <String>[videoPathToAdd!]);
                           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Created '$name' and added video")));
                           Navigator.pop(context);
                           Navigator.pop(context);
                        } else {
                           box.put(name, <String>[]);
                           Navigator.pop(context);
                        }
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(videoPathToAdd != null ? "Create & Add" : "Create Playlist", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  void _showRenameDialog(BuildContext context, String oldName) {
    final TextEditingController controller = TextEditingController(text: oldName);
    final box = Hive.box('playlists');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: backgroundColor,
        title: Text("Rename Playlist", style: TextStyle(color: textColor)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: TextStyle(color: textColor),
          decoration: const InputDecoration(
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.blueAccent)),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.blueAccent)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel", style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty && newName != oldName) {
                final videos = box.get(oldName);
                box.put(newName, videos);
                box.delete(oldName);
                Navigator.pop(ctx);
              }
            },
            child: const Text("Rename", style: TextStyle(color: Colors.blueAccent)),
          ),
        ],
      ),
    );
  }
  void _addVideoToPlaylist(BuildContext context, String playlistName) {
    if (videoPathToAdd == null) return;
    final box = Hive.box('playlists');
    final rawList = box.get(playlistName) ?? [];
    final List<String> currentVideos = rawList is List ? rawList.map((e) => e.toString()).toList() : [];
    if (currentVideos.contains(videoPathToAdd)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Video already in '$playlistName'")));
    } else {
      currentVideos.add(videoPathToAdd!);
      box.put(playlistName, currentVideos);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Added to '$playlistName'")));
      Navigator.pop(context);
    }
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final popupColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final popupTextColor = isDark ? Colors.white : Colors.black;
    return Scaffold(
      appBar: AppBar(
        title: Text(videoPathToAdd != null ? "Add to Playlist" : "My Playlists", style: const TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box('playlists').listenable(),
        builder: (context, Box box, _) {
          final playlists = box.keys.toList();
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 10),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Material(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _showCreateSheet(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: Theme.of(context).primaryColor, shape: BoxShape.circle),
                            child: const Icon(Icons.add, color: Colors.white),
                          ),
                          const SizedBox(width: 16),
                          Text("Create New Playlist", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).textTheme.bodyLarge?.color)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const Divider(height: 30, thickness: 1, indent: 20, endIndent: 20),
              if (videoPathToAdd == null)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  leading: Container(
                    width: 50, height: 50,
                    decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Symbols.favorite, color: Colors.redAccent),
                  ),
                  title: const Text("Favorites", style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: ValueListenableBuilder(
                    valueListenable: Hive.box('favorites').listenable(),
                    builder: (context, Box favBox, _) => Text("${favBox.length} videos", style: const TextStyle(color: Colors.grey)),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FavoritesScreen())),
                ),
              if (playlists.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(child: Text("No playlists yet", style: TextStyle(color: Colors.grey))),
                ),
              ...playlists.map((playlistName) {
                final rawList = box.get(playlistName) ?? [];
                final List<String> videos = rawList is List ? rawList.map((e) => e.toString()).toList() : [];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  leading: Container(
                    width: 50, height: 50,
                    decoration: BoxDecoration(color: Colors.orange.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Symbols.playlist_play, color: Colors.orange),
                  ),
                  title: Text(playlistName.toString(), style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text("${videos.length} videos", style: const TextStyle(color: Colors.grey)),
                  trailing: videoPathToAdd != null
                    ? null
                    : PopupMenuButton(
                        icon: const Icon(Icons.more_vert, color: Colors.grey),
                        color: popupColor,
                        itemBuilder: (context) => [
                          PopupMenuItem(value: 'rename', child: Row(children: [Icon(Icons.edit, size: 20, color: popupTextColor), const SizedBox(width: 10), Text("Rename", style: TextStyle(color: popupTextColor))])),
                          const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 20, color: Colors.redAccent), SizedBox(width: 10), Text("Delete", style: TextStyle(color: Colors.redAccent))])),
                        ],
                        onSelected: (value) {
                          if (value == 'delete') box.delete(playlistName);
                          if (value == 'rename') _showRenameDialog(context, playlistName.toString());
                        },
                      ),
                  onTap: () {
                    if (videoPathToAdd != null) {
                      _addVideoToPlaylist(context, playlistName.toString());
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PlaylistDetailScreen(
                            playlistName: playlistName.toString(),
                            videoPaths: videos,
                          ),
                        ),
                      );
                    }
                  },
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
class PlaylistDetailScreen extends StatefulWidget {
  final String playlistName;
  final List<String> videoPaths;
  const PlaylistDetailScreen({super.key, required this.playlistName, required this.videoPaths});
  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}
class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  void _removeFromPlaylist(String path) {
    final box = Hive.box('playlists');
    List<dynamic> current = box.get(widget.playlistName) ?? [];
    current.remove(path);
    box.put(widget.playlistName, current);
    setState(() {
      widget.videoPaths.remove(path);
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.playlistName), elevation: 0),
      body: widget.videoPaths.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Symbols.video_library, size: 60, color: Colors.grey),
                  SizedBox(height: 10),
                  Text("No videos added yet", style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemCount: widget.videoPaths.length,
              separatorBuilder: (context, index) => const Divider(height: 1, indent: 86, color: Colors.white10),
              itemBuilder: (context, index) {
                final String path = widget.videoPaths[index];
                final File file = File(path);
                final String filename = path.split('/').last;
                final bool exists = file.existsSync();
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 70, height: 50,
                      color: Colors.grey.shade900,
                      child: const Icon(Icons.play_circle_outline, color: Colors.white70),
                    ),
                  ),
                  title: Text(
                    filename,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: exists ? null : Colors.red,
                      decoration: exists ? null : TextDecoration.lineThrough,
                    )
                  ),
                  subtitle: Text(exists ? "Tap to play" : "File not found", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  trailing: IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent, size: 20),
                    tooltip: "Remove from playlist",
                    onPressed: () => _removeFromPlaylist(path),
                  ),
                  onTap: () {
                    if (exists) {
                      Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute(
                          builder: (context) => VideoPlayerScreen(videoPath: path),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("File no longer exists")));
                    }
                  },
                );
              },
            ),
    );
  }
  String _formatDuration(int seconds) {
    final duration = Duration(seconds: seconds);
    final min = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final sec = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "${duration.inHours > 0 ? '${duration.inHours}:' : ''}$min:$sec";
  }
}