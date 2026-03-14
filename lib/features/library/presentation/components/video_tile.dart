import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:intl/intl.dart';
class VideoTile extends StatelessWidget {
  final AssetEntity video;
  final bool isSelectionMode;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback? onMoreOptions;
  final ValueChanged<bool?>? onSelectionChanged;
  const VideoTile({
    super.key,
    required this.video,
    required this.onTap,
    required this.onLongPress,
    this.isSelectionMode = false,
    this.isSelected = false,
    this.onSelectionChanged,
    this.onMoreOptions,
  });
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : Colors.black87;
    final subtitleColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final placeholderColor = isDark ? Colors.grey.shade800 : Colors.grey.shade300;
    final iconColor = isDark ? Colors.grey : Colors.grey.shade700;
    return InkWell(
      onTap: isSelectionMode ? () => onSelectionChanged?.call(!isSelected) : onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isSelectionMode)
              Padding(
                padding: const EdgeInsets.only(right: 12, top: 20),
                child: Checkbox(
                  value: isSelected,
                  activeColor: Theme.of(context).primaryColor,
                  onChanged: onSelectionChanged,
                ),
              ),
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 130,
                    height: 75,
                    child: FutureBuilder<Uint8List?>(
                      future: video.thumbnailDataWithSize(const ThumbnailSize(300, 200)),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done &&
                            snapshot.data != null &&
                            snapshot.data!.isNotEmpty) {
                          return Image.memory(
                            snapshot.data!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(color: placeholderColor);
                            },
                          );
                        }
                        return Container(color: placeholderColor);
                      },
                    ),
                  ),
                ),
                Positioned(
                  bottom: 5,
                  right: 5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _formatDuration(video.duration),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    video.title ?? "Unknown Video",
                    style: TextStyle(
                      color: titleColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  FutureBuilder<File?>(
                    future: video.file,
                    builder: (context, snapshot) {
                      String sizeText = "";
                      if (snapshot.hasData && snapshot.data != null) {
                        try {
                          final file = snapshot.data!;
                          if (file.existsSync()) {
                            sizeText = _formatBytes(file.lengthSync());
                          }
                        } catch (e) {
                          sizeText = "";
                        }
                      }
                      final dateText = _formatDate(video.createDateTime);
                      final fullSubtitle = sizeText.isNotEmpty
                          ? "$sizeText â€¢ $dateText"
                          : dateText;
                      return Text(
                        fullSubtitle,
                        style: TextStyle(color: subtitleColor, fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      );
                    },
                  ),
                ],
              ),
            ),
            if (!isSelectionMode && onMoreOptions != null)
              IconButton(
                icon: Icon(Icons.more_vert, color: iconColor),
                onPressed: onMoreOptions,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
          ],
        ),
      ),
    );
  }
  String _formatDuration(int seconds) {
    final duration = Duration(seconds: seconds);
    final hours = duration.inHours;
    final min = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final sec = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0 ? "$hours:$min:$sec" : "$min:$sec";
  }
  String _formatBytes(int bytes) {
    if (bytes < 1024) return "$bytes B";
    if (bytes < 1024 * 1024) return "${(bytes / 1024).toStringAsFixed(1)} KB";
    if (bytes < 1024 * 1024 * 1024) return "${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB";
    return "${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB";
  }
  String _formatDate(DateTime date) {
    try {
      return DateFormat('dd-MM-yyyy').format(date);
    } catch (e) {
      return "";
    }
  }
}