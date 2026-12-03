import "package:flutter/material.dart";

import "../overlays/app_toast.dart";

/// 省略文本：默认单行截断；长按弹顶部通知查看全文（时长 4s，便于读长名）。
/// 列表行的名称等截断场景统一使用本组件。不使用 Tooltip——其长按触发在
/// 懒加载列表中出现过一次后失效的问题（上游触发链路在行销毁重建时丢失）。
class EllipsisText extends StatelessWidget {
  final String text;
  final TextStyle? style;

  /// 收起态的最大行数，超出省略
  final int maxLines;
  final TextAlign? textAlign;

  const EllipsisText(
    this.text, {
    super.key,
    this.style,
    this.maxLines = 1,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // 长按弹顶部通知看全文；Flutter Tooltip 的长按在懒加载列表中
      // 触发一次后常失效（上游问题），不采用
      onLongPress: () => AppToast.show(
        context,
        text,
        duration: const Duration(seconds: 4),
      ),
      child: Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
        textAlign: textAlign,
      ),
    );
  }
}
