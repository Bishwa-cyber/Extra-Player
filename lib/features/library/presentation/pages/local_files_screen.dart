import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:share_plus/share_plus.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../../../core/widgets/inputs/search_app_bar.dart';
import '../components/sort_bottom_sheet.dart';
import 'favorites_screen.dart';
import 'playlists_screen.dart';
import 'video_list_screen.dart';
import '../components/folder_tile.dart';
import '../components/video_tile.dart';
import '../components/selection_bottom_bar.dart';
class LocalFilesScreen extends StatefulWidget {
  const LocalFilesScreen({super.key});
  @override
  State<LocalFilesScreen> createState() => _LocalFilesScreenState();
}
class _LocalFilesScreenState extends State<LocalFilesScreen> {
  List<AssetPathEntity> _allFolders = [];
  List<AssetEntity> _allVideos = [];
  List<AssetPathEntity> _filteredFolders = [];
  List<AssetEntity> _filteredVideos = [];
  bool _isLoading = true;
  bool _hasPermission = false;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  bool _isSelectionMode = false;
  final Set<String> _selectedIds = {};
  SortOption _currentSort = SortOption.dateNewest;
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;
  final String _adUnitId = 'ca-app-pub-7998338933599822/6575400567';
  int _randomAdIndex = 2;
  @override
  void initState() {
    super.initState();
    _fetchMedia();
    _loadAd();
  }
  void _loadAd() {
    _bannerAd = BannerAd(
      adUnitId: _adUnitId,
      request: const AdRequest(),
      size: AdSize.mediumRectangle,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, err) {
          debugPrint('BannerAd failed to load: $err');
          ad.dispose();
        },
      ),
    )..load();
  }
  void _calculateRandomAdPosition() {
    if (_filteredFolders.length <= 1) return;
    final random = Random();
    int maxIndex = _filteredFolders.length;
    if (maxIndex > 7) maxIndex = 7;
    int newIndex = random.nextInt(maxIndex) + 1;
    setState(() {
      _randomAdIndex = newIndex;
    });
  }
  @override
  void dispose() {
    _bannerAd?.dispose();
    _searchController.dispose();
    super.dispose();
  }
  Future<void> _fetchMedia() async {
    final PermissionState ps = await PhotoManager.requestPermissionExtend();
    if (ps.isAuth) {
      final List<AssetPathEntity> folders = await PhotoManager.getAssetPathList(type: RequestType.video);
      List<AssetEntity> allVideos = [];
      if (folders.isNotEmpty) {
        allVideos = await folders.first.getAssetListRange(start: 0, end: 5000);
      }
      if (mounted) {
        setState(() {
          _allFolders = folders;
          _allVideos = allVideos;
          _filteredFolders = folders;
          _filteredVideos = [];
          _hasPermission = true;
          _isLoading = false;
        });
        _applySort();
        _calculateRandomAdPosition();
      }
    } else {
      if (mounted) {
        setState(() {
          _hasPermission = false;
          _isLoading = false;
        });
      }
      PhotoManager.openSetting();
    }
  }
  void _applySort() {
    setState(() {
      switch (_currentSort) {
        case SortOption.nameAZ:
          _filteredFolders.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
          _filteredVideos.sort((a, b) => (a.title ?? "").toLowerCase().compareTo((b.title ?? "").toLowerCase()));
          break;
        case SortOption.nameZA:
          _filteredFolders.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
          _filteredVideos.sort((a, b) => (b.title ?? "").toLowerCase().compareTo((a.title ?? "").toLowerCase()));
          break;
        case SortOption.dateNewest:
          _filteredVideos.sort((a, b) => b.createDateTime.compareTo(a.createDateTime));
          break;
        case SortOption.dateOldest:
          _filteredVideos.sort((a, b) => a.createDateTime.compareTo(b.createDateTime));
          break;
        case SortOption.sizeLargest:
          _filteredVideos.sort((a, b) => b.duration.compareTo(a.duration));
          break;
        case SortOption.sizeSmallest:
          _filteredVideos.sort((a, b) => a.duration.compareTo(b.duration));
          break;
      }
    });
  }
  void _runFilter(String enteredKeyword) {
    if (enteredKeyword.isEmpty) {
      setState(() {
        _filteredFolders = _allFolders;
        _filteredVideos = [];
      });
      _applySort();
      _calculateRandomAdPosition();
    } else {
      setState(() {
        _filteredFolders = _allFolders
            .where((folder) => folder.name.toLowerCase().contains(enteredKeyword.toLowerCase()))
            .toList();
        _filteredVideos = _allVideos
            .where((video) => (video.title ?? "").toLowerCase().contains(enteredKeyword.toLowerCase()))
            .toList();
        _applySort();
        _calculateRandomAdPosition();
      });
    }
  }
  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      _selectedIds.clear();
    });
  }
  void _toggleItemSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _isSelectionMode = false;
      } else {
        _selectedIds.add(id);
        _isSelectionMode = true;
      }
    });
  }
  void _selectAll() {
    setState(() {
      _isSelectionMode = true;
      _selectedIds.addAll(_filteredVideos.map((e) => e.id));
      if (_filteredVideos.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No files to select")));
      }
    });
  }
  Future<void> _shareSelected() async {
    List<XFile> filesToShare = [];
    for (var id in _selectedIds) {
      final asset = _allVideos.firstWhere((e) => e.id == id, orElse: () => _allVideos.first);
      final file = await asset.file;
      if (file != null) filesToShare.add(XFile(file.path));
    }
    if (filesToShare.isNotEmpty) {
      await Share.shareXFiles(filesToShare, text: "Sharing ${filesToShare.length} videos");
      _toggleSelectionMode();
    }
  }
  Future<void> _deleteSelected() async {
    final List<String> idsToDelete = _selectedIds.toList();
    try {
      final List<String> result = await PhotoManager.editor.deleteWithIds(idsToDelete);
      if (result.isNotEmpty) {
        setState(() {
          _allVideos.removeWhere((e) => idsToDelete.contains(e.id));
          _filteredVideos.removeWhere((e) => idsToDelete.contains(e.id));
          _selectedIds.clear();
          _isSelectionMode = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Deleted ${idsToDelete.length} items")));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Delete failed or cancelled")));
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (!_hasPermission && !_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text("Folders")),
        body: Center(
          child: TextButton(onPressed: _fetchMedia, child: const Text("Allow Access")),
        ),
      );
    }
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: SearchAppBar(
        title: _isSelectionMode ? "${_selectedIds.length} Selected" : "Folders",
        isSearching: _isSearching,
        searchController: _searchController,
        onFavoriteTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FavoritesScreen())),
        onPlaylistTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PlaylistsScreen())),
        onSortTap: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            builder: (context) => SortBottomSheet(
              currentSort: _currentSort,
              onSelectAll: _selectAll,
              onSortSelected: (option) {
                setState(() => _currentSort = option);
                _applySort();
              },
            ),
          );
        },
        onSearchToggle: () {
          setState(() {
            _isSearching = !_isSearching;
            if (!_isSearching) {
              _filteredFolders = _allFolders;
              _filteredVideos = [];
              _isSelectionMode = false;
              _selectedIds.clear();
            }
          });
        },
        onChanged: _runFilter,
      ),
      bottomNavigationBar: _isSelectionMode
          ? SelectionBottomBar(
              onShare: _shareSelected,
              onDelete: _deleteSelected,
              onCancel: _toggleSelectionMode,
            )
          : null,
      body: SafeArea(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (_filteredFolders.isNotEmpty)
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    bool showAd = _isAdLoaded && _filteredFolders.length >= _randomAdIndex;
                    if (showAd) {
                      if (index == _randomAdIndex) {
                        return Container(
                          alignment: Alignment.center,
                          width: _bannerAd!.size.width.toDouble(),
                          height: _bannerAd!.size.height.toDouble(),
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          child: AdWidget(ad: _bannerAd!),
                        );
                      } else if (index > _randomAdIndex) {
                        final folder = _filteredFolders[index - 1];
                        return FolderTile(
                          folder: folder,
                          onTap: () {
                            if (_isSelectionMode) return;
                            Navigator.push(context, MaterialPageRoute(builder: (context) => VideoListScreen(folder: folder)));
                          },
                        );
                      }
                    }
                    final folder = _filteredFolders[index];
                    return FolderTile(
                      folder: folder,
                      onTap: () {
                        if (_isSelectionMode) return;
                        Navigator.push(context, MaterialPageRoute(builder: (context) => VideoListScreen(folder: folder)));
                      },
                    );
                  },
                  childCount: _filteredFolders.length + (_isAdLoaded && _filteredFolders.length >= _randomAdIndex ? 1 : 0),
                ),
              ),
            if (_filteredVideos.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                  child: Text(
                    "Found Files",
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            if (_filteredVideos.isNotEmpty)
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final video = _filteredVideos[index];
                    final isSelected = _selectedIds.contains(video.id);
                    return VideoTile(
                      video: video,
                      isSelectionMode: _isSelectionMode,
                      isSelected: isSelected,
                      onSelectionChanged: (val) => _toggleItemSelection(video.id),
                      onLongPress: () => _toggleItemSelection(video.id),
                      onTap: () async {
                        if (_isSelectionMode) {
                          _toggleItemSelection(video.id);
                        } else {
                          final file = await video.file;
                          if (file != null) GoRouter.of(context).push('/player', extra: file.path);
                        }
                      },
                    );
                  },
                  childCount: _filteredVideos.length,
                ),
              ),
            if (_isSearching && _filteredFolders.isEmpty && _filteredVideos.isEmpty)
              const SliverFillRemaining(child: Center(child: Text("No items found")))
          ],
        ),
      ),
    );
  }
}