import 'dart:io';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_video_info/flutter_video_info.dart';
import 'package:share_plus/share_plus.dart';
class SharedAudioTrackList extends StatelessWidget {
  final VoidCallback? onTrackSelected;
  const SharedAudioTrackList({super.key, this.onTrackSelected});
  @override
  Widget build(BuildContext context) {
    final player = GetIt.I<Player>();
    final tracks = player.state.tracks.audio;
    return ListView.builder(
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(),
      itemCount: tracks.length,
      itemBuilder: (context, index) {
        final track = tracks[index];
        final isSelected = player.state.track.audio == track;
        return ListTile(
          leading: Icon(Icons.audiotrack, color: isSelected ? Colors.blue : Colors.white),
          title: Text(
            track.title ?? track.language ?? "Track $index",
            style: TextStyle(color: isSelected ? Colors.blue : Colors.white),
          ),
          subtitle: Text(track.id, style: const TextStyle(color: Colors.grey)),
          trailing: isSelected ? const Icon(Icons.check, color: Colors.blue) : null,
          onTap: () {
            player.setAudioTrack(track);
            if (onTrackSelected != null) onTrackSelected!();
          },
        );
      },
    );
  }
}
class SharedSubtitleTrackList extends StatelessWidget {
  final VoidCallback? onTrackSelected;
  const SharedSubtitleTrackList({super.key, this.onTrackSelected});
  @override
  Widget build(BuildContext context) {
    final player = GetIt.I<Player>();
    final tracks = player.state.tracks.subtitle;
    return ListView.builder(
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(),
      itemCount: tracks.length,
      itemBuilder: (context, index) {
        final track = tracks[index];
        final isSelected = player.state.track.subtitle == track;
        return ListTile(
          leading: Icon(Icons.subtitles, color: isSelected ? Colors.blue : Colors.white),
          title: Text(
            track.title ?? track.language ?? "Subtitle $index",
            style: TextStyle(color: isSelected ? Colors.blue : Colors.white),
          ),
          trailing: isSelected ? const Icon(Icons.check, color: Colors.blue) : null,
          onTap: () {
            player.setSubtitleTrack(track);
            if (onTrackSelected != null) onTrackSelected!();
          },
        );
      },
    );
  }
}
class SharedPlaylistList extends StatelessWidget {
  final VoidCallback onCreateNew;
  const SharedPlaylistList({super.key, required this.onCreateNew});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box('playlists').listenable(),
      builder: (context, Box box, _) {
        final playlists = box.keys.toList();
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.blueAccent.withOpacity(0.2), shape: BoxShape.circle),
                child: const Icon(Icons.add, color: Colors.blueAccent),
              ),
              title: const Text("Create New Playlist", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
              onTap: onCreateNew,
            ),
            const Divider(color: Colors.white24),
            if (playlists.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20.0),
                child: Text("No playlists yet.", style: TextStyle(color: Colors.white54)),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: playlists.length,
                itemBuilder: (context, index) {
                  final name = playlists[index];
                  final List videos = box.get(name, defaultValue: []);
                  return ListTile(
                    leading: const Icon(Icons.playlist_play, color: Colors.white),
                    title: Text(name, style: const TextStyle(color: Colors.white)),
                    subtitle: Text("${videos.length} videos", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    onTap: () {
                      VideoLogic.addToPlaylist(context, name);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
class VideoLogic {
  static Player get player => GetIt.I<Player>();
  static BoxFit cycleAspectRatio(BoxFit current) {
    if (current == BoxFit.contain) return BoxFit.cover;
    if (current == BoxFit.cover) return BoxFit.fill;
    return BoxFit.contain;
  }
  static Future<void> bookmarkPosition(BuildContext context) async {
    final String? path = player.state.playlist.medias.elementAtOrNull(player.state.playlist.index)?.uri;
    if (path == null) return;
    var box = Hive.isBoxOpen('bookmarks') ? Hive.box('bookmarks') : await Hive.openBox('bookmarks');
    await box.put(path, player.state.position.inSeconds);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bookmark Saved"), duration: Duration(milliseconds: 600)),
      );
    }
  }
  static Future<void> toggleFavorite(BuildContext context) async {
    final String? path = player.state.playlist.medias.elementAtOrNull(player.state.playlist.index)?.uri;
    if (path == null) return;
    var box = Hive.isBoxOpen('favorites') ? Hive.box('favorites') : await Hive.openBox('favorites');
    bool isFav = box.get(path, defaultValue: false);
    await box.put(path, !isFav);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isFav ? "Removed from Favorites" : "Added to Favorites")),
      );
    }
  }
  static Future<void> addToPlaylist(BuildContext context, String playlistName) async {
    final String? path = player.state.playlist.medias.elementAtOrNull(player.state.playlist.index)?.uri;
    if (path == null) return;
    final box = Hive.box('playlists');
    List<dynamic> currentVideos = box.get(playlistName, defaultValue: []);
    if (currentVideos.contains(path)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text("Already in '$playlistName'"), backgroundColor: Colors.orange),
        );
      }
      return;
    }
    currentVideos.add(path);
    await box.put(playlistName, currentVideos);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text("Added to '$playlistName'"), backgroundColor: Colors.green),
      );
    }
  }
  static void shareVideo() {
    final String? filePath = player.state.playlist.medias.elementAtOrNull(player.state.playlist.index)?.uri;
    if (filePath != null) {
      Share.shareXFiles([XFile(filePath)]);
    }
  }
  static Future<void> showFileInfo(BuildContext context) async {
    final String? filePath = player.state.playlist.medias.elementAtOrNull(player.state.playlist.index)?.uri;
    String infoText = "Resolution: ${player.state.width} x ${player.state.height}\n";
    if (filePath != null && !filePath.startsWith('http')) {
      final videoInfo = FlutterVideoInfo();
      var info = await videoInfo.getVideoInfo(filePath);
      if (info != null) {
        infoText += "Duration: ${info.duration}ms\n";
        infoText += "Filesize: ${(info.filesize! / (1024 * 1024)).toStringAsFixed(2)} MB\n";
        infoText += "Orientation: ${info.orientation}Â°";
      }
    }
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Video Information"),
          content: Text(infoText),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK"))],
        ),
      );
    }
  }
}