import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../../video_player/presentation/pages/video_player_screen.dart';
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Favorites"),
        elevation: 0,
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box('favorites').listenable(),
        builder: (context, Box box, _) {
          final List<dynamic> favoriteIds = box.keys.toList();
          if (favoriteIds.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 60, color: Colors.grey),
                  SizedBox(height: 20),
                  Text("No Favorites Yet", style: TextStyle(fontSize: 18)),
                ],
              ),
            );
          }
          return FutureBuilder<List<AssetEntity?>>(
            future: _fetchAssetsByIds(favoriteIds),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final videos = snapshot.data!.whereType<AssetEntity>().toList();
              if (videos.isEmpty) {
                return const Center(child: Text("Favorites files not found on device"));
              }
              return ListView.separated(
                itemCount: videos.length,
                separatorBuilder: (context, index) => Divider(color: Colors.grey.shade800, height: 1),
                itemBuilder: (context, index) {
                  final video = videos[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 80, height: 50,
                        child: FutureBuilder<Uint8List?>(
                          future: video.thumbnailDataWithSize(const ThumbnailSize.square(200)),
                          builder: (context, snapshot) {
                            if (snapshot.data != null) {
                              return Image.memory(snapshot.data!, fit: BoxFit.cover);
                            }
                            return Container(color: Colors.grey.shade800);
                          },
                        ),
                      ),
                    ),
                    title: Text(
                      video.title ?? "Unknown",
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite, color: Color.fromARGB(255, 248, 248, 248)),
                      onPressed: () {
                        Hive.box('favorites').delete(video.id);
                      },
                    ),
                    onTap: () async {
                      final file = await video.file;
                      if (file != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => VideoPlayerScreen(videoPath: file.path)),
                        );
                      }
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
  Future<List<AssetEntity?>> _fetchAssetsByIds(List<dynamic> ids) async {
    List<AssetEntity?> assets = [];
    for (var id in ids) {
      final asset = await AssetEntity.fromId(id.toString());
      if (asset != null) assets.add(asset);
    }
    return assets;
  }
}