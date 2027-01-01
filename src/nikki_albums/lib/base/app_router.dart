
import "app_state.dart";
import "package:nikki_albums/modules/frame/presentation/header/header_windows.dart";
import "package:nikki_albums/modules/frame/presentation/nav/nav_desktop.dart";
import "package:nikki_albums/modules/game/presentation/game_selector.dart";
import "package:nikki_albums/modules/media_library/presentation/media_viewer.dart";
import "package:nikki_albums/ui/album_manager/album.dart";
import "package:nikki_albums/ui/plugin.dart";
import "package:nikki_albums/ui/bootstrap.dart";
import "package:nikki_albums/ui/home.dart";
import "package:nikki_albums/ui/setting.dart";
import "package:nikki_albums/ui/debug/debug.dart";
import "package:nikki_albums/gen/rust/config/game.dart";

import "package:flutter/widgets.dart";

import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:forui/forui.dart";
import "package:go_router/go_router.dart";


abstract final class AppRoutes{
  static const String bootstrap = "/bootstrap";
  static const String bootstrapName = "bootstrap";
  static const String mediaViewer = "/media_viewer";
  static const String mediaViewerName = "media_viewer";
  static const String home = "/";
  static const String homeName = "home";
  static const String albumManagerAlbum = "/album_manager/album";
  static const String albumManagerAlbumName = "album_manager_album";
  static const String albumManagerSimilarImageFinder = "/album_manager/similar_image_finder";
  static const String albumManagerSimilarImageFinderName = "album_manager_similar_image_finder";
  static const String albumManagerBackup = "/album_manager/backup";
  static const String albumManagerBackupName = "album_manager_backup";
  static const String albumManagerRecycleBin = "/album_manager/recycle_bin";
  static const String albumManagerRecycleBinName = "album_manager_recycle_bin";
  static const String albumManagerConfig = "/album_manager/config";
  static const String albumManagerConfigName = "album_manager_config";
  static const String parameterManagerInfinityNikki = "/parameter_manager/infinity_nikki";
  static const String parameterManagerInfinityNikkiName = "parameter_manager_infinity_nikki";
  static const String parameterManagerInfinityNikkiCameraParameterCode = "/parameter_manager/infinity_nikki_camera_parameter_code";
  static const String parameterManagerInfinityNikkiCameraParameterCodeName = "parameter_manager_infinity_nikki_camera_parameter_code";
  static const String parameterManagerInfinityNikkiClothDiyShareCode = "/parameter_manager/infinity_nikki_cloth_diy_share_code";
  static const String parameterManagerInfinityNikkiClothDiyShareCodeName = "parameter_manager_infinity_nikki_cloth_diy_share_code";
  static const String parameterManagerInfinityNikkiHomeBuildShareCode = "/parameter_manager/infinity_nikki_home_build_share_code";
  static const String parameterManagerInfinityNikkiHomeBuildShareCodeName = "parameter_manager_infinity_nikki_home_build_share_code";
  static const String parameterManagerInfinityNikkiRecycleBin = "/parameter_manager/infinity_nikki_recycle_bin";
  static const String parameterManagerInfinityNikkiRecycleBinName = "parameter_manager_infinity_nikki_recycle_bin";

  static const String plugin = "/plugin";
  static const String pluginName = "plugin";
  static const String settings = "/settings";
  static const String settingsName = "settings";
  static const String debug = "/debug";
  static const String debugName = "debug";
}


final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: "root",
);

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppRoutes.bootstrap,
  debugLogDiagnostics: true,
  routes: <RouteBase>[
    ShellRoute(
      builder: (BuildContext context, GoRouterState state, Widget child){
        return FScaffold(
          scaffoldStyle: .delta(
            childPadding: .value(.zero),
          ),
          child: child,
        );
      },
      routes: <RouteBase>[
        /// 启动页
        GoRoute(
          path: AppRoutes.bootstrap,
          name: AppRoutes.bootstrapName,
          builder: (context, state){
            return BootstrapPage();
          },
        ),
        StatefulShellRoute.indexedStack(
          builder: (BuildContext context, GoRouterState state, StatefulNavigationShell navigationShell){
            return WindowsClientArea(
              prefix: [
                GameSelectorPopoverMenu(
                  builder: (_, controller, _) => GameSelectorButton(
                    controller: controller,
                    missing: Text("Open popover"),
                  ),
                ),
              ],
              child: MainShell(navigationShell: navigationShell),
            );
          },
          branches: appShellRoutes,
        ),
        GoRoute(
          path: AppRoutes.mediaViewer,
          name: AppRoutes.mediaViewerName,
          pageBuilder: (context, state){
            final extra = state.extra as MediaViewerRouteExtra;
            return CustomTransitionPage<void>(
              key: state.pageKey,
              child: MediaViewerWindow.byRouteExtra(
                extra,
              ),
              transitionDuration: const Duration(milliseconds: 260),
              reverseTransitionDuration: const Duration(milliseconds: 220),
              transitionsBuilder: (context, animation, secondaryAnimation, child){
                final CurvedAnimation curvedAnimation = CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                  reverseCurve: Curves.easeInCubic,
                );
                return FadeTransition(
                  opacity: curvedAnimation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.92, end: 1.0).animate(curvedAnimation),
                    child: child,
                  ),
                );
              },
            );
          },
        ),
      ],
    ),
  ],
  errorBuilder: (BuildContext context, GoRouterState state) {
    return Text(state.uri.toString());
    // return RouteErrorPage(location: state.uri.toString());
  },
);

final List<StatefulShellBranch> appShellRoutes = <StatefulShellBranch>[
  StatefulShellBranch(
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: AppRoutes.homeName,
        builder: (BuildContext context, GoRouterState state){
          return HomePage();
        },
      ),
    ],
  ),
  StatefulShellBranch(
    routes: [
      GoRoute(
        path: AppRoutes.albumManagerAlbum,
        name: AppRoutes.albumManagerAlbumName,
        builder: (BuildContext context, GoRouterState state){
          return AlbumPage();
        },
      ),
    ],
  ),
  StatefulShellBranch(
    routes: [
      GoRoute(
        path: AppRoutes.albumManagerConfig,
        name: AppRoutes.albumManagerConfigName,
        builder: (BuildContext context, GoRouterState state){
          return Text("配置项");
        },
      ),
    ],
  ),
  StatefulShellBranch(
    routes: [
      GoRoute(
        path: AppRoutes.plugin,
        name: AppRoutes.pluginName,
        builder: (BuildContext context, GoRouterState state){
          return PluginPage();
        },
      ),
    ],
  ),
  StatefulShellBranch(
    routes: [
      GoRoute(
        path: AppRoutes.settings,
        name: AppRoutes.settingsName,
        builder: (BuildContext context, GoRouterState state){
          return SettingPage();
        },
      ),
    ],
  ),
  StatefulShellBranch(
    routes: [
      GoRoute(
        path: AppRoutes.debug,
        name: AppRoutes.debugName,
        builder: (BuildContext context, GoRouterState state){
          return DebugPage();
        },
      ),
    ],
  ),
];


class MainShell extends StatelessWidget{
  final StatefulNavigationShell navigationShell;

  const MainShell({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context){
    return FResizable(
      axis: Axis.horizontal,
      divider: FResizableDivider.divider,
      children: [
        FResizableRegion.fixed(
          extent: 200,
          minExtent: 100,
          builder: (context, data, _) => DesktopSidebar(navigationShell: navigationShell),
        ),
        FResizableRegion.flex(
          builder: (context, data, _) => Align(
            child: navigationShell,
          ),
        ),
      ],
    );
  }
}

