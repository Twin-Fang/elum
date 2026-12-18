import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../l10n/l10n_context.dart';
import '../text/keep_words.dart';
import '../theme/theme_context_ext.dart';
import 'elum_guide_parts.dart';

// 안내 창·시트 번호 단계 부품: 단계 줄 · 단계 묶음 머리글 (뼈대는 elum_guide_panel.dart, #1550)

/// 번호 단계 한 줄: (그림 타일 + 번호 표지 | 번호 동그라미) > 굵은 제목 + 아래 보통 굵기 설명, 왼쪽 정렬
/// 순서가 있는 방법 (보상 주는 법 3단계, 알림 켜는 법, 돌아오는 법)
class ElumGuideStepRow extends StatelessWidget {
  const ElumGuideStepRow({
    super.key,
    required this.number,
    required this.title,
    this.description,
    this.pictureAsset,
  });

  /// 1부터 (화면에 그대로 보임)
  final int number;

  /// 핵심 낱말 (진한 글색)
  final String title;

  /// 제목 아래 한두 줄 (없으면 제목만, 가운데 맞춤)
  final String? description;

  /// 3D 그림 PNG. 있으면 그림 타일 왼쪽 위에 번호 표지, 없으면 민트 번호 동그라미
  final String? pictureAsset;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final colors = context.colors;
    final description = this.description;
    final pictureAsset = this.pictureAsset;
    return MergeSemantics(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: (space.xs / 2).h),
        child: Row(
          crossAxisAlignment: description == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            if (pictureAsset == null)
              _StepNumberBadge(number: number, extent: _StepNumberBadge.largeExtent)
            else
              _PictureWithNumber(asset: pictureAsset, number: number),
            SizedBox(width: space.sm.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _keep(context, title),
                    semanticsLabel: title,
                    style: context.typo.creditTitle.copyWith(color: colors.textPrimary),
                  ),
                  if (description != null) ...[
                    SizedBox(height: (space.xs / 2).h),
                    Text(
                      _keep(context, description),
                      semanticsLabel: description,
                      // 흐린 회색 대신 본문색 보통 굵기 (제목과는 굵기로 나눔)
                      style: context.typo.creditBody.copyWith(color: colors.textPrimary),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 단계 묶음 위 머리글 한 줄 (왼쪽, 굵은 본문색, 단계 제목과 같은 크기): `이렇게 주면 잘 통해요`
class ElumGuideSectionLabel extends StatelessWidget {
  const ElumGuideSectionLabel({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: EdgeInsets.only(top: context.space.xs.h, bottom: (context.space.xs / 2).h),
      child: Text(
        _keep(context, text),
        semanticsLabel: text,
        style: context.typo.creditTitle.copyWith(color: context.colors.textPrimary),
      ),
    ),
  );
}

/// 어절 가운데서 꺾이지 않게 (큰 글자 · 긴 번역)
String _keep(BuildContext context, String text) => keepWords(text, locale: context.appLocale);

/// 그림 타일(44) + 왼쪽 위에 걸친 번호 표지 (타일 밖으로 반쯤)
class _PictureWithNumber extends StatelessWidget {
  const _PictureWithNumber({required this.asset, required this.number});

  final String asset;
  final int number;

  /// 표지가 타일 밖으로 나오는 거리
  static const _badgeOverhang = 4.0;

  @override
  Widget build(BuildContext context) => Padding(
    // 걸친 표지가 옆 줄 · 가장자리에 닿지 않게 그만큼 자리를 둔다
    padding: EdgeInsets.only(left: _badgeOverhang.w, top: _badgeOverhang.w),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        ElumGuidePictureTile(asset: asset),
        Positioned(
          left: -_badgeOverhang.w,
          top: -_badgeOverhang.w,
          child: _StepNumberBadge(number: number, extent: _StepNumberBadge.smallExtent),
        ),
      ],
    ),
  );
}

/// 민트 동그라미 안 흰 번호 (큰 글자에서도 동그라미 안에 맞춰 줄임)
class _StepNumberBadge extends StatelessWidget {
  const _StepNumberBadge({required this.number, required this.extent});

  final int number;
  final double extent;

  /// 그림 없이 줄 머리에 설 때 28 · 그림 타일에 걸칠 때 20
  static const largeExtent = 28.0;
  static const smallExtent = 20.0;

  /// 동그라미 안 숫자 여백
  static const _innerPadding = 4.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: extent.w,
      height: extent.w,
      padding: EdgeInsets.all(_innerPadding.w),
      decoration: BoxDecoration(
        color: colors.checkDone,
        shape: BoxShape.circle,
        border: Border.all(color: colors.surface),
      ),
      child: FittedBox(
        child: Text(
          '$number',
          // 낭독은 줄 전체(번호 > 제목 > 설명)로 합쳐 읽음
          style: context.typo.creditTitle.copyWith(color: colors.surface),
        ),
      ),
    );
  }
}
