import 'package:flutter/material.dart';

import '../../../../core/theme/theme_context_ext.dart';

/// 회색 칸 안 빈 상태 글 한 줄 (지난 일과 0건 · 다음에 할 일 카드가 있는 오늘 일과 0건): 권하지 않고 상태만 말함
class EmptyTileLabel extends StatelessWidget {
  const EmptyTileLabel({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        message,
        style: context.typo.routineEmptyPast.copyWith(
          color: context.colors.routineTileLabel,
        ),
      ),
    );
  }
}
