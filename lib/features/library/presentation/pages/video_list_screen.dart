import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';
import 'dart:typed_data';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../../../core/widgets/inputs/search_app_bar.dart';
import '../components/video_more_options_sheet.dart';
import '../components/sort_bottom_sheet.dart';
import 'favorites_screen.dart';
import 'playlists_screen.dart';
import '../components/video_tile.dart';
class VideoListScreen extends StatefulWidget {
  final AssetPathEntity folder;
  const VideoListScreen({super.key, required this.folder});
  @override
  State<VideoListScreen> createState() => _VideoListScreenState();
}
class _VideoListScreenState extends State<VideoListScreen> {
  List<AssetEntity> _allVideos = [];
  List<AssetEntity> _filteredVideos = [];
  bool _isLoading = true;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  SortOption _currentSort = SortOption.dateNewest;
  final List<BannerAd> _bannerAds = [];
  List<int> _adPositions = [];
  bool _areAdsLoaded = false;
  final String _adUnitId = 'ca-app-pub-7998338933599822/9341450115';
  @override
  void initState() {
    super.initState();
    _registerTestDevice();
    _loadVideos();
  }
  void _registerTestDevice() {
    MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(testDeviceIds: ['469DE6893C0EE18C85EDDC6B565802FC']),
    );
  }
  int _calculateAdCount(int videoCount) {
    if (videoCount <= 1) return 1;
    if (videoCount <= 30) return 1;
    if (videoCount <= 50) return 2;
    if (videoCount <= 80) return 3;
    return 4;
  }
  void _initializeAds() {
    for (var ad in _bannerAds) {
      ad.dispose();
    }
    _bannerAds.clear();
    _adPositions.clear();
    int videoCount = _filteredVideos.length;
    int numAds = _calculateAdCount(videoCount);
    if (numAds == 0) {
      setState(() => _areAdsLoaded = false);
      return;
    }
    int chunkSize = (videoCount / numAds).floor();
    final random = Random();
    for (int i = 0; i < numAds; i++) {
      int start = i * chunkSize;
      int offsetMax = chunkSize - 1;
      if (offsetMax < 1) offsetMax = 1;
      int randomOffset = random.nextInt(offsetMax) + 1;
      int videoIndex = start + randomOffset;
      _adPositions.add(videoIndex + i);
      BannerAd ad = BannerAd(
        adUnitId: _adUnitId,
        request: const AdRequest(),
        size: AdSize.mediumRectangle,
        listener: BannerAdListener(
        onAdFailedToLoad: (ad, err) {
        debugPrint('Ad failed to load: $err');
        ad.dispose();
    if (mounted) {
      setState(() {
        _bannerAds.remove(ad);
      });
    }
  },
),
      );
      ad.load();
      _bannerAds.add(ad);
    }
    setState(() {
      _areAdsLoaded = true;
    });
  }
  @override
  void dispose() {
    for (var ad in _bannerAds) {
      ad.dispose();
    }
    _searchController.dispose();
    super.dispose();
  }
  Future<void> _loadVideos() async {
    final list = await widget.folder.getAssetListRange(start: 0, end: 5000);
    if (mounted) {
      setState(() {
        _allVideos = list;
        _filteredVideos = list;
        _isLoading = false;
      });
      _applySort();
      _initializeAds();
    }
  }
  void _applySort() {
    setState(() {
      switch (_currentSort) {
        case SortOption.nameAZ:
          _filteredVideos.sort((a, b) => (a.title ?? "").toLowerCase().compareTo((b.title ?? "").toLowerCase()));
          break;
        case SortOption.nameZA:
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
  void _runFilter(String keyword) {
    if (keyword.isEmpty) {
      setState(() => _filteredVideos = _allVideos);
    } else {
      setState(() {
        _filteredVideos = _allVideos
            .where((video) => (video.title ?? "").toLowerCase().contains(keyword.toLowerCase()))
            .toList();
      });
    }
    _applySort();
    _initializeAds();
  }
  @override
  Widget build(BuildContext context) {
    final hintColor = Theme.of(context).hintColor;
    return Scaffold(
      appBar: SearchAppBar(
        title: widget.folder.name,
        isSearching: _isSearching,
        searchController: _searchController,
        onFavoriteTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FavoritesScreen())),
        onPlaylistTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PlaylistsScreen())),
        onSearchToggle: () {
          setState(() {
            _isSearching = !_isSearching;
            if (!_isSearching) {
              _filteredVideos = _allVideos;
              _searchController.clear();
              _applySort();
              _initializeAds();
            }
          });
        },
        onSortTap: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            builder: (context) => SortBottomSheet(
              currentSort: _currentSort,
              onSelectAll: () {},
              onSortSelected: (option) {
                setState(() => _currentSort = option);
                _applySort();
              },
            ),
          );
        },
        onChanged: _runFilter,
      ),
      body: SafeArea(
        child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filteredVideos.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.videocam_off_outlined, size: 64, color: hintColor),
                    const SizedBox(height: 16),
                    Text(
                      "No videos found",
                      style: TextStyle(
                        color: hintColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _filteredVideos.length + _bannerAds.length,
                itemBuilder: (context, index) {
                  if (_adPositions.contains(index)) {
                    int adListIndex = _adPositions.indexOf(index);
                    if (adListIndex < _bannerAds.length) {
                      return Container(
                        alignment: Alignment.center,
                        width: _bannerAds[adListIndex].size.width.toDouble(),
                        height: _bannerAds[adListIndex].size.height.toDouble(),
                        margin: const EdgeInsets.symmetric(vertical: 12),
                        child: AdWidget(ad: _bannerAds[adListIndex]),
                      );
                    }
                  }
                  int adsBeforeThisIndex = _adPositions.where((pos) => pos < index).length;
                  int realVideoIndex = index - adsBeforeThisIndex;
                  if (realVideoIndex >= 0 && realVideoIndex < _filteredVideos.length) {
                    final video = _filteredVideos[realVideoIndex];
                    return _buildVideoTile(video);
                  }
                  return const SizedBox();
                },
              ),
      ),
    );
  }
  Widget _buildVideoTile(AssetEntity video) {
    return VideoTile(
      video: video,
      onTap: () async {
        final file = await video.file;
        if (file != null) {
          GoRouter.of(context).push('/player', extra: file.path);
        }
      },
      onLongPress: () {},
      onMoreOptions: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (context) => DraggableScrollableSheet(
            initialChildSize: 0.6,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            builder: (_, controller) => VideoMoreOptionsSheet(
              video: video,
              onDelete: () {
                setState(() {
                  _allVideos.removeWhere((e) => e.id == video.id);
                  _filteredVideos.removeWhere((e) => e.id == video.id);
                  _initializeAds();
                });
              },
              onRename: () {
                _loadVideos();
              },
            ),
          ),
        );
      },
    );
  }
}