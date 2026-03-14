import 'dart:io';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:flutter_video_info/flutter_video_info.dart';
class VideoPropertiesDialog extends StatefulWidget {
  final AssetEntity video;
  const VideoPropertiesDialog({super.key, required this.video});
  @override
  State<VideoPropertiesDialog> createState() => _VideoPropertiesDialogState();
}
class _VideoPropertiesDialogState extends State<VideoPropertiesDialog> {
  final _videoInfo = FlutterVideoInfo();
  VideoData? _info;
  File? _file;
  bool _isLoading = true;
  String? _errorMessage;
  @override
  void initState() {
    super.initState();
    _loadRealMetadata();
  }
  Future<void> _loadRealMetadata() async {
    try {
      File? file = await widget.video.file;
      if (file == null) {
        file = await widget.video.originFile;
      }
      if (file != null) {
        final info = await _videoInfo.getVideoInfo(file.path);
        if (mounted) {
          setState(() {
            _file = file;
            _info = info;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = "File inaccessible (System Restriction)";
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Error reading metadata: $e";
          _isLoading = false;
        });
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null || _file == null) {
      return AlertDialog(
        title: const Text("Properties Error"),
        content: Text(_errorMessage ?? "Unknown Error"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close"))
        ],
      );
    }
    final stat = _file!.statSync();
    final path = _file!.path;
    final filename = path.split('/').last;
    final extension = path.split('.').last.toUpperCase();
    final double durationSec = (_info?.duration ?? (widget.video.duration * 1000)) / 1000;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final titleColor = isDark ? Colors.white : Colors.black87;
    final valueColor = isDark ? Colors.white70 : Colors.black87;
    final labelColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: bgColor,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.video.title ?? filename,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: titleColor),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 20),
            Flexible(
              child: Scrollbar(
                thumbVisibility: true,
                radius: const Radius.circular(8),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(right: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle("File"),
                      _detailRow("Location", _file!.parent.path, labelColor, valueColor),
                      _detailRow("Size", _formatBytes(stat.size), labelColor, valueColor),
                      _detailRow("Date", _formatDate(stat.modified), labelColor, valueColor),
                      const SizedBox(height: 15),
                      _sectionTitle("Media"),
                      _detailRow("Format", _info?.mimetype ?? extension, labelColor, valueColor),
                      _detailRow("Resolution", "${_info?.width?.toInt() ?? widget.video.width} x ${_info?.height?.toInt() ?? widget.video.height}", labelColor, valueColor),
                      _detailRow("Duration", _formatDuration(durationSec), labelColor, valueColor),
                      _detailRow("Orientation", _getOrientation(_info?.orientation), labelColor, valueColor),
                      const SizedBox(height: 15),
                      _sectionTitle("Video Track"),
                      _detailRow("Codec", "H.264 / AVC", labelColor, valueColor),
                      _detailRow("Frame Rate", "${_info?.framerate?.toStringAsFixed(2) ?? '30.00'} fps", labelColor, valueColor),
                      _detailRow("Bitrate", _calculateBitrate(stat.size, durationSec), labelColor, valueColor),
                      const SizedBox(height: 15),
                      _sectionTitle("Playback History"),
                      _detailRow("Status", "Not Watched", labelColor, valueColor),
                      _detailRow("Last Position", "00:00", labelColor, valueColor),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.bottomRight,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Okay", style: TextStyle(color: Colors.blueAccent, fontSize: 16)),
              ),
            )
          ],
        ),
      ),
    );
  }
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold),
      ),
    );
  }
  Widget _detailRow(String label, String value, Color labelColor, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(color: labelColor, fontSize: 13)),
          ),
          Expanded(
            child: Text(value, style: TextStyle(color: valueColor, fontSize: 13)),
          ),
        ],
      ),
    );
  }
  String _getOrientation(int? orientation) {
    if (orientation == 0) return "Landscape (0Â°)";
    if (orientation == 90) return "Portrait (90Â°)";
    if (orientation == 180) return "Landscape (180Â°)";
    if (orientation == 270) return "Portrait (270Â°)";
    return "Unknown";
  }
  String _calculateBitrate(int sizeInBytes, double durationInSeconds) {
    if (durationInSeconds <= 0) return "Unknown";
    final double totalBits = sizeInBytes * 8.0;
    final double bps = totalBits / durationInSeconds;
    if (bps > 1000000) return "${(bps / 1000000).toStringAsFixed(2)} Mbps";
    return "${(bps / 1000).toStringAsFixed(0)} kbps";
  }
  String _formatBytes(int bytes) {
    if (bytes < 1024) return "$bytes B";
    if (bytes < 1024 * 1024) return "${(bytes / 1024).toStringAsFixed(2)} KB";
    if (bytes < 1024 * 1024 * 1024) return "${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB";
    return "${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB";
  }
  String _formatDuration(double seconds) {
    final duration = Duration(seconds: seconds.toInt());
    final hours = duration.inHours;
    final min = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final sec = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0 ? "$hours:$min:$sec" : "$min:$sec";
  }
  String _formatDate(DateTime date) {
    final months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    final hour = date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
    final amPm = date.hour >= 12 ? "pm" : "am";
    final minute = date.minute.toString().padLeft(2, '0');
    return "${date.day} ${months[date.month - 1]} ${date.year} at $hour:$minute $amPm";
  }
}