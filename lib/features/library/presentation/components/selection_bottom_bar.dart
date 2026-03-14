import 'package:flutter/material.dart';
class SelectionBottomBar extends StatelessWidget {
  final VoidCallback onShare;
  final VoidCallback onDelete;
  final VoidCallback onCancel;
  const SelectionBottomBar({
    super.key,
    required this.onShare,
    required this.onDelete,
    required this.onCancel,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: const Icon(Icons.share, size: 30, color: Colors.blueAccent),
            onPressed: onShare,
          ),
          IconButton(
            icon: const Icon(Icons.delete, size: 30, color: Colors.redAccent),
            onPressed: onDelete,
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 30, color: Colors.grey),
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}