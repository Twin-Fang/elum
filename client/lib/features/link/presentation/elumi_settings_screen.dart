import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../app/lock_screen_settings_tile.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/state/busy_state_mixin.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/app_info_tile.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../../core/device/screen_awake.dart';
import '../../../core/haptics/child_haptics.dart';
import '../../../core/sound/child_praise_sound.dart';
import '../../../core/sound/child_reading_speed.dart';
import '../../child/application/slow_reading_choice.dart';
import '../../../core/widgets/settings_group.dart';
import '../../../core/widgets/settings_switch_tile.dart';
import '../../../core/widgets/settings_tile.dart';
import '../../../core/widgets/show_failure.dart';
import '../../auth/presentation/consent_document_list_screen.dart';
import '../application/link_reset.dart';
import '../application/elumi_settings_controller.dart';
import '../../../core/router/pop_or_home.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/elum_danger_confirm_dialog.dart';
import '../../../core/router/app_transitions.dart';

/// 이룸이 휴대폰의 설정 페이지.
///
/// 홈 오른쪽 위 톱니를 누르면 열린다. 보호자 설정이 페이지이므로 이룸이 설정도
/// 모양을 맞춰 **보호자 설정과 같은 뼈대**(`ElumScaffold` · 뒤로가기와 같은 줄의 제목 ·
/// `SettingsTile` 목록)로 맞췄다.
///
/// **시안이 없어 보호자 설정 모양을 따랐다** — 디자인 요청 대상이다.
///
/// 항목은 셋이다 — `약관 및 개인정보처리방침` · `앱 정보` · `이 기기 연결 끊기`. 연결 끊기는 이 기기에 보호자 암호가 있으면
/// 먼저 묻는다 (이룸이가 혼자 눌러 끊지 않게, 잠금화면 카드 설정과 같은 확인, #1531).
/// 보호자 설정의 AI 크레딧·이룸이 휴대폰 연결·임시저장·비밀암호 변경과 일과 만들기·고치기·지우기는 넣지
/// 않는다 (전부 보호자 휴대폰에 있다).
///
/// ## 연결 끊기는 이 휴대폰의 연결만 끊는다
///
/// 이룸이 휴대폰에는 로그인할 계정이 없다. 보호자 계정·이룸이·일과·별을 지우지 **않고** 이 휴대폰이 그 이룸이를
/// 더는 보지 않게 연결만 끊는다 (명세 §8-5 "로그아웃이 곧 연결 끊기"). 같은 일을 하던 `로그아웃`·`회원탈퇴` 두 줄
/// (시안 19번)은 계정이 없는 기기에 맞지 않는 말이라 `이 기기 연결 끊기` 한 줄로 합쳤다 (#1531).
///
/// ## 끊기면 로그인 화면으로 간다
///
/// 이 휴대폰의 이룸이 표식·역할까지 지우고 로그인 화면으로 보낸다. 연결 화면으로 보내면 그 아래에
/// 돌아갈 화면이 없어 뒤로가기로도 앱을 다시 켜도 빠져나올 수 없다.
///
/// ## 실패하면 머문다
///
/// 서버가 연결을 끊은 **뒤에만** 로컬을 비우고 이동한다. 서버에 닿지 못했으면 이 페이지에 머문 채 에러
/// 코드를 보여준다 — 끊기지도 않았는데 로그인 화면으로 가면 보호자 설정에는 계속 `연결됨`이 남는다.
class ElumiSettingsScreen extends ConsumerStatefulWidget {
  const ElumiSettingsScreen({super.key});

  @override
  ConsumerState<ElumiSettingsScreen> createState() =>
      _ElumiSettingsScreenState();
}

// 같은 요청이 두 번 나가면 두 번째는 404 로 돌아오므로 진행 중엔 잠근다.
class _ElumiSettingsScreenState extends ConsumerState<ElumiSettingsScreen>
    with BusyStateMixin<ElumiSettingsScreen> {
  /// 진행 중 잠금 열쇠 (연결 끊기 한 가지)
  static const _disconnectBusyKey = 'disconnect';

  /// 이 기기 연결 끊기: 보호자 암호 확인(암호가 있을 때) > 확인 팝업 > 서버 끊기 > 로그인 화면
  Future<void> _disconnect() async {
    if (!await _confirmGuardian() || !mounted) return;
    // await 뒤에서 context 를 쓰지 않으려고 미리 잡는다
    final l10n = context.l10n;
    final ok = await confirmDangerousAction(
      context,
      icon: ElumDangerIcon.alert,
      title: l10n.elumiSettingsDisconnectTitle,
      message: l10n.elumiSettingsDisconnectMessage,
      actionLabel: l10n.elumiSettingsDisconnectAction,
    );
    if (!ok || !mounted) return;

    // 연결 암호 화면으로 옮기면 이 화면은 사라진다 — 옮긴 뒤에도 쓸 것을 미리 잡아 둔다.
    final router = GoRouter.of(context);
    final container = ProviderScope.containerOf(context);

    // 결과가 null(성공)과 구분되도록 레코드로 감싼다. 바깥이 null 이면 진행 중이라 실행하지 않은 것.
    final result = await runBusy(
      () async => (
        await ref.read(elumiSettingsControllerProvider).disconnectThisPhone(),
      ),
      key: _disconnectBusyKey,
    );
    if (result == null || !mounted) return;
    final failure = result.$1;

    if (failure != null) {
      // 연결은 그대로다 — 이 페이지에 머물고 이유와 에러 코드를 보여준다.
      await showFailure(
        context,
        failure,
        title: l10n.elumiSettingsDisconnectFailTitle,
        fallback: l10n.elumiSettingsExitFailedFallback,
        fallbackCode: 'E-LINK-OUT',
      );
      return;
    }

    // 끊겼다 — 로그인 화면으로 보낸다. 로그아웃은 로그인 화면으로 가는 것이 기본이고, 이 휴대폰도
    // 소셜 로그인 → 역할 선택 → 연결 순서로 들어왔으므로 같은 길로 다시 들어올 수 있다. 연결 화면으로 보내면
    // 돌아갈 곳이 없어 갇혔다. go 라 스택이 비워져 이 페이지도 닫힌다. 메모리는 이동 뒤에 비운다.
    router.go(Routes.login);
    container.forgetLinkedProfile();
  }

  /// 이 기기에 보호자 암호가 있으면 확인 (맞으면 true). 암호가 없는 이룸이 전용 기기는 확인 없이 true
  Future<bool> _confirmGuardian({String? checkRoute}) async {
    final hasPin = await ref
        .read(elumiSettingsControllerProvider)
        .hasGuardianPin();
    if (!mounted) return false;
    if (!hasPin) return true;
    final isConfirmed = await context.push<bool>(
      checkRoute ?? Routes.elumiDisconnectGuardianCheck,
    );
    return isConfirmed == true;
  }

  /// 잠금화면 카드 설정: 이 기기에 보호자 암호가 있으면 확인 뒤 (이룸이가 혼자 끄고 켜지 않게)
  /// 암호가 없는 이룸이 전용 기기는 설정 화면 자체가 보호자가 다루는 곳이라 바로 연다
  Future<void> _openLockScreenSettings() async {
    final isConfirmed = await _confirmGuardian(
      checkRoute: Routes.lockScreenGuardianCheck,
    );
    if (!isConfirmed || !mounted) return;
    await context.push(Routes.lockScreenSettings);
  }

  @override
  Widget build(BuildContext context) {
    return ElumScaffold.subPage(
      // 끊는 중에는 뒤로 갈 수 없다 — 결과를 알릴 곳이 없어진다
      onBack: context.popOrHome,
      isBackEnabled: !busy,
      // 보호자 설정과 같다: 제목이 뒤로가기와 **같은 줄**에 서고 줄은 x=16 에서 시작한다.
      title: context.l10n.elumiSettingsTitle,
      horizontalPadding: 16,
      // 글자를 키우면 한 화면을 넘을 수 있어 스크롤로 받는다
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 보호자 설정과 같은 자리에서 첫 묶음이 시작한다 (스크롤 영역 위 8 + 16)
            SizedBox(height: ElumScaffold.topBarToContent.h),
            // 묶음 3개 (보호자 설정 1532:7501 결): 소리·진동·화면 켜 두기 > 약관·앱 정보 > 연결 끊기
            // 읽을거리와 되돌릴 수 없는 동작을 섞지 않는다 — 연결 끊기는 맨 아래 묶음이다.
            SettingsGroup(
              children: [
                // 카드를 체크할 때 진동 · 칭찬 소리 (#777). 보호자 설정과 같은 값
                SettingsSwitchTile(
                  hasTapHaptic: false,
                  label: context.l10n.elumiSettingsHapticLabel,
                  leadingIllustrationAsset: AppAssets.featureIconVibration,
                  value: ref.watch(childHapticOnProvider),
                  onChanged: (on) =>
                      ref.read(childHapticOnProvider.notifier).set(on),
                ),
                SettingsSwitchTile(
                  hasTapHaptic: false,
                  label: context.l10n.elumiSettingsPraiseSoundLabel,
                  leadingIllustrationAsset: AppAssets.featureIconPraiseSound,
                  value: ref.watch(childPraiseSoundOnProvider),
                  onChanged: (on) =>
                      ref.read(childPraiseSoundOnProvider.notifier).set(on),
                ),
                // 카드 느리게 읽기. 보호자 설정과 같은 값
                SettingsSwitchTile(
                  hasTapHaptic: false,
                  label: context.l10n.settingsSlowReadingLabel,
                  leadingIllustrationAsset: AppAssets.featureIconPraiseSound,
                  value: ref.watch(childSlowReadingOnProvider),
                  onChanged: (on) => chooseSlowReading(ref, on),
                ),
                // 일과 진행 화면 켜 두기 (#970). 보호자 설정과 같은 값
                SettingsSwitchTile(
                  hasTapHaptic: false,
                  label: context.l10n.elumiSettingsScreenAwakeLabel,
                  leadingIllustrationAsset: AppAssets.featureIconScreenAwake,
                  value: ref.watch(childScreenAwakeOnProvider),
                  onChanged: (on) =>
                      ref.read(childScreenAwakeOnProvider.notifier).set(on),
                ),
                // 잠금화면 카드 (Android 만): 이 기기에 보호자 암호가 있으면 확인 뒤 염
                LockScreenSettingsTile(
                  isEnabled: !busy,
                  onOpen: _openLockScreenSettings,
                ),
              ],
            ),
            SizedBox(height: context.space.cardGap.h),
            SettingsGroup(
              children: [
                SettingsTile(
                  label: context.l10n.elumiSettingsTermsLabel,
                  leadingIllustrationAsset: AppAssets.featureIconDocument,
                  onTap: busy
                      ? null
                      // 이룸이 기기는 보호자 경로(/guardian/terms)가 막혀 있어 경로 없이 같은 전환으로 연다
                      : () => Navigator.of(context).push(
                          slideRoute<void>(const ConsentDocumentListScreen()),
                        ),
                ),
                const AppInfoTile(leadingIllustrationAsset: AppAssets.featureIconAppInfo),
              ],
            ),
            SizedBox(height: context.space.cardGap.h),
            SettingsGroup(
              children: [
                // 위험 줄은 글자만 빨강 (§4-2)
                SettingsTile(
                  label: context.l10n.elumiSettingsDisconnectLabel,
                  destructive: true,
                  loading: isBusy(_disconnectBusyKey),
                  onTap: busy ? null : _disconnect,
                ),
              ],
            ),
            SizedBox(height: context.space.lg.h),
          ],
        ),
      ),
    );
  }
}
