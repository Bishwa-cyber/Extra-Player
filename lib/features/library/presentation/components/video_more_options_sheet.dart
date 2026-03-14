import 'dart:io';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:share_plus/share_plus.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'video_properties_dialog.dart';
class VideoMoreOptionsSheet extends StatefulWidget {
  final AssetEntity video;
  final VoidCallback onDelete;
  final VoidCallback onRename;
  const VideoMoreOptionsSheet({
    super.key,
    required this.video,
    required this.onDelete,
    required this.onRename,
  });
  @override
  State<VideoMoreOptionsSheet> createState() => _VideoMoreOptionsSheetState();
}
class _VideoMoreOptionsSheetState extends State<VideoMoreOptionsSheet> {
  bool _isLoading = false;
  Future<void> _shareVideo(BuildContext context) async {
    setState(() => _isLoading = true);
    try {
      final File? file = await widget.video.file;
      if (!mounted) return;
      Navigator.pop(context);
      if (file != null) {
        await Share.shareXFiles(
          [XFile(file.path)],
          text: "Check out this video: ${widget.video.title}",
        );
      }
    } catch (e) {
      debugPrint("Share Error: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }
  Future<bool> _performSystemRename(String newName) async {
    try {
      final File? originalFile = await widget.video.file;
      if (originalFile == null) return false;
      final AssetEntity? newAsset = await PhotoManager.editor.saveVideo(
        originalFile,
        title: newName,
      );
      if (newAsset != null) {
        final List<String> result = await PhotoManager.editor.deleteWithIds([widget.video.id]);
        return result.isNotEmpty;
      }
      return false;
    } catch (e) {
      debugPrint("Rename Error: $e");
      return false;
    }
  }
  void _showRenameDialog(BuildContext context) {
    Navigator.pop(context);
    final TextEditingController controller = TextEditingController(text: widget.video.title);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Rename Video", style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Enter new name",
            hintStyle: TextStyle(color: Colors.grey),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.blueAccent)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty && newName != widget.video.title) {
                bool success = await _performSystemRename(newName);
                if (context.mounted) {
                  Navigator.pop(context);
                  if (success) {
                    widget.onRename();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Renamed to $newName"), backgroundColor: Colors.green),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Rename failed (System Restriction)"), backgroundColor: Colors.red),
                    );
                  }
                }
              }
            },
            child: const Text("Rename", style: TextStyle(color: Colors.blueAccent)),
          ),
        ],
      ),
    );
  }
  Future<void> _toggleFavourite(BuildContext context) async {
    Navigator.pop(context);
    final box = Hive.box('favorites');
    final String videoId = widget.video.id;
    bool isCurrentlyFavorite = box.containsKey(videoId);
    if (isCurrentlyFavorite) {
      await box.delete(videoId);
    } else {
      await box.put(videoId, true);
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isCurrentlyFavorite ? "Removed from Favourites" : "Added to Favourites"),
          backgroundColor: isCurrentlyFavorite ? Colors.grey : Colors.redAccent,
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }
  Future<void> _addVideoToPlaylist(String playlistName, BuildContext sheetContext) async {
    final box = Hive.box('playlists');
    List<dynamic> currentVideos = box.get(playlistName) ?? [];
    if (!currentVideos.contains(widget.video.id)) {
      currentVideos.add(widget.video.id);
      await box.put(playlistName, currentVideos);
      if (mounted) {
        Navigator.pop(sheetContext);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Added to $playlistName"), backgroundColor: Colors.green),
        );
      }
    } else {
      if (mounted) {
        Navigator.pop(sheetContext);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Already in $playlistName"), backgroundColor: Colors.orange),
        );
      }
    }
  }
  void _createNewPlaylist(BuildContext sheetContext) {
    final TextEditingController nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("New Playlist", style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: nameController,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Playlist Name",
            hintStyle: TextStyle(color: Colors.grey),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.blueAccent)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                _addVideoToPlaylist(nameController.text, sheetContext);
                Navigator.pop(context);
              }
            },
            child: const Text("Create & Add", style: TextStyle(color: Colors.blueAccent)),
          ),
        ],
      ),
    );
  }
  void _showPlaylistSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => Container(
        height: MediaQuery.of(context).size.height * 0.5,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            const Text("Add to Playlist", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.blueAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.add, color: Colors.blueAccent),
              ),
              title: const Text("New Playlist"),
              onTap: () => _createNewPlaylist(sheetContext),
            ),
            const Divider(),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: Hive.box('playlists').listenable(),
                builder: (context, Box box, _) {
                  final playlists = box.keys.toList();
                  if (playlists.isEmpty) {
                    return const Center(child: Text("No playlists yet", style: TextStyle(color: Colors.grey)));
                  }
                  return ListView.builder(
                    itemCount: playlists.length,
                    itemBuilder: (context, index) {
                      final String playlistName = playlists[index];
                      final List videos = box.get(playlistName) ?? [];
                      return ListTile(
                        leading: const Icon(Icons.playlist_play),
                        title: Text(playlistName),
                        subtitle: Text("${videos.length} videos"),
                        onTap: () => _addVideoToPlaylist(playlistName, sheetContext),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
  Future<void> _performDelete(BuildContext context) async {
    Navigator.pop(context);
    try {
      final List<String> result = await PhotoManager.editor.deleteWithIds(
        [widget.video.id],
      );
      if (result.isNotEmpty) {
        widget.onDelete();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Video moved to trash"), backgroundColor: Colors.redAccent),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error deleting video: $e")));
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Stack(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  widget.video.title ?? "Unknown Video",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  children: [
                    _buildOption(
                      context,
                      Hive.box('favorites').containsKey(widget.video.id) ? Icons.favorite : Icons.favorite_border,
                      Hive.box('favorites').containsKey(widget.video.id) ? "Unfavourite" : "Favourite",
                      () => _toggleFavourite(context),
                      color: Hive.box('favorites').containsKey(widget.video.id) ? Colors.red : null,
                    ),
                    _buildOption(context, Symbols.playlist_add, "Add To Playlist", () => _showPlaylistSelector(context)),
                    _buildOption(context, Symbols.share, "Share", () => _shareVideo(context)),
                    _buildOption(context, Symbols.info, "Properties", () {
                      Navigator.pop(context);
                      showDialog(
                        context: context,
                        builder: (context) => VideoPropertiesDialog(video: widget.video),
                      );
                    }),
                    _buildOption(context, Symbols.edit, "Rename", () => _showRenameDialog(context)),
                    _buildOption(
                      context,
                      Symbols.delete,
                      "Delete",
                      () => _performDelete(context),
                      isDestructive: true
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.5),
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
  Widget _buildOption(BuildContext context, IconData icon, String label, VoidCallback onTap, {bool isDestructive = false, Color? color}) {
    return IgnorePointer(
      ignoring: _isLoading,
      child: ListTile(
        leading: Icon(icon, color: color ?? (isDestructive ? Colors.red : null)),
        title: Text(label, style: TextStyle(color: isDestructive ? Colors.red : null)),
        onTap: onTap,
      ),
    );
  }
}