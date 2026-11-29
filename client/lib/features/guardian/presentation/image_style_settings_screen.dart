import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/router/pop_or_home.dart';
import '../../../core/state/busy_state_mixin.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../../core/widgets/elum_toast.dart';
import '../../../core/widgets/show_failure.dart';
import '../../../shared/models/character.dart';
import '../../../shared/models/image_style.dart';
import '../../onboarding/application/onboarding_notifier.dart';
import '../../profile/application/image_style_sheet_entry.dart';
import '../../subscription/application/plan_paywall_entry.dart';

/// 보호자 설정의 `그림 방식` 선택 화면.
///
/// 카드는 온보딩 시안(`1274:9883`)과 같은 모양이다. 설정 화면 자체의 시안은 아직 없다.
/// 카드를 누르면 그 자리에서 저장 > 토스트, 확인 버튼 없음 (시트와 같은 규칙, #1541).
/// 실패하면 원래 방식으로 되돌리고 실패 팝업(`E-STYLE`). 지금 쓰는 방식에 표시가 남는다.
///
/// **보호자 전용이다.** 이룸이 화면에는 이 화면으로 오는 길이 없다 — 이룸이가 카드
/// 그림 방식을 바꿀 이유가 없고, 보호자 화면은 PIN 을 거쳐야 열린다.
class ImageStyleSettingsScreen extends ConsumerStatefulWidget {
  const ImageStyleSettingsScreen({super.key});

  @override
  ConsumerState<ImageStyleSettingsScreen> createState() =>
      _ImageStyleSettingsScreenState();
}

class _ImageStyleSettingsScreenState
    extends ConsumerState<ImageStyleSettingsScreen>
    with BusyStateMixin<ImageStyleSettingsScreen> {
  /// 저장 중인 방식 (체크를 먼저 옮겨 보임). null 이면 저장된 방식 그대로
  ImageStyle? _savingStyle;

  /// 누른 방식 저장: 체크 옮김 > 저장 > 성공 토스트 / 실패 시 원래 방식 + 팝업
  Future<void> _change(ImageStyle style) async {
    if (style == ref.read(onboardingProvider).imageStyle) return;
    setState(() => _savingStyle = style);
    // 결과가 null(성공)과 구분되도록 레코드로 감싼다. 바깥이 null 이면 진행 중이라 실행하지 않은 것.
    final result = await runBusy(
      () async => (
        await ref.read(onboardingProvider.notifier).changeImageStyle(style),
      ),
    );
    if (!mounted) return;
    // 성공이면 저장값이 새 방식, 실패면 이전으로 되돌아간 저장값을 다시 보임
    setState(() => _savingStyle = null);
    if (result == null) return;
    final failure = result.$1;
    if (failure == null) {
      showElumToast(context, context.l10n.imageStyleChangedSnack);
      return;
    }
    // Pro 가 끝나 서버가 거절(403)했으면 실패 팝업 대신 Pro 안내 (#1149)
    if (await handleProOnlyRejection(context, ref, failure)) return;
    if (!mounted) return;
    await showFailure(
      context,
      failure,
      title: context.l10n.imageStyleSaveFailedTitle,
      fallback: context.l10n.imageStyleSaveFailedFallback,
      fallbackCode: 'E-STYLE',
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(onboardingProvider);
    final savedStyle = profile.imageStyle;
    // 캐릭터 예시에는 온보딩에서 고른 친구를 그린다 (없으면 고양이)
    final character = profile.cardCharacter ?? CardCharacter.cat;

    return ElumScaffold(
      onBack: context.popOrHome,
      title: context.l10n.imageStyleTitle,
      // 설정 묶음 시안(1022:4467)과 같은 머리 — 뒤로가기 y=67, 좌우 16
      backTop: ElumScaffold.settingsBackTop,
      horizontalPadding: 16,
      // 글자를 키우면 카드 넷이 한 화면을 넘는다 — 스크롤로 끝까지 볼 수 있게 한다
      child: SingleChildScrollView(
        child: Padding(
          // 설정 첫 줄과 같은 자리(y=147)에서 시작한다
          padding: EdgeInsets.only(top: 40.h, bottom: 24.h),
          child: ImageStyleChoiceList(
            selected: _savingStyle ?? savedStyle,
            current: savedStyle,
            character: character,
            isEnabled: !busy,
            onChosen: _change,
          ),
        ),
      ),
    );
  }
}
