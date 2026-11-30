import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_pop_in.dart';
import '../../../../core/widgets/collapse_while_keyboard_open.dart';
import '../../../../shared/utils/image_decode_size.dart';

/// 일과 만들기 단계 머리 3D 그림 칸 (64, 톡 튐): 입력 루미 얼굴, 질문 전구, 보상 별이 같은 자리, 같은 크기
/// 상단바 아래 간격 > 그림 > 제목까지 간격 한 묶음, 키보드가 열려 있는 동안 접혀 제목과 입력칸에 자리를 내줌
class RoutineFlowStepIcon extends StatelessWidget {
  const RoutineFlowStepIcon({super.key, required this.illustrationAsset, required this.topGap});

  /// 3D 그림 PNG (AppAssets.featureIcon* · guardianProfileLumi)
  final String illustrationAsset;

  /// 상단바 아래 > 그림 위 간격 (화면 배율을 적용한 값)
  final double topGap;

  /// 한 변 64 (3D 그림은 둘레가 투명이라 48 이면 작아 보임)
  static const size = 64.0;

  /// 시안 반짝임(30×36) 자리보다 커진 만큼 위로 당기는 값 (제목 높이 유지)
  static const extraHeightOverSparkles = size - 36.0;

  /// 입력 화면 루미 얼굴 자리(48)보다 커진 만큼 위로 당기는 값
  static const extraHeightOverLumiFace = size - 48.0;

  /// 그림 아래 > 제목 간격 (세 화면 공통, 시안 24)
  static const titleGap = 24.0;

  @override
  Widget build(BuildContext context) {
    // 접혀도 상단바와 제목 사이에 남는 간격
    final keptTopGap = context.space.sm;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: keptTopGap),
        CollapseWhileKeyboardOpen(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: topGap - keptTopGap),
              AppPopIn(
                child: Image.asset(
                  illustrationAsset,
                  width: size.w,
                  height: size.w,
                  // 그리는 크기만큼만 디코딩 (루미 얼굴 원본 1254px 는 풀면 약 6MB)
                  cacheWidth: ImageDecodeSize.pixelsFor(context, size.w),
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
              SizedBox(height: titleGap.h),
            ],
          ),
        ),
      ],
    );
  }
}
