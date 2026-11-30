import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/elum_check_circle.dart';
import '../../../../core/widgets/kept_text.dart';
import '../../domain/consent_documents.dart';

/// 약관 항목 한 줄 (Figma `726:5066` 외).
///
/// 테두리 없는 한 줄이다 — 전체 동의 버튼만 상자를 갖고, 항목은 목록처럼 읽힌다.
///
/// **탭 영역이 둘이다.** 왼쪽(체크 + `필수`/`선택` 배지)은 동의 토글,
/// 제목부터 오른쪽은 전문 열기. 한 덩어리로 두면 내용을 보려다 동의가 눌린다.
///
/// 🔴 배지까지 토글에 넣은 이유 — 체크만 누르게 두니 **탭 영역이
/// 50밖에 안 돼 손가락으로 맞추기 어려웠다.** 배지는 누를 것이 없는 라벨이라
/// 여기 붙이면 영역이 88로 넓어지면서 잃는 것이 없다.
class ConsentRow extends StatelessWidget {
  const ConsentRow({
    super.key,
    required this.item,
    required this.isChecked,
    required this.onToggle,
    required this.onOpen,
  });

  /// Figma 실측 — 항목 높이 50 (y차 58에서 간격 8을 뺀 값). 최소 높이: 큰 글자에서 제목 두 줄이 들어가게 늘어남 (#1535)
  static const height = 50.0;

  /// 항목 사이 간격 (y차 58 - 높이 50)
  static const gap = 8.0;

  /// 체크 원 지름
  static const _checkSize = 20.0;

  /// 줄 왼쪽 → 체크 (x=18)
  static const _checkLeft = 18.0;

  /// 체크 오른쪽 → 배지 (50 - 18 - 20)
  static const _checkToBadge = 12.0;

  /// 배지 자리 (제목 x=88 - 배지 x=50). Figma는 글자 폭을 28로 재지만 실제 렌더는
  /// 그보다 넓어 **`필`/`수`로 줄바꿈된다.** 자리를 38로 잡아 한 줄로 둔다.
  static const _badgeSlot = 38.0;

  /// 배지 > 약관 이름 최소 간격 (배지 칸 38 안에서 떼어 기본 크기 자리는 그대로)
  static const _badgeToLabelMin = 8.0;

  /// 화살표 상자 (24×24) 오른쪽 여백. Figma 상자 x=303, 줄 폭 344 → 344-303-24=17.
  /// 끝에 붙여 두면 19가 밖으로 나간다.
  static const _arrowRight = 17.0;

  /// 화살표 상자 크기. 안쪽 획은 8×16으로 그려진다.
  static const _arrowSize = 24.0;

  final ConsentItem item;
  final bool isChecked;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height.h),
      // 두 탭 영역이 줄 높이를 함께 채우도록 (늘어난 높이도 누를 수 있음)
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 체크 + 배지를 한 덩어리로 누른다 (88×50). 체크(20)만 받으면 좁다.
            // 낭독기: 약관 이름 + 배지(필수·선택) + 켜짐 상태. 없으면 "필수"만 들려 어느 약관인지 모른다
            Semantics(
              container: true,
              button: true,
              checked: isChecked,
              label: item.label,
              child: AppPressable(
                onTap: onToggle,
                child: ConstrainedBox(
                  // 배지 칸은 최소 폭: 큰 글자에서 `필수` 가 넓어지면 칸이 따라 늘어남
                  constraints: BoxConstraints(
                    minWidth:
                        (_checkLeft + _checkSize + _checkToBadge + _badgeSlot)
                            .w,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(width: _checkLeft.w),
                      ElumCheckCircle(isChecked: isChecked, size: _checkSize),
                      SizedBox(width: _checkToBadge.w),
                      ConstrainedBox(
                        constraints: BoxConstraints(minWidth: (_badgeSlot - _badgeToLabelMin).w),
                        child: Text(
                          item.required
                              ? context.l10n.consentRequiredTag
                              : context.l10n.consentOptionalTag,
                          maxLines: 1,
                          softWrap: false,
                          // 필수는 포인트색으로 눈에 걸리게, 선택은 보조색으로 물러난다
                          style: context.typo.consentBadge.copyWith(
                            color: item.required
                                ? colors.checkDone
                                : colors.textSecondary,
                          ),
                        ),
                      ),
                      // 큰 글자로 배지가 칸을 넘쳐도 약관 이름과 붙지 않게
                      SizedBox(width: _badgeToLabelMin.w),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: AppPressable(
                onTap: onOpen,
                child: Padding(
                  // 늘어난 줄에서 제목이 가장자리에 붙지 않게
                  padding: EdgeInsets.symmetric(vertical: context.space.xs.h),
                  child: Row(
                    children: [
                      Expanded(
                        // 큰 글자에서 낱말 중간에서 꺾이지 않게
                        child: KeptText(
                          item.label,
                          // Figma가 #000000이다. textPrimary(#242634)가 아니다.
                          style: context.typo.consentLabel.copyWith(
                            color: colors.chipLabel,
                            height: 1.3,
                          ),
                        ),
                      ),
                      // Material 아이콘은 형태가 다르다 — 시안과 같은 SVG를 쓴다
                      // (`fi-br-angle-small-up` 356:4862). 원본이 아래를 보므로
                      // 반시계 90°를 돌려 `>`로 만든다.
                      Transform.rotate(
                        angle: -math.pi / 2,
                        child: SvgPicture.asset(
                          AppAssets.iconAngleSmall,
                          width: _arrowSize.w,
                          height: _arrowSize.w,
                          colorFilter: ColorFilter.mode(
                            colors.textSecondary,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      SizedBox(width: _arrowRight.w),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
