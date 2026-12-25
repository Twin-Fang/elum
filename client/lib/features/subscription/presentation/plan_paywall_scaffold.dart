import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../application/plan_purchase_notifier.dart';
import '../../../core/widgets/elum_circle_icon_button.dart';

/// 요금제 화면 틀 (폰 시트 · 태블릿 카드 공통): 스크롤 내용 + 오른쪽 위 ✕ + (있으면) 바닥에 고정한 결제 버튼
///
/// 결제 진행 중에는 ✕·뒤로가기·바깥 누르기로 닫지 않음. 버튼이 늘 보여 큰 글자에서도 결제·닫기 길이 남음 (#1167)
/// 스크롤되면 위쪽에 배경색 띠를 깔아 내용이 손잡이·✕ 밑으로 흐려지며 사라지게 함 (#1265)
class PlanPaywallScaffold extends ConsumerStatefulWidget {
  const PlanPaywallScaffold({super.key, required this.content, this.footer});

  /// 스크롤되는 내용 (맨 위는 ✕ 자리를 비워 둠)
  final Widget content;

  /// 바닥 고정 (결제 버튼 + 한 줄). null 이면 없음 (결제 단계 안내)
  final Widget? footer;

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

  bool _onScroll(ScrollNotification notification) {
    final isScrolled = notification.metrics.pixels > 0;
    if (isScrolled != _isScrolled) setState(() => _isScrolled = isScrolled);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = ref.watch(planPurchaseStateProvider.select((state) => state.isBusy));
    final footer = widget.footer;
    final background = context.colors.background;
    // 위쪽 띠: ✕ 아래 끝까지는 불투명 (글자가 ✕ 에 잘려 보이지 않게) + 흐려지는 구간
    final opaqueHeight = PlanPaywallScaffold._closeInset.h + ElumCircleIconButton.diameter.w;
    final fadeHeight = opaqueHeight + _topFadeLength.h;
    return PopScope(
      canPop: !isBusy,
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
                  child: _closeButton(context, isEnabled: !isBusy),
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
