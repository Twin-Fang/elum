import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/text/keep_words.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../credit/application/credit_costs.dart';
import '../../application/notification_day_grouping.dart';
import '../../domain/app_notification.dart';
import '../../domain/notification_type.dart';
import 'notification_copy.dart';
import '../../../../core/layout/app_text_scale.dart';

/// 알림 한 줄 (시안 1724:8346): 민트 네모 아이콘(안 읽음 점) > (이룸이 이름) 제목 · 오른쪽 위 시각 > 회색 설명 한 줄
/// 모든 종류가 같은 틀 (설명이 없는 종류는 제목만, 한 줄이면 아이콘 높이 가운데)
class NotificationRow extends ConsumerWidget {
  const NotificationRow({
    super.key,
    required this.notification,
    required this.day,
    required this.isProfileNameVisible,
    required this.onTap,
  });

  final AppNotification notification;
  final NotificationDay day;

  /// 이룸이가 2명 이상인 보호자에게만 문장 위에 이름을 보임
  final bool isProfileNameVisible;
  final VoidCallback onTap;

  /// 좌우 판 안 여백 20 · 위아래 10 (아이콘 36 과 합쳐 줄 최소 높이 56)
  static const _paddingH = AppSpacing.standardCardInset;
  static const _paddingV = 10.0;

  /// 아이콘 상자 36 (모서리 12) · 그림 16
  static const _iconBoxSize = 36.0;
  static const _iconBoxRadius = 12.0;
  static const _iconSize = 16.0;

  /// 아이콘 > 문장 8 · 문장 > 시각 8
  static const _iconToTextGap = 8.0;
  static const _textToTimeGap = 8.0;
  static const _lineGap = 4.0;

  /// 제목 최대 2줄 · 설명 1줄
  static const _headlineMaxLines = 2;
  static const _detailMaxLines = 1;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final typo = context.typo;
    final profileName = notification.profileName;
    final headline = notificationHeadline(context.l10n, notification, ref.watch(creditPeriodUnitProvider));
    final detail = notificationDetailLine(context.l10n, notification);
    final headlineStyle = typo.notificationRowText.copyWith(color: colors.notificationRowText);
    final mutedStyle = typo.notificationRowTime.copyWith(color: colors.notificationMutedText);

    return AppPressable(
      onTap: onTap,
      scaleDown: AppPressable.scaleCard,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: _paddingH.w, vertical: _paddingV.h),
        decoration: BoxDecoration(
          color: colors.creditCardBg,
          borderRadius: BorderRadius.circular(context.space.cardRadius.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 점은 아이콘 위에 겹침: 글 폭을 빼앗지 않음
            _UnreadDotOverlay(
              isRead: notification.isRead,
              child: _NotificationTypeIcon(
                type: notification.type,
                boxSize: _iconBoxSize,
                boxRadius: _iconBoxRadius,
                iconSize: _iconSize,
              ),
            ),
            SizedBox(width: _iconToTextGap.w),
            Expanded(
              // 글이 한 줄뿐이면 아이콘 높이 가운데, 길어지면 위에서부터
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: _iconBoxSize.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isProfileNameVisible && profileName != null) ...[
                      Text(profileName, maxLines: 1, overflow: TextOverflow.ellipsis, style: mutedStyle),
                      SizedBox(height: _lineGap.h),
                    ],
                    ..._headlineAndTime(context, headline: headline, headlineStyle: headlineStyle, timeStyle: mutedStyle),
                    if (detail != null) ...[
                      SizedBox(height: _lineGap.h),
                      Text(detail, maxLines: _detailMaxLines, overflow: TextOverflow.ellipsis, style: mutedStyle),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 제목 + 시각. 큰 글자는 시각을 아랫줄로 내려 제목이 잘리지 않게
  List<Widget> _headlineAndTime(
    BuildContext context, {
    required String headline,
    required TextStyle headlineStyle,
    required TextStyle timeStyle,
  }) {
    final title = Text(
      // 어절 단위 줄바꿈 (한 글자만 다음 줄로 넘어가지 않게), 낭독기는 원문
      keepWords(headline, locale: context.appLocale),
      semanticsLabel: headline,
      maxLines: _headlineMaxLines,
      overflow: TextOverflow.ellipsis,
      style: headlineStyle,
    );
    final time = _FirstLineTime(
      timeLabel: notificationTimeLabel(context, day, notification.occurredAt),
      firstLineStyle: headlineStyle,
      timeStyle: timeStyle,
    );
    if (AppTextScale.isLargeTextOf(context)) {
      return [title, SizedBox(height: _lineGap.h), Align(alignment: Alignment.centerRight, child: time)];
    }
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Expanded(child: title), SizedBox(width: _textToTimeGap.w), time],
      ),
    ];
  }
}

/// 시각, 제목 첫 줄 높이 가운데에 맞춤 (글자 배율이 달라도 첫 줄을 따라감)
class _FirstLineTime extends StatelessWidget {
  const _FirstLineTime({
    required this.timeLabel,
    required this.firstLineStyle,
    required this.timeStyle,
  });

  final String timeLabel;

  /// 제목 글자 모양 (첫 줄 높이를 재는 데만 씀)
  final TextStyle firstLineStyle;
  final TextStyle timeStyle;

  @override
  Widget build(BuildContext context) {
    final firstLineHeight = MediaQuery.textScalerOf(context).scale(
      (firstLineStyle.fontSize ?? 0) * (firstLineStyle.height ?? 1),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: firstLineHeight),
      child: Center(widthFactor: 1, heightFactor: 1, child: Text(timeLabel, style: timeStyle)),
    );
  }
}

/// 안 읽음 점: 아이콘 상자 오른쪽 위 모서리에 걸침 (흰 테두리로 아이콘과 나눔)
class _UnreadDotOverlay extends StatelessWidget {
  const _UnreadDotOverlay({required this.isRead, required this.child});

  final bool isRead;
  final Widget child;

  static const _dotSize = 10.0;
  static const _ringWidth = 2.0;

  /// 점이 상자 밖으로 나오는 거리
  static const _overhang = 3.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (!isRead)
          Positioned(
            right: -_overhang.w,
            top: -_overhang.w,
            child: Container(
              width: _dotSize.w,
              height: _dotSize.w,
              decoration: BoxDecoration(
                color: colors.notificationUnreadDot,
                shape: BoxShape.circle,
                border: Border.all(color: colors.creditCardBg, width: _ringWidth.w),
              ),
            ),
          ),
      ],
    );
  }
}

/// 종류 > 민트 네모 안 흰 아이콘
/// 시안 있는 3종(완료·보냄·합류)은 Figma 에셋, 나머지 5종은 시안이 없어 같은 상자에 Material 아이콘
class _NotificationTypeIcon extends StatelessWidget {
  const _NotificationTypeIcon({
    required this.type,
    required this.boxSize,
    required this.boxRadius,
    required this.iconSize,
  });

  final NotificationType type;
  final double boxSize;
  final double boxRadius;
  final double iconSize;

  /// 종류 > fi-br 아이콘 (시안 1724:8346: 체크 · 종이비행기 · 사람 더하기, 나머지는 같은 벌)
  static String _assetOf(NotificationType type) => switch (type) {
        NotificationType.routineCompleted => AppAssets.iconNotificationCheck,
        NotificationType.routineSentByCoGuardian => AppAssets.iconNotificationPaperPlane,
        NotificationType.coGuardianJoined => AppAssets.iconNotificationUserAdd,
        NotificationType.creditRefilled => AppAssets.iconCoins,
        NotificationType.feedbackResolved => AppAssets.iconComment,
        NotificationType.talkPostCommented => AppAssets.iconComments,
        NotificationType.talkPostImported => AppAssets.iconDownload,
        NotificationType.weeklyReportReady => AppAssets.iconCalendar,
        NotificationType.adminMessage => AppAssets.iconBell,
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: boxSize.w,
      height: boxSize.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.notificationIconBackground,
        borderRadius: BorderRadius.circular(boxRadius.r),
      ),
      // 아이콘 색은 종류마다 바꾸지 않음 (흰 16, §3-5)
      child: SvgPicture.asset(
        _assetOf(type),
        width: iconSize.w,
        height: iconSize.w,
        colorFilter: ColorFilter.mode(
          colors.notificationIconForeground,
          BlendMode.srcIn,
        ),
        excludeFromSemantics: true,
      ),
    );
  }
}
