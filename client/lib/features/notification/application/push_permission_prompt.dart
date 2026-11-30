import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/storage/local_storage.dart';
import '../../../core/widgets/elum_state_icon.dart';
import '../../../core/widgets/elum_toast.dart';
import '../../../core/widgets/notification_settings_guide_sheet.dart';
import '../../../core/widgets/push_permission_sheet.dart';
import '../data/notification_permission_gate.dart';
import '../data/push_messaging_client.dart';
import '../domain/push_permission_status.dart';
import 'push_token_registrar.dart';

final pushPermissionPromptProvider = Provider<PushPermissionPrompt>(
  PushPermissionPrompt.new,
);

/// 알림 권한 요청 한 곳: 안내 시트·창(홈 첫 진입·업데이트 뒤 한 번, 코치마크 전) + 안내 시트(첫 일과를 보낸 뒤 한 번) + 꺼진 기기에 다시 권하기(7일마다, 거부 기기는 설정 안내) + 켜기 버튼 공통
/// 요청은 모두 [PushMessagingClient] 한 경로 (iOS APNs 등록이 함께 일어남)
class PushPermissionPrompt {
  PushPermissionPrompt(this._ref);

  final Ref _ref;

  /// 꺼진 기기에 다시 권하는 간격 (일)
  static const nudgeIntervalDays = 7;

  /// 안내 시트가 떠 있는 동안 두 번째 호출 무시
  bool _isAsking = false;

  PushMessagingClient get _client => _ref.read(pushMessagingClientProvider);

  LocalStorage get _storage => _ref.read(localStorageProvider);

  /// 첫 일과를 보낸 직후: 한 번도 안 물었으면 안내 시트 > 시스템 권한 창 > 토큰 등록
  /// 이미 물었거나, 이룸이 기기이거나, 이미 허용·거부 상태면 시트 없이 정리만
  Future<void> maybeAsk(BuildContext context) async {
    if (_isAsking ||
        _storage.hasAskedPushPermission ||
        _storage.isElumiDevice) {
      return;
    }
    _isAsking = true;
    try {
      final status = await _readStatus();
      if (status == null) return; // 확인 실패: 플래그 없이 다음 기회에
      if (status != PushPermissionStatus.notDetermined) {
        // 허용이면 등록, 이미 거부했으면 시스템 창이 다시 뜨지 않으므로 안내 시트도 생략
        await _storage.setHasAskedPushPermission(true);
        if (status.isGranted) {
          await _ref.read(pushTokenRegistrarProvider).syncRegistration();
        }
        return;
      }
      // 화면 전환(홈 이동)이 끝난 뒤 띄움
      await WidgetsBinding.instance.endOfFrame;
      if (!context.mounted) return;
      final isAllowed = await showPushPermissionSheet(context);
      await _storage.setHasAskedPushPermission(true);
      // 다시 권하기가 7일 안에 또 뜨지 않게
      await _storage.setPushPermissionNudgedAt(DateTime.now());
      if (isAllowed != true) return; // 나중에·닫기: 플래그만
      final isGranted = await _requestAndRegister();
      if (isGranted == false && context.mounted) {
        // 본인이 거부한 것이라 오류 팝업이 아니라 안내 토스트
        AppLogger.info('[push] permission denied by user');
        showElumToast(context, context.l10n.pushPermissionDenied, state: ElumStateKind.info);
      }
    } catch (e, st) {
      AppLogger.error('push', e, st, {'step': 'maybeAsk'});
    } finally {
      _isAsking = false;
    }
  }

  /// 홈 진입 시: 허용이면 토큰 등록만, 꺼져 있고 마지막 안내 뒤 7일 지났으면 안내 시트 > 켜기 (거부 기기는 설정 안내)
  /// 보호자 기기가 이룸이 화면을 보여 주는 중이거나 다른 시트가 떠 있으면 띄우지 않음
  /// [isFirstAskOnly]: 처음 한 번만 권함 (이룸이 홈: 7일마다 다시 권하지 않고, 거부한 기기에 설정 안내를 띄우지 않음)
  Future<void> maybeNudge(BuildContext context, {bool isFirstAskOnly = false}) async {
    if (_isAsking) return;
    _isAsking = true;
    try {
      final status = await _readStatus();
      if (status == null) return; // 확인 실패: 다음 진입 때
      if (status.isGranted) {
        await _ref.read(pushTokenRegistrarProvider).syncRegistration();
        return;
      }
      if (!_isNudgeDue()) return;
      final hasNudgedBefore = _storage.pushPermissionNudgedAt != null;
      if (isFirstAskOnly &&
          (hasNudgedBefore || status == PushPermissionStatus.denied)) {
        return;
      }
      if (!context.mounted || ModalRoute.of(context)?.isCurrent == false) return;
      final isElumiDevice = _storage.isElumiDevice;
      final l10n = context.l10n;
      await _storage.setPushPermissionNudgedAt(DateTime.now());
      if (!context.mounted) return;
      // 이미 거부한 기기: 권유 시트 대신 설정에서 켜는 법 안내 한 장
      if (status == PushPermissionStatus.denied) {
        AppLogger.info('[push] nudge shown : elumi=$isElumiDevice status=${status.name} guide=settings');
        await _openSettingsWithGuide(context);
        return;
      }
      AppLogger.info('[push] nudge shown : elumi=$isElumiDevice status=${status.name}');
      final isAllowed = await showPushPermissionSheet(
        context,
        title: isElumiDevice ? l10n.pushPermissionElumiTitle : l10n.pushPermissionNudgeTitle,
        description: isElumiDevice ? l10n.pushPermissionElumiBody : l10n.pushPermissionNudgeBody,
        allowLabel: l10n.pushPermissionTurnOn,
      );
      if (isAllowed != true) return; // 나중에·닫기: 7일 뒤 다시
      await _storage.setHasAskedPushPermission(true);
      await _requestAndRegister();
    } catch (e, st) {
      AppLogger.error('push', e, st, {'step': 'maybeNudge'});
    } finally {
      _isAsking = false;
    }
  }

  /// 알림 켜기 안내(시트·창)를 띄울 차례인가: 보호자 기기 + 안 봤음 + 알림 꺼짐
  /// 권한 확인 실패는 false (안내 화면 없이 홈으로)
  Future<bool> shouldShowIntro() async {
    if (_storage.isElumiDevice || _storage.isPushPermissionIntroSeen) return false;
    final status = await _readStatus();
    return status != null && !status.isGranted;
  }

  /// 안내를 띄운 순간 기록: 다시 안 띄움 + 홈 다시 권하기 시트가 7일 동안 겹치지 않게
  Future<void> markIntroShown() async {
    try {
      await _storage.setPushPermissionIntroSeen(true);
      await _storage.setPushPermissionNudgedAt(DateTime.now());
    } catch (e, st) {
      AppLogger.error('push', e, st, {'step': 'markIntroShown'});
    }
  }

  // 마지막 안내(첫 일과 안내 포함) 뒤 7일 지났는가. 기록 없으면 바로
  bool _isNudgeDue() {
    final lastNudgedAt = _storage.pushPermissionNudgedAt;
    if (lastNudgedAt == null) return true;
    return DateTime.now().difference(lastNudgedAt) >= const Duration(days: nudgeIntervalDays);
  }

  /// 켜기 버튼 공통 (알림함·설정 띠, 알림 켜기 안내): 안 물었으면 시스템 권한 창, 거부했으면 설정 안내 > 기기 설정
  Future<void> turnOn(BuildContext context) async {
    if (await requestIfNeverAsked()) return;
    if (!context.mounted) return;
    await _openSettingsWithGuide(context);
  }

  // 거부한 기기: 설정에서 켜는 법 안내 > 설정 열기면 기기 설정 (돌아오면 토큰 등록)
  Future<void> _openSettingsWithGuide(BuildContext context) async {
    final isOpenChosen = await showNotificationSettingsGuideSheet(context);
    if (isOpenChosen != true) return; // 나중에·닫기
    _registerOnNextResume();
    await _ref.read(notificationPermissionGateProvider).openDeviceSettings();
  }

  // 기기 설정에서 돌아오면 한 번만 토큰 등록 (권한 조건은 registrar 가 확인)
  void _registerOnNextResume() {
    late final AppLifecycleListener listener;
    listener = AppLifecycleListener(
      onResume: () {
        listener.dispose();
        _ref.read(pushTokenRegistrarProvider).syncRegistration();
      },
    );
  }

  /// 알림 설정 화면의 안내 줄 버튼: 아직 한 번도 안 물은 기기면 시스템 창을 띄움
  /// 시스템 창을 띄웠으면 true, 이미 물었으면(거부 상태) false (호출부가 기기 설정을 엶)
  Future<bool> requestIfNeverAsked() async {
    final status = await _readStatus();
    if (status != PushPermissionStatus.notDetermined) return false;
    await _storage.setHasAskedPushPermission(true);
    await _requestAndRegister();
    return true;
  }

  /// 시스템 권한 창 > 허용이면 토큰 등록. 요청 자체가 실패하면 null
  Future<bool?> _requestAndRegister() async {
    try {
      final isGranted = await _client.requestPermission();
      if (isGranted) {
        await _ref.read(pushTokenRegistrarProvider).syncRegistration();
      }
      return isGranted;
    } catch (e, st) {
      AppLogger.error('push', e, st, {'step': 'requestPermission'});
      return null;
    }
  }

  Future<PushPermissionStatus?> _readStatus() async {
    try {
      return await _client.permissionStatus();
    } catch (e, st) {
      AppLogger.error('push', e, st, {'step': 'permissionStatus'});
      return null;
    }
  }
}
