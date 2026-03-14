import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/main_wrapper.dart';
import '../../../features/library/presentation/pages/local_files_screen.dart';
import '../../../features/video_player/presentation/pages/video_player_screen.dart';
import '../../../features/video_player/presentation/pages/home_screen.dart';
import '../../../features/search/presentation/search_screen.dart';
import '../../../features/download/presentation/pages/downloads_screen.dart';
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/local',
  errorBuilder: (context, state) {
    final String path = state.uri.toString();
    if (path.startsWith('content:
      return VideoPlayerScreen(videoPath: path);
    }
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Text(
          "Page Not Found\n\n$path",
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  },
  routes: [
    GoRoute(
      path: '/player',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final String videoPath = state.extra as String;
        return VideoPlayerScreen(videoPath: videoPath);
      },
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainWrapper(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          navigatorKey: _shellNavigatorKey,
          routes: [
            GoRoute(
              path: '/local',
              name: 'local',
              builder: (context, state) => const LocalFilesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              name: 'home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/search',
              name: 'search',
              builder: (context, state) => const SearchScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/downloads',
              name: 'downloads',
              builder: (context, state) => const DownloadsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);