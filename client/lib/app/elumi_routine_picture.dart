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
            child: _BuildWhenNearScreen(
              builder: (_) => LibraryRoutineThumbnail(
                routine: routine,
                emptyBuilder: (_) => Padding(
                  padding: EdgeInsets.all(_characterInset.w),
                  child: SvgPicture.asset(AppAssets.character(character)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 화면 가까이 온 뒤에야 [builder] 를 만듦: 줄이 많아도 보이는 줄부터 그림을 받음
/// (목록은 한꺼번에 만들어지므로 그림 요청 시점만 늦춤, 한 번 만들면 유지)
class _BuildWhenNearScreen extends StatefulWidget {
  const _BuildWhenNearScreen({required this.builder});

  final WidgetBuilder builder;

  @override
  State<_BuildWhenNearScreen> createState() => _BuildWhenNearScreenState();
}

class _BuildWhenNearScreenState extends State<_BuildWhenNearScreen> {
  /// 화면 높이 대비 미리 받는 범위 (1.25 = 아래로 4분의 1 화면 더)
  static const _screenReach = 1.25;

  bool _isNear = false;
  ScrollPosition? _scrollPosition;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scrollPosition?.removeListener(_checkIsNear);
    _scrollPosition = Scrollable.maybeOf(context)?.position;
    if (!_isNear) _scrollPosition?.addListener(_checkIsNear);
    _checkAfterLayout();
  }

  /// 목록이 바뀌면 스크롤 없이도 줄이 올라올 수 있음
  @override
  void didUpdateWidget(_BuildWhenNearScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkAfterLayout();
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_checkIsNear);
    super.dispose();
  }

  void _checkAfterLayout() {
    if (_isNear) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkIsNear());
  }

  void _checkIsNear() {
    if (!mounted || _isNear) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    if (box.localToGlobal(Offset.zero).dy > MediaQuery.sizeOf(context).height * _screenReach) return;
    _scrollPosition?.removeListener(_checkIsNear);
    setState(() => _isNear = true);
  }

  @override
  Widget build(BuildContext context) => _isNear ? widget.builder(context) : const SizedBox.expand();
}
