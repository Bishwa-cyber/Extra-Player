import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
class SearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool isSearching;
  final ValueChanged<String> onChanged;
  final VoidCallback onSearchToggle;
  final TextEditingController searchController;
  final VoidCallback onFavoriteTap;
  final VoidCallback onPlaylistTap;
  final VoidCallback onSortTap;
  const SearchAppBar({
    super.key,
    required this.title,
    required this.isSearching,
    required this.onChanged,
    required this.onSearchToggle,
    required this.searchController,
    required this.onFavoriteTap,
    required this.onPlaylistTap,
    required this.onSortTap,
  });
  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      leading: isSearching
          ? IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                searchController.clear();
                onChanged('');
                onSearchToggle();
              },
            )
          : null,
      title: isSearching
          ? TextField(
              controller: searchController,
              autofocus: true,
              onChanged: onChanged,
              style: const TextStyle(fontSize: 18),
              decoration: const InputDecoration(
                hintText: "Search media files",
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.grey),
              ),
            )
          : Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
            ),
      actions: [
        if (!isSearching) ...[
          IconButton(
            icon: const Icon(Icons.sort, size: 28),
            onPressed: onSortTap,
            tooltip: "Sort & Select",
          ),
          IconButton(
            icon: const Icon(Symbols.playlist_play_rounded, size: 28),
            onPressed: onPlaylistTap,
            tooltip: "My Playlists",
          ),
          IconButton(
            icon: const Icon(Symbols.favorite, color: Colors.redAccent),
            onPressed: onFavoriteTap,
            tooltip: "Favorites",
          ),
          IconButton(
            icon: const Icon(Icons.search, size: 28),
            onPressed: onSearchToggle,
          ),
        ]
      ],
    );
  }
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}