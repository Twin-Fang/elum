import '../../notification/application/device_notification_permission_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/widgets/app_reveal.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/state/busy_state_mixin.dart';
import '../../../core/widgets/app_info_tile.dart';
import '../../../core/widgets/elum_state_icon.dart';
import '../../../core/widgets/elum_toast.dart';
import '../../../core/network/app_failure.dart';
import '../../../core/widgets/show_failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../../core/device/screen_awake.dart';
import '../../../core/haptics/child_haptics.dart';
import '../../../core/sound/child_praise_sound.dart';
import '../../../core/sound/child_reading_speed.dart';
import '../../child/application/slow_reading_choice.dart';
import '../../../core/widgets/settings_group.dart';
import '../../../core/widgets/settings_switch_tile.dart';
import '../../../core/widgets/settings_tile.dart';
import '../../ads/application/ad_privacy_options.dart';
import '../../auth/application/auth_session_controller.dart';
import '../../../core/router/pop_or_home.dart';
import '../../../core/router/routes.dart';
import '../../credit/application/withdraw_credit_loss.dart';
import 'withdraw_confirm_flow.dart';
import '../../../core/widgets/elum_danger_confirm_dialog.dart';

/// 보호자 설정 화면.
///
/// 지금은 계정 항목 둘뿐이지만 **목록 구조**로 만들어 이후 항목(암호 변경·알림 등)을
/// 줄만 추가하면 되게 한다. 화면마다 다른 레이아웃을 짜면 항목이 늘 때 흐트러진다.
///
/// 아이 화면에는 진입점을 두지 않는다 — 아이가 계정을 정리할 이유가 없다.
class GuardianSettingsScreen extends ConsumerStatefulWidget {
  const GuardianSettingsScreen({super.key});

  @override
  ConsumerState<GuardianSettingsScreen> createState() =>
      _GuardianSettingsScreenState();
}

class _GuardianSettingsScreenState extends ConsumerState<GuardianSettingsScreen>
    with BusyStateMixin<GuardianSettingsScreen> {
  /// 진행 중인 동작을 타일에 구분해 보여주는 key.
  static const _logoutKey = 'logout';
  static const _withdrawKey = 'withdraw';

  /// 뒤로가기 상자 하단(107) > 스크롤 고정 영역 끝(115)
  static const _fixedAreaExtraHeight = 8.0;

  Future<void> _logout() async {
    // 시안(`팝업` 1045:5194 `로그아웃/회원탈퇴`)은 **가운데 팝업**이다.
    // 바텀시트로 따로 그려 두고 있었는데, 그러면 같은 확인을 앱이 두 가지
    // 모양으로 하게 된다 — 일과 삭제는 팝업, 로그아웃은 시트였다.
    final ok = await confirmDangerousAction(
      context,
      // 시안에 노란 변형이 없으므로 로그아웃도 시안 그대로 붉게 칠한다.
      // 되돌릴 수 없는 탈퇴와는 설명 문장 유무로 구분된다.
      icon: ElumDangerIcon.alert,
      title: context.l10n.guardianSettingsLogoutConfirmTitle,
      actionLabel: context.l10n.guardianSettingsLogout,
    );
    if (!ok) return;
    await _run(_logoutKey, () async {
      await ref.read(authSessionControllerProvider).logout();
      // 로그아웃은 이 기기에서 나가는 것이 본질이라 서버가 실패해도 목적은 달성된다.
      return null;
    });
  }

  /// 회원탈퇴: 크레딧 조회(줄에 진행 표시) > 확인 단계(withdraw_confirm_flow) > 탈퇴 > 로그인 화면에 끝 알림
  Future<void> _deleteAccount() async {
    final creditLookup = await runBusy(
      () => readWithdrawCreditLoss(ref),
      key: _withdrawKey,
    );
    if (creditLookup == null || !mounted) return;
    final isConfirmed = await confirmWithdraw(
      context,
      ref,
      creditLookup: creditLookup,
    );
    if (!isConfirmed || !mounted) return;
    await _run(
      _withdrawKey,
      () => ref.read(authSessionControllerProvider).deleteAccount(),
      doneMessage: context.l10n.guardianSettingsWithdrawDone,
    );
  }

  /// 되돌릴 수 없다고 안내한 동작이 실패했을 때.
  ///
  /// 화면을 옮기지 않는다 — 계정은 서버에 그대로 있고 토큰도 살아 있으므로
  /// 이 자리에서 다시 누르면 된다. 코드(E-DEL)를 같이 보여줘야 제보를 받았을 때
  /// 어디서 멈췄는지 알 수 있다.
  void _tellFailed(AppFailure? failure) {
    // 서버가 이유를 알려줬으면 그 문구가 아래 기본 문구를 이긴다.
    showFailure(
      context,
      failure,
      title: context.l10n.guardianSettingsWithdrawFailedTitle,
      fallback: context.l10n.guardianSettingsWithdrawFailedFallback,
      fallbackCode: 'E-DEL',
    );
  }

  /// 계정 정리 동작의 공통 뼈대.
  ///
  /// 동작이 **실제로 됐는지**를 받아 분기한다. 됐으면 로컬이 비었으니 이 화면에
  /// 남을 수 없어 로그인으로 보내고, 안 됐으면 바뀐 것이 없으니 이 자리에 머문
  /// 채로 알린다.
  Future<void> _run(
    String key,
    Future<AppFailure?> Function() action, {
    String? doneMessage,
  }) async {
    // 화면을 옮긴 뒤에도 알림을 띄울 수 있게 앱 공통 알림 자리를 미리 잡음
    final messenger = ScaffoldMessenger.maybeOf(context);
    // 결과가 null(성공)과 구분되도록 레코드로 감싼다. 바깥이 null 이면 진행 중이라 실행하지 않은 것.
    final result = await runBusy(() async => (await action(),), key: key);
    if (result == null || !mounted) return;
    final failure = result.$1;
    if (failure == null) {
      // 고른 이룸이(저장소)는 로그아웃·탈퇴의 clearAll 이 이미 지웠다. 메모리의 이룸이 상태와
      // 회원 정보 캐시는 **다음 로그인에서** 버린다 (LoginScreen). 여기서 버리면
      // 이 화면이 아직 떠 있는 동안 회원 정보를 다시 받아 지운 선택을 되살린다.
      context.go(Routes.login);
      if (doneMessage != null) {
        showElumToastOn(messenger, doneMessage, state: ElumStateKind.success);
      }
    } else {
      _tellFailed(failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return ElumScaffold(
      onBack: context.popOrHome,
      isBackEnabled: !busy,
      // 시안(`1022:4467`)은 제목이 뒤로가기와 **같은 줄**에 선다. 본문에 두면
      // 뒤로가기 아래로 내려간다.
      title: context.l10n.guardianSettingsTitle,
      // 줄이 x=16 에서 시작한다. 뼈대 기본 여백(24)이면 8 만큼 안쪽으로 밀린다.
      horizontalPadding: 16,
      // 올린 묶음 머리 글이 제목 줄 밑에서 반쯤 잘린 채 보이지 않게 윗변 흐림
      isTopScrollFaded: true,
      // 설정에는 광고를 두지 않는다. 맨 아래 `회원탈퇴` 줄과 가까워 광고를 잘못 누르면 되돌릴 수 없는
      // 동작으로 이어질 수 있다. 시안에서 간격이 정해지기 전까지 뺀다.
      // 크레딧 카드가 들어와 글꼴을 키우면 한 화면을 넘는다 — 스크롤로 끝까지
      // 볼 수 있게 한다.
      // 시안의 스크롤 고정 영역은 높이 115 (`스크롤 fix` 1532:7502). 뒤로가기 상자 하단(107)에서 8 더 내려와서
      // 스크롤하는 줄이 제목 줄 아래로 비치지 않는다.
      child: Padding(
        padding: EdgeInsets.only(top: _fixedAreaExtraHeight.h),
        child: SingleChildScrollView(child: _list(space)),
      ),
    );
  }

  /// 설정 메인 (시안 `1532:7501` 기반, #1463): 이 기기·이 앱·계정만. 흰 묶음 카드 5개, 묶음 사이 16, 모든 줄 3D 그림
  /// 앱 (알림·암호) / 이 기기의 이룸이 화면 / 안내 / 약관 및 정보 / 계정. 묶음이 위에서부터 차례로 떠오름
  /// 요금제·크레딧은 내 정보 카드, 그림 방식·기기 연결·함께하는 사람·AI 메모리는 이룸이 정보에 있음
  Widget _list(AppSpacing space) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: revealInOrder([
        // 첫 카드는 y=131 이다. 스크롤 영역이 y=115 에서 시작하므로 16 떨어져 있다.
        SizedBox(height: 16.h),
        // 앱: 알림, 비밀암호
        SettingsGroup(
          children: [
            _NotificationTile(isBusy: busy),
            SettingsTile(
              label: context.l10n.guardianSettingsPinChange,
              leadingIllustrationAsset: AppAssets.featureIconPin,
              onTap: busy ? null : () => context.push(Routes.guardianPinChange),
            ),
          ],
        ),
        _sectionGap,
        // 이 기기에만 저장되는 이룸이 화면 설정 3개 (이룸이 기기는 그 기기 설정에서 따로)
        SettingsGroup(
          header: context.l10n.guardianSettingsDeviceElumiScreenHeader,
          children: const [
            _HapticTile(),
            _PraiseSoundTile(),
            _SlowReadingTile(),
            _ScreenAwakeTile(),
          ],
        ),
        _sectionGap,
        // 안내: 보호자 가이드, 이룸 설계 원리 소개 (사용법 다시 보기는 일과관리 `?` 버튼, #1001)
        SettingsGroup(
          children: [
            SettingsTile(
              label: context.l10n.guardianSettingsGuides,
              leadingIllustrationAsset: AppAssets.featureIconGuide,
              onTap: busy ? null : () => context.push(Routes.guardianGuides),
            ),
            SettingsTile(
              label: context.l10n.guardianSettingsAboutElum,
              leadingIllustrationAsset: AppAssets.featureIconHelp,
              onTap: busy ? null : () => context.push(Routes.guardianAboutElum),
            ),
          ],
        ),
        _groupGap,
        // 약관 및 정보: 약관 > 의견 보내기 > 오픈소스 라이선스 > 앱 정보
        SettingsGroup(
          children: [
            SettingsTile(
              label: context.l10n.guardianSettingsTerms,
              leadingIllustrationAsset: AppAssets.featureIconDocument,
              onTap: busy
                  ? null
                  // 요금제 화면과 같은 경로로 연다 (같은 화면을 같은 전환으로)
                  : () => context.push(Routes.guardianTerms),
            ),
            // UMP 동의를 다시 고르는 진입점 (대상 지역만)
            if (ref.watch(isAdPrivacyOptionsRequiredProvider).value ?? false)
              SettingsTile(
                label: context.l10n.guardianSettingsAdPrivacy,
                leadingIllustrationAsset: AppAssets.featureIconDocument,
                onTap: busy ? null : showAdPrivacyOptions,
              ),
            SettingsTile(
              label: context.l10n.guardianSettingsFeedback,
              leadingIllustrationAsset: AppAssets.featureIconFeedback,
              onTap: busy ? null : () => context.push(Routes.guardianFeedback),
            ),
            SettingsTile(
              label: context.l10n.guardianSettingsLicenses,
              leadingIllustrationAsset: AppAssets.featureIconLicense,
              onTap: busy ? null : () => context.push(Routes.guardianLicenses),
            ),
            // 앱 버전은 목록의 한 줄로 둔다: 제보를 받았을 때 어느 빌드인지 알아야 재현할 수 있다.
            const AppInfoTile(
              leadingIllustrationAsset: AppAssets.featureIconAppInfo,
            ),
          ],
        ),
        _groupGap,
        // `문의하기`는 일부러 뺐다: 애플이 요구하는 것은 스토어 페이지의 지원 주소이고 앱 안 문의하기는 필수가 아니다.
        // 시안 대조에서 '빠졌다'고 되살리지 않는다 (`AppConfig.supportEmail` 은 남겨 두었다).
        SettingsGroup(
          children: [
            SettingsTile(
              label: context.l10n.guardianSettingsLogout,
              leadingIllustrationAsset: AppAssets.featureIconLogout,
              loading: isBusy(_logoutKey),
              onTap: busy ? null : _logout,
            ),
            // 위험 줄은 그림 없이 글만 빨강. 그림 자리만 비워 글 시작선을 맞춤
            SettingsTile(
              label: context.l10n.guardianSettingsWithdraw,
              shouldReserveLeadingSlot: true,
              loading: isBusy(_withdrawKey),
              onTap: busy ? null : _deleteAccount,
              destructive: true,
            ),
          ],
        ),
        SizedBox(height: space.lg),
      ]),
    );
  }

  /// 제목 없는 묶음 사이 · 제목 붙은 묶음 앞뒤
  Widget get _groupGap => SizedBox(height: context.space.cardGap.h);
  Widget get _sectionGap => SizedBox(height: context.space.sectionGap.h);
}

/// 알림 줄: 기기 알림이 꺼져 있으면 제목 아래 작은 글 + 어두운 알약 `켜기` (앱이 앞으로 돌아오면 다시 확인), 켜져 있으면 그대로
class _NotificationTile extends ConsumerStatefulWidget {
  const _NotificationTile({required this.isBusy});

  final bool isBusy;

  @override
  ConsumerState<_NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends ConsumerState<_NotificationTile>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref
          .read(deviceNotificationPermissionControllerProvider.notifier)
          .recheck();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isPermissionOff = ref.watch(
      deviceNotificationPermissionControllerProvider,
    );
    void openSettings() => context.push(Routes.guardianNotificationSettings);
    return SettingsTile(
      isInCard: true,
      label: l10n.notificationSettingsTitle,
      leadingIllustrationAsset: AppAssets.featureIconNotification,
      onTap: widget.isBusy ? null : openSettings,
      // 기기 알림이 꺼져 있으면 값 자리에 `꺼짐` (켜는 곳은 알림 설정 화면의 띠)
      valueChip: isPermissionOff ? const _NotificationOffValue() : null,
      showChevronWithValue: true,
    );
  }
}

/// 알림 설정 줄의 `꺼짐` 값: 작은 점 + 글
class _NotificationOffValue extends StatelessWidget {
  const _NotificationOffValue();

  static const _dotSize = 6.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: _dotSize.w,
          height: _dotSize.w,
          decoration: BoxDecoration(
            color: colors.highlightBorder,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: context.space.xs.w / 2),
        Text(
          context.l10n.notificationOffValue,
          style: context.typo.settingsTileLabel.copyWith(
            color: colors.highlightBorder,
          ),
        ),
      ],
    );
  }
}

/// 이룸이 칭찬 소리 켜기/끄기 줄 (#777).
class _PraiseSoundTile extends ConsumerWidget {
  const _PraiseSoundTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsSwitchTile(
      isInCard: true,
      label: context.l10n.guardianSettingsPraiseSound,
      leadingIllustrationAsset: AppAssets.featureIconPraiseSound,
      value: ref.watch(childPraiseSoundOnProvider),
      onChanged: (on) => ref.read(childPraiseSoundOnProvider.notifier).set(on),
    );
  }
}

/// 카드 느리게 읽기 줄. 고르면 그 속도로 한 문장 들려줌
class _SlowReadingTile extends ConsumerWidget {
  const _SlowReadingTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsSwitchTile(
      isInCard: true,
      label: context.l10n.settingsSlowReadingLabel,
      leadingIllustrationAsset: AppAssets.featureIconPraiseSound,
      value: ref.watch(childSlowReadingOnProvider),
      onChanged: (on) => chooseSlowReading(ref, on),
    );
  }
}

/// 이룸이 카드 진동 켜기/끄기 줄.
class _HapticTile extends ConsumerWidget {
  const _HapticTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsSwitchTile(
      isInCard: true,
      label: context.l10n.guardianSettingsHaptic,
      leadingIllustrationAsset: AppAssets.featureIconVibration,
      value: ref.watch(childHapticOnProvider),
      onChanged: (on) => ref.read(childHapticOnProvider.notifier).set(on),
    );
  }
}

/// 이룸이 일과 진행 화면 켜 두기 켜기/끄기 줄 (#970).
class _ScreenAwakeTile extends ConsumerWidget {
  const _ScreenAwakeTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsSwitchTile(
      isInCard: true,
      label: context.l10n.guardianSettingsScreenAwake,
      leadingIllustrationAsset: AppAssets.featureIconScreenAwake,
      value: ref.watch(childScreenAwakeOnProvider),
      onChanged: (on) => ref.read(childScreenAwakeOnProvider.notifier).set(on),
    );
  }
}
