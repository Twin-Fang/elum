import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/assets/app_assets.dart';
import '../core/theme/theme_context_ext.dart';
import '../features/guardian/presentation/widgets/library_routine_tile.dart';
import '../features/onboarding/application/onboarding_notifier.dart';
import '../shared/models/character.dart';
import '../shared/models/routine.dart';

/// 이룸이 홈 일과 줄의 그림: 첫 카드 그림, 없거나 못 받으면 이룸이가 고른 캐릭터
/// 일과 썸네일(보호자 기능)을 이룸이 화면에 잇는 조립 지점
class ElumiRoutinePicture extends ConsumerWidget {
  const ElumiRoutinePicture({super.key, required this.routine});

  final Routine routine;

  /// 그림 칸 한 변 (393 기준) · 안쪽 캐릭터 여백
  static const size = 64.0;
  static const _characterInset = 8.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final character = ref.watch(onboardingProvider).cardCharacter ?? CardCharacter.cat;
    // 그림은 꾸밈: 화면 읽기는 이름·보상·진행만
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.space.sm),
        child: ColoredBox(
          color: context.colors.surface,
          child: SizedBox.square(
            dimension: size.w,
            child: LibraryRoutineThumbnail(
              routine: routine,
              emptyBuilder: (_) => Padding(
                padding: EdgeInsets.all(_characterInset.w),
                child: SvgPicture.asset(AppAssets.character(character)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
