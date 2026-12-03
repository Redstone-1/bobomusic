import "package:flutter/material.dart";

import "../../data/models/track.dart";
import "../theme/aurora_tokens.dart";
import "cover_placeholder.dart";
import "ellipsis_text.dart";
import "eq_bars.dart";
import "origin_tag.dart";
import "desktop_content.dart";

/// 歌曲行（原型 .songrow）
/// [playing] = 当前曲目高亮（§3.4-3：按曲目身份全局判定，由调用方传入）
/// [showOriginTag] 控制音源标签显隐（D11）
/// [coverOverride] 统一封面（歌手歌单等场景整列表共用一张封面），空则用曲目自身封面
/// [likedHeart] 非空时行尾（更多菜单左侧）显示喜欢心形（我喜欢列表快速取消收藏），
/// 点击回调新状态，视觉由调用方状态驱动（不强制刷新列表）
/// [onCoverTap] 封面独立手势（回调带封面全局 rect，供飞入动画取起点）；
/// 为空时封面无独立点击，落回整行行为
class SongListTile extends StatelessWidget {
  final Track track;
  final bool playing;

  /// 播放器处于暂停态：播放行波浪停帧（由调用方从播放状态透传）
  final bool paused;
  final VoidCallback? onTap;
  final VoidCallback? onMorePressed;
  final bool showOriginTag;
  final String? coverOverride;
  final bool? likedHeart;
  final ValueChanged<bool>? onHeartTap;
  final ValueChanged<Rect>? onCoverTap;

  const SongListTile({
    super.key,
    required this.track,
    this.playing = false,
    this.paused = false,
    this.onTap,
    this.onMorePressed,
    this.showOriginTag = true,
    this.coverOverride,
    this.likedHeart,
    this.onHeartTap,
    this.onCoverTap,
  });

  /// 封面 rect（全局坐标）；取不到时回退零矩形（动画端自行放弃）
  static Rect? coverRect(BuildContext context) {
    final box = context.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      return box.localToGlobal(Offset.zero) & box.size;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = AuroraTokens.of(context);
    if (DesktopContent.of(context)) {
      return LayoutBuilder(builder: (context, constraints) {
        final wide = constraints.maxWidth >= 560;
        return GestureDetector(onSecondaryTapUp: (_) => onMorePressed?.call(), child: Material(
          color: playing ? t.primary.withValues(alpha: .10) : t.bg.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(t.radiusMd),
          child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(t.radiusMd), child: Padding(
            padding: const EdgeInsets.only(left: 10, right: 4, top: 10, bottom: 10),
            child: Row(children: [
              if (onCoverTap != null)
                Builder(builder: (coverContext) => GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onCoverTap!(
                      coverRect(coverContext) ?? Rect.zero),
                  child: CoverPlaceholder(cover: coverOverride ?? track.effectiveCover, text: track.effectiveName, size: 40, radius: t.radiusSm),
                ))
              else
                CoverPlaceholder(cover: coverOverride ?? track.effectiveCover, text: track.effectiveName, size: 40, radius: t.radiusSm),
              const SizedBox(width: 12),
              Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // 歌名截断时悬停看全文
                EllipsisText(track.effectiveName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: playing ? t.primary : t.fg)),
                if (!wide) Text(track.effectiveAuthor, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: t.fgDim)),
              ])),
              if (wide) ...[
                const SizedBox(width: 16),
                Expanded(flex: 2, child: Text(track.effectiveAuthor, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: t.fgDim))),
                if (showOriginTag) SizedBox(width: 62, child: Align(alignment: Alignment.centerLeft, child: OriginTag(origin: track.origin))),
                SizedBox(width: 46, child: Text(track.duration == null ? "—" : "${track.duration! ~/ 60}:${(track.duration! % 60).toString().padLeft(2, "0")}", style: TextStyle(fontSize: 11, color: t.fgMute))),
              ],
              if (playing) Padding(padding: const EdgeInsets.only(right: 15), child: EqBars(paused: paused)),
              // 桌面变体行尾图标同样遵守移动端规范：图标 18 + 32 触控盒 + 相邻紧邻，
              // 波浪与喜欢之间 11
              if (likedHeart != null) IconButton(tooltip: likedHeart! ? "取消喜欢" : "喜欢", visualDensity: VisualDensity.compact, iconSize: 18, constraints: const BoxConstraints(minWidth: 32, minHeight: 32), padding: EdgeInsets.zero, onPressed: onHeartTap == null ? null : () => onHeartTap!(!likedHeart!), icon: Icon(likedHeart! ? Icons.favorite : Icons.favorite_border, color: likedHeart! ? t.primary : t.fgMute)),
              IconButton(tooltip: "更多操作", visualDensity: VisualDensity.compact, iconSize: 18, constraints: const BoxConstraints(minWidth: 18, minHeight: 32), padding: EdgeInsets.zero, style: IconButton.styleFrom(shape: const CircleBorder()), onPressed: onMorePressed, icon: Icon(Icons.more_vert, color: t.fgMute)),
            ]),
          )),
        ));
      });
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(t.radiusMd),
      splashColor: t.surface2,
      highlightColor: t.surface,
      child: Padding(
        // 行尾不留白（right 0）：行尾图标组贴行尾右对齐，IconButton 间距调整
        // 只会向左伸展，不影响右对齐位置
        padding: const EdgeInsets.only(left: 6, top: 9, bottom: 9),
        child: Row(
          children: [
            if (onCoverTap != null)
              Builder(
                builder: (coverContext) => GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      onCoverTap!(coverRect(coverContext) ?? Rect.zero),
                  child: CoverPlaceholder(
                    cover: coverOverride ?? track.effectiveCover,
                    text: track.effectiveName,
                    size: 48,
                    radius: t.radiusSm,
                  ),
                ),
              )
            else
              CoverPlaceholder(
                cover: coverOverride ?? track.effectiveCover,
                text: track.effectiveName,
                size: 48,
                radius: t.radiusSm,
              ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 歌名截断时长按看全文（桌面悬停）
                  EllipsisText(
                    track.effectiveName,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      // 播放中的曲目标题染主题色（原型 .songrow.playing .t）
                      color: playing ? t.primary : t.fg,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      if (showOriginTag) ...[
                        OriginTag(origin: track.origin),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(
                          track.effectiveAuthor,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: t.fgDim),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // 尾部操作固定顺序：播放波浪 → 喜欢 → 更多（播放中波浪在心形左侧，
            // 所有者 2026-10-27 定）。心形与更多用同规格 32 触控盒（图标 18 居中，
            // 两侧各内缩 7）相邻排布，图标视觉间距恒定 14；波浪后补 7 的间隙，
            // 与右侧首个图标的视觉间距同为 14，保证各组合下间距一致。
            // 尾部整块用不透明手势吸收盲区点击（图标间隙、图标边缘），只消费不透传，
            // 避免想点喜欢/更多时落空触发整行 InkWell 误播歌曲。
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (playing) ...[
                    EqBars(paused: paused),
                    // 波浪与喜欢之间 11（所有者 2026-12-03 定：原 7 + 4）
                    // 波浪与喜欢之间 15（所有者 2026-12-03 定：11 + 4）
                    const SizedBox(width: 15),
                  ],
                  if (likedHeart != null)
                    IconButton(
                      onPressed: onHeartTap == null
                          ? null
                          : () => onHeartTap!(!likedHeart!),
                      icon: Icon(
                        likedHeart! ? Icons.favorite : Icons.favorite_border,
                      ),
                      iconSize: 18,
                      color: likedHeart! ? t.primary : t.fgMute,
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                  // 更多按钮触控盒收窄到 18（字形填满、三竖点盒内居中）：
                  // 与喜欢的视觉间距约 8（所有者 2026-12-03 定）
                  IconButton(
                    onPressed: onMorePressed,
                    icon: const Icon(Icons.more_vert),
                    iconSize: 18,
                    color: t.fgMute,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 32,
                    ),
                    padding: EdgeInsets.zero,
                    // 窄盒（18×32）下默认高亮呈椭圆，强制圆形
                    style: IconButton.styleFrom(shape: const CircleBorder()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
