import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../shared/models/character.dart';
import '../theme/theme_context_ext.dart';
import 'app_pressable.dart';
import 'character_badge.dart';

/// 이룸이 카드 한 장 (시안 1736:8780, 높이 88): 흰 판 r20 > 캐릭터 48 + 호칭 > 오른쪽 [trailing]
/// 내 정보 이룸이 카드와 이룸이 바꾸기 카드가 같이 씀 (치수 한 곳)
class ElumiProfileCard extends StatelessWidget {
  const ElumiProfileCard({
    super.key,
    required this.character,
    required this.name,
    required this.semanticLabel,
    required this.onTap,
    this.trailing,
  });

  final CardCharacter character;

  /// 이룸이 호칭
  final String name;
  final String semanticLabel;

  /// null 이면 누를 수 없음
  final VoidCallback? onTap;

  /// 오른쪽 끝 (꺾쇠 · 체크 · 스피너 · 칩 묶음)
  final Widget? trailing;

  /// 왼쪽·위아래 20, 오른쪽 16, 캐릭터 48, 캐릭터 > 이름 12
  static const _padLeft = 20.0;
  static const _padRight = 16.0;
  static const _padV = 20.0;
  static const _badgeSize = 48.0;
  static const _badgeToName = 12.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final trailing = this.trailing;
    return AppPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.settingsGroupBg,
          borderRadius: BorderRadius.circular(context.space.cardRadius.r),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(_padLeft.w, _padV.h, _padRight.w, _padV.h),
          child: Row(
            children: [
              CharacterBadge(character: character, badgeSize: _badgeSize),
              SizedBox(width: _badgeToName.w),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.typo.myInfoElumiName.copyWith(color: colors.textPrimary),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
