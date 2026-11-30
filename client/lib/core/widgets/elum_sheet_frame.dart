import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../l10n/l10n_context.dart';
import '../text/keep_words.dart';
import '../theme/app_motion.dart';
import '../theme/theme_context_ext.dart';
import 'app_reveal.dart';
import 'elum_bottom_sheet.dart';
import 'elum_overlay_toast.dart';
import 'pro_badge.dart';

/// 시트 공통 틀 (시안 1759:9649 · 1869:8838): 제목 > 설명 > 본문, 키보드가 올라와도 남은 높이 안에서 스크롤
/// 제목 · 설명은 본문보다 8 안쪽(x=24)에서 시작하고, 본문은 시트 좌우 16 을 쓴다 (입력칸 · 버튼 361 폭)
class ElumSheetFrame extends StatelessWidget {
  const ElumSheetFrame({
    super.key,
    this.title,
    this.description,
    this.shouldShowProBadgeOnTitle = false,
    this.footer,
    required this.child,
  });

  /// null 이면 제목 줄 없음 (메뉴 시트)
  final String? title;

  /// 제목 옆 PRO 배지 (Free 가 Pro 기능 시트를 열었을 때, 맨 아래가 아니라 먼저 보이게)
  final bool shouldShowProBadgeOnTitle;

  /// 제목 아래 한 줄 안내. null 이면 자리도 없다
  final String? description;
  final Widget child;

  /// 본문 아래 고정 영역 (요약 + 주 버튼). 본문만 스크롤되고 이 영역은 늘 보임. null 이면 본문 끝까지 한 스크롤
  final Widget? footer;

  /// 고정 영역 위 본문 흐림 높이 (화면 아래 버튼 띠 [ElumScaffold.bottomFadeHeight] 와 같은 16)
  static const footerFadeHeight = 16.0;

  /// 시트 간격 표준 (앱 모든 바닥 시트, 시트 윗변 기준, 시안 1759:9649 · 1869:8838, design-language §4-5): 손잡이 14 > 제목 40 · 메뉴 32 >
  /// 제목 > 설명 24 · 머리 > 본문 24 · 본문 > 아래 버튼 [bodyToButton] 40 · 바닥 22 + 홈 표시줄. 좌우 16, 제목 · 설명은 24
  static const titleTop = 40.0;
  static const menuTop = 32.0;
  static const titleToDescription = 24.0;
  static const headerToBody = 24.0;
  static const bottomGap = 22.0;

  /// 본문 마지막 칸(입력칸 · 고르기 · 목록) > 시트 아래 주 버튼 (시안 칸 > 버튼 40)
  static const bodyToButton = 40.0;

  /// 제목 · 설명이 본문보다 더 들어가는 폭 (24 - 16)
  static const textInset = 8.0;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final colors = context.colors;
    final typo = context.typo;
    final media = MediaQuery.of(context);
    final title = this.title;
    final description = this.description;
    final statusBarHeight = statusBarHeightOfWindow(context);
    final availableHeight =
        media.size.height - media.viewInsets.bottom - statusBarHeight;

    final footer = this.footer;
    final body = SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              space.md.w,
              (title == null ? menuTop : titleTop).h,
              space.md.w,
              footer == null
                  ? bottomGap.h + media.padding.bottom
                  : footerFadeHeight.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null) ...[
                  // 머리: 제목 > 설명 (시트가 올라오는 동안 살짝 늦게 떠오른다)
                  AppReveal(
                    offset: 8,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: textInset.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LabelWithProBadge(
                            shouldShowProBadge: shouldShowProBadgeOnTitle,
                            label: Text(
                              title,
                              style: typo.sheetTitle.copyWith(
                                color: colors.sheetTitleText,
                                height: 1.2,
                              ),
                            ),
                          ),
                          if (description != null) ...[
                            SizedBox(height: titleToDescription.h),
                            Text(
                              // 어절 중간에서 꺾이지 않게
                              keepWords(description, locale: context.appLocale),
                              semanticsLabel: description,
                              style: typo.sheetDescription.copyWith(
                                color: colors.sheetTitleText,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: headerToBody.h),
                ],
                AppReveal(
                  delay: const Duration(
                    milliseconds: AppMotion.staggerDelayMs * 2,
                  ),
                  offset: 12,
                  child: child,
                ),
              ],
            ),
          );

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ElumSheetSurface(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: math.max(0, availableHeight - space.md.h),
          ),
          child: footer == null
              ? body
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 본문 스크롤 > 고정 영역 위로 흐려지며 지나감 (누름은 본문으로 통과)
                    Flexible(
                      child: Stack(
                        children: [
                          body,
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            height: footerFadeHeight.h,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      colors.background.withValues(alpha: 0),
                                      colors.background,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 맨 위 층 토스트는 이 띠 위에 뜬다 (주 버튼을 덮지 않게 · #1602)
                    ElumOverlayToastAvoidArea(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          space.md.w,
                          0,
                          space.md.w,
                          bottomGap.h + media.padding.bottom,
                        ),
                        child: footer,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
