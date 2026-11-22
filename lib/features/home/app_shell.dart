import "dart:ui" as ui;

import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../core/overlays/app_toast.dart";
import "../../core/theme/aurora_tokens.dart";
import "../../core/widgets/aurora_background.dart";
import "../player/mini_player_bar.dart";
import "../player/playback_provider.dart";
import "../playlist/playlist_page.dart";
import "../plaza/hot_songs_provider.dart";
import "../plaza/plaza_page.dart";
import "../settings/settings_page.dart";
import "../settings/update_prompt.dart";
import "home_tab.dart";

/// 应用壳：极光背景 + IndexedStack 三 Tab 保活 + 迷你播放条 + 底部玻璃 Dock
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 冷启动静默检查一次新版本（内部防重，失败不提示；测试可整体关闭）
    scheduleLaunchUpdateCheck(context, ref);
    final tab = ref.watch(homeTabControllerProvider);
    // 播放错误全局提示（状态机把引擎/解析错误收进 state，这里统一弹 toast）
    ref.listen(
      playbackProvider.select((s) => s.error),
      (previous, next) {
        if (next != null) {
          AppToast.show(context, "播放失败：$next");
          // 提示后清除错误，避免同一错误在后续重建中重复弹出
          ref.read(playbackProvider.notifier).clearError();
        }
      },
    );
    // 酷我 VIP 试听登记提示（播放期探测到试听片段时由状态机登记）
    ref.listen(vipLimitedTrackIdsProvider, (previous, next) {
      if (next.length > (previous?.length ?? 0)) {
        AppToast.show(context, "该歌曲需要酷我 VIP，仅提供试听片段");
      }
    });

    // iPhone 有 Home 指示条与屏幕圆角，Scaffold 不会自动避让 Dock（源码按
    // 屏幕 bottom 直接落位），Dock 与迷你条必须手动加上底部安全区，否则
    // 整簇贴死圆角被物理裁切。Android 手势导航同样受益；三键导航 inset 为 0 不受影响。
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      // extendBody：内容延伸到 Dock 之下，Dock 自带渐隐+模糊
      extendBody: true,
      body: AuroraBackground(
        // SafeArea：标题不贴状态栏/挖孔（bottom 交给 Dock 的渐隐背景处理）
        child: SafeArea(
          top: true,
          bottom: false,
          child: Stack(
            children: [
              IndexedStack(
                index: tab.index,
                children: const [
                  PlaylistPage(),
                  PlazaPage(),
                  SettingsPage(),
                ],
              ),
              // 迷你播放条悬浮于 Dock 上方（无播放时自隐藏）
              Positioned(
                left: 14,
                right: 14,
                bottom: 74 + bottomInset,
                child: const MiniPlayerBar(),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _TabDock(bottomInset: bottomInset),
    );
  }
}

/// 底部 Dock（原型 .tabbar：内容 74 高，背景向上渐隐 + blur(8)，活动项顶部指示条；
/// [bottomInset] 为 Home 指示条等底部安全区，玻璃背景仍铺满到底、内容整体上移）
class _TabDock extends ConsumerWidget {
  const _TabDock({required this.bottomInset});

  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AuroraTokens.of(context);
    final current = ref.watch(homeTabControllerProvider);

    return ClipRect(
      // 渐隐背景：透明 → 页面底色（原型 linear-gradient(180deg, transparent, var(--bg) 60%)）
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.6, 1],
              colors: [
                t.bg.withValues(alpha: 0),
                t.bg.withValues(alpha: 0.85),
                t.bg,
              ],
            ),
          ),
          height: 74 + bottomInset,
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final (label, icon, tab) in const [
                ("歌单", Icons.library_music_outlined, HomeTab.playlists),
                ("广场", Icons.explore_outlined, HomeTab.plaza),
                ("设置", Icons.settings_outlined, HomeTab.settings),
              ])
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => ref.read(homeTabControllerProvider.notifier).select(tab),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // 活动指示条（原型 .tab.on .ic::before）
                        Container(
                          width: 22,
                          height: 3,
                          margin: const EdgeInsets.only(bottom: 5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            color: current == tab ? t.primary : Colors.transparent,
                          ),
                        ),
                        Icon(
                          icon,
                          size: 22,
                          color: current == tab ? t.primary : t.fgMute,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: current == tab ? t.primary : t.fgMute,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
