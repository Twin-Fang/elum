import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../application/plan_purchase_notifier.dart';
import '../domain/plan_purchase_state.dart';
import '../../../core/widgets/elum_circle_icon_button.dart';

/// 요금제 화면 틀 (폰 시트 · 태블릿 카드 공통): 스크롤 내용 + 오른쪽 위 ✕ + (있으면) 바닥에 고정한 결제 버튼
///
/// 결제 진행 중에는 ✕·뒤로가기·바깥 누르기로 닫지 않음 (답 없이 [busyLockLimit] 이 지나면 닫기 허용). 버튼이 늘 보여 큰 글자에서도 결제·닫기 길이 남음 (#1167)
/// 스크롤되면 위쪽에 배경색 띠를 깔아 내용이 손잡이·✕ 밑으로 흐려지며 사라지게 함 (#1265)
class PlanPaywallScaffold extends ConsumerStatefulWidget {
  const PlanPaywallScaffold({super.key, required this.content, this.footer});

  /// 스크롤되는 내용 (맨 위는 ✕ 자리를 비워 둠)
  final Widget content;

  /// 바닥 고정 (결제 버튼 + 한 줄). null 이면 없음 (결제 단계 안내)
  final Widget? footer;

  /// 결제 중 상태가 이만큼 이어지면 스토어 답이 없는 것으로 보고 닫기를 다시 열어 줌 (#1808)
  static const busyLockLimit = Duration(seconds: 30);

  /// ✕: 위 12 · 오른쪽 12 · 원 32 · 아이콘 16
  static const _closeInset = 12.0;
  static const _closeIconSize = 30.0;

  @override
  ConsumerState<PlanPaywallScaffold> createState() => _PlanPaywallScaffoldState();
}

class _PlanPaywallScaffoldState extends ConsumerState<PlanPaywallScaffold> {
  /// 띠에서 ✕ 아래로 흐려지는 구간
  static const _topFadeLength = 16.0;

  /// 내용이 맨 위에서 내려갔는가 (맨 위면 머리 그림 배경을 가리지 않게 띠를 숨김)
  bool _isScrolled = false;

  Timer? _busyLockTimer;
  bool _isBusyLockExpired = false;

  @override
  void initState() {
    super.initState();
    // 결제 중인 채로 다시 열린 경우도 같은 시간 뒤 닫을 수 있게
    if (ref.read(planPurchaseStateProvider).isBusy) _startBusyLockTimer();
  }

  @override
  void dispose() {
    _busyLockTimer?.cancel();
    super.dispose();
  }

  void _startBusyLockTimer() {
    _busyLockTimer?.cancel();
    _busyLockTimer = Timer(PlanPaywallScaffold.busyLockLimit, () {
      if (mounted) setState(() => _isBusyLockExpired = true);
    });
  }

  /// 단계가 바뀔 때마다 새로 셈 (결제창 > 서버 확인은 각각 30초)
  void _onPhaseChanged(PlanPurchasePhase? previous, PlanPurchasePhase next) {
    _busyLockTimer?.cancel();
    if (_isBusyLockExpired) setState(() => _isBusyLockExpired = false);
    if (ref.read(planPurchaseStateProvider).isBusy) _startBusyLockTimer();
  }

  bool _onScroll(ScrollNotification notification) {
    final isScrolled = notification.metrics.pixels > 0;
    if (isScrolled != _isScrolled) setState(() => _isScrolled = isScrolled);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(planPurchaseStateProvider.select((state) => state.phase), _onPhaseChanged);
    final isBusy = ref.watch(planPurchaseStateProvider.select((state) => state.isBusy));
    final isLocked = isBusy && !_isBusyLockExpired;
    final footer = widget.footer;
    final background = context.colors.background;
    // 위쪽 띠: ✕ 아래 끝까지는 불투명 (글자가 ✕ 에 잘려 보이지 않게) + 흐려지는 구간
    final opaqueHeight = PlanPaywallScaffold._closeInset.h + ElumCircleIconButton.diameter.w;
    final fadeHeight = opaqueHeight + _topFadeLength.h;
    return PopScope(
      canPop: !isLocked,
      onPopInvokedWithResult: (didPop, _) {
        // 시간이 지난 뒤 닫은 것만 처음으로 (그 전에 밀어 닫으면 결제창 답을 계속 기다림)
        if (didPop && _isBusyLockExpired) {
          ref.read(planPurchaseStateProvider.notifier).apply(const PlanPurchaseEvent.purchaseAbandoned());
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: Stack(
              children: [
                NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: SingleChildScrollView(child: widget.content),
                ),
                // 위쪽 띠 (배경색 > 투명, 누르기는 통과)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _isScrolled ? 1 : 0,
                      duration: AppMotion.fast,
                      child: Container(
                        height: fadeHeight,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [background, background, background.withValues(alpha: 0)],
                            stops: [0, opaqueHeight / fadeHeight, 1],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: PlanPaywallScaffold._closeInset.h,
                  right: PlanPaywallScaffold._closeInset.w,
                  child: _closeButton(context, isEnabled: !isLocked),
                ),
              ],
            ),
          ),
          ?footer,
        ],
      ),
    );
  }

  Widget _closeButton(BuildContext context, {required bool isEnabled}) {
    final colors = context.colors;
    return ElumCircleIconButton(
      iconAsset: AppAssets.iconClose,
      iconSize: PlanPaywallScaffold._closeIconSize,
      semanticLabel: context.l10n.commonClose,
      onTap: isEnabled ? Navigator.of(context).pop : null,
      backgroundColor: colors.proPlanCloseFill,
    );
  }
}
