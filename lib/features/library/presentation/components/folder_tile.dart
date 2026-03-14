import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
class FolderTile extends StatelessWidget {
  final AssetPathEntity folder;
  final VoidCallback onTap;
  const FolderTile({
    super.key,
    required this.folder,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: SizedBox(
            width: 50,
            height: 50,
            child: Icon(
              Icons.folder,
              color: Theme.of(context).primaryColor,
              size: 55,
            ),
          ),
          title: Text(
            folder.name,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: FutureBuilder<int>(
            future: folder.assetCountAsync,
            builder: (context, snapshot) => Text(
              "${snapshot.data ?? 0} videos",
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade400 : Colors.grey.shade600,
                fontSize: 11
              ),
            ),
          ),
          onTap: onTap,
        ),
      ],
    );
  }
}