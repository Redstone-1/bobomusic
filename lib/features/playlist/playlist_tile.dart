import "package:flutter/material.dart";

import "../../core/theme/aurora_tokens.dart";
import "../../core/widgets/cover_placeholder.dart";
import "../../core/widgets/desktop_content.dart";
import "../../core/widgets/ellipsis_text.dart";

/// 歌单行（原型 .plid：字首封面 + 名称/计数 + 置顶 + 更多）
/// [pinned] 置顶态（实心 pin 染主题色），[onPinToggle] 为空则不显示置顶按钮
class PlaylistTile extends StatelessWidget {
  final String name;
  final int count;
  final String? cover;
  final VoidCallback onTap;
  final VoidCallback onMorePressed;
  final bool pinned;
  final VoidCallback? onPinToggle;

  const PlaylistTile({
    super.key,
    required this.name,
    required this.count,
    this.cover,
    required this.onTap,
    required this.onMorePressed,
    this.pinned = false,
    this.onPinToggle,
  });

  @override
  Widget build(BuildContext context) {
    final t = AuroraTokens.of(context);
    if (DesktopContent.of(context)) {
      return LayoutBuilder(
          builder: (context, constraints) => InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(t.radiusMd),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CoverPlaceholder(
                        cover: cover,
                        text: name,
                        size: constraints.maxWidth,
                        radius: t.radiusMd),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(
                          child: EllipsisText(name,
                              style: TextStyle(
                                  color: t.fg,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600))),
                      if (onPinToggle != null)
                        SizedBox(
                            width: 26,
                            height: 26,
                            child: IconButton(
                                padding: EdgeInsets.zero,
                                tooltip: pinned ? "取消置顶" : "置顶显示",
                                iconSize: 16,
                                onPressed: onPinToggle,
                                icon: Icon(
                                  pinned
                                      ? Icons.push_pin
                                      : Icons.push_pin_outlined,
                                  color: pinned ? t.primary : null,
                                ))),
                      // 卡片槽位 20（字形盒内居中），高亮圆形同上
                      SizedBox(
                          width: 20,
                          height: 26,
                          child: IconButton(
                              padding: EdgeInsets.zero,
                              style: IconButton.styleFrom(
                                  shape: const CircleBorder()),
                              tooltip: "歌单操作",
                              iconSize: 16,
                              onPressed: onMorePressed,
                              icon: const Icon(Icons.more_vert)))
                    ]),
                    Text("$count 首",
                        style: TextStyle(color: t.fgMute, fontSize: 10)),
                  ])));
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
            CoverPlaceholder(
              cover: cover,
              text: name,
              // 与歌曲行封面同尺寸（48），保证两类列表行视觉一致
              size: 48,
              radius: t.radiusMd,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 歌单名截断时长按看全文（桌面悬停）
                  EllipsisText(
                    name,
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700, color: t.fg),
                  ),
                  const SizedBox(height: 3),
                  Text("$count 首",
                      style: TextStyle(fontSize: 12.5, color: t.fgDim)),
                ],
              ),
            ),
            // 行尾图标组遵守 AGENTS.md 规范：置顶与更多触控盒紧邻、行尾不留白
            //（与歌曲列表一致），更多点击高亮为圆形
            if (onPinToggle != null)
              IconButton(
                onPressed: onPinToggle,
                icon: Icon(pinned ? Icons.push_pin : Icons.push_pin_outlined),
                iconSize: 18,
                color: pinned ? t.primary : t.fgMute,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
              ),
            // 更多按钮规格同歌曲行：18 触控盒（字形填满、三竖点盒内居中）
            IconButton(
              onPressed: onMorePressed,
              icon: const Icon(Icons.more_vert),
              iconSize: 18,
              color: t.fgMute,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 18, minHeight: 32),
              padding: EdgeInsets.zero,
              style: IconButton.styleFrom(shape: const CircleBorder()),
            ),
          ],
        ),
      ),
    );
  }
}
