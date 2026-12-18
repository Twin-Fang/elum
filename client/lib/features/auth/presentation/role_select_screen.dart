import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/elum_button.dart';
import '../../../core/widgets/elum_state_icon.dart';
import '../../../core/widgets/elum_toast.dart';
import '../../../core/widgets/app_shake.dart';
import '../../../core/widgets/elum_header.dart';
import '../../../core/widgets/elum_choice_card.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../../core/widgets/selectable_group.dart';
import '../domain/app_role.dart';
import '../../../core/router/pop_or_home.dart';
import '../application/role_select_controller.dart';
import '../../../core/router/routes.dart';
import '../../../core/logger/app_logger.dart';

/// 역할 선택 (Figma `732:5176`·`732:5258`).
///
/// 약관 동의 뒤, 보호자와 이룸이가 갈라지는 지점이다. 로그인·약관은 이룸이도
/// 똑같이 거친다 — 약관 동의는 법적 요건이라 예외가 없다.
///
/// ## 누르면 바로 넘어가지 않는다
///
/// **고르기와 확정이 나뉜다** — 카드를 누르면 선택만 되고 `다음`을 눌러야 이동한다.
/// 한 번 고르면 온보딩 경로가 갈리는 화면이라, 잘못 눌렀을 때 되돌릴 여지를 둔다.
///
/// ## `isElumiDevice`를 여기서 세우지 않는다
///
/// 세션이 없을 때 이룸이 휴대폰을 연결 화면으로 보내는 라우터 가드가
/// 곧바로 다시 잡아가 **뒤로가기가 막힌다.** 그 값은 연결에 성공한 순간에만 선다.
class RoleSelectScreen extends ConsumerStatefulWidget {
  const RoleSelectScreen({super.key});

  @override
  ConsumerState<RoleSelectScreen> createState() => _RoleSelectScreenState();
}

class _RoleSelectScreenState extends ConsumerState<RoleSelectScreen> {
  /// Figma 카드 y차(391-279=112)에서 카드 높이(96)를 뺀 값
  static const _cardGap = 16.0;

  /// 부제 하단(227) → 첫 카드(279)
  static const _headerToCards = 52.0;

  AppRole? _selected;

  /// 고르지 않고 `다음`을 누른 횟수 (카드를 흔들어 고를 곳을 알림)
  int _missingChoiceCount = 0;

  void _onNextWithoutChoice() {
    setState(() => _missingChoiceCount++);
    showElumToast(context, context.l10n.onboardingChooseOneToast, state: ElumStateKind.info);
  }

  Future<void> _submit() async {
    final role = _selected;
    if (role == null) return;

    // 저장이 실패해도 화면을 멈추지 않는다. 다음에 다시 물으면 될 뿐이다.
    try {
      await ref.read(roleSelectControllerProvider).selectRole(role.storageValue);
    } catch (e, stack) {
      AppLogger.error('[role select] role save failed', e, stack);
    }
    if (!mounted) return;

    switch (role) {
      // 양쪽 다 push다. 잘못 고른 사람이 **어느 쪽으로 갔든** 뒤로 돌아와야 한다.
      // go로 갈아끼우면 스택이 없어 pop이 실패한다.
      // 보호자는 설정을 시작하기 전에 설계 원리 소개 한 장 (#1277)
      case AppRole.guardian:
        context.push(Routes.onboardingAbaIntro);
      case AppRole.elumi:
        context.push(Routes.linkEnter);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElumScaffold(
      // 약관에서 왔으므로 돌아갈 곳이 있다. 스택이 없으면 버튼을 그리지 않는다.
      onBack: context.canPop() ? context.popOrHome : null,
      bottomButton: ElumButton(
        label: context.l10n.commonNext,
        onPressed: _selected != null ? _submit : null,
        onPressedWhileDisabled: _onNextWithoutChoice,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElumHeader(
              // `기기`는 시안 그대로 (이룸이는 태블릿도 씀, 2026-10-19 합의)
              title: context.l10n.roleSelectTitle,
              // `모드`는 시안 그대로 둔다. 널리 쓰이는 말이고, 시안을 고치면
              // 디자이너와 화면이 어긋나 매번 대조해야 한다.
              description: context.l10n.roleSelectDescription,
              hasBackButton: context.canPop(),
              shouldRevealOnEnter: true,
            ),
            SizedBox(height: _headerToCards.h),
            // 둘 중 하나 (낭독기: 라디오 · 제목과 설명). 제목 색: 보호자 민트, 이룸이 주황
            AppShake(
              trigger: _missingChoiceCount,
              child: SelectableGroup<AppRole>(
              items: AppRole.values,
              selected: {?_selected},
              allowDeselect: false,
              asRadio: true,
              gap: _cardGap.h,
              onChanged: (next) {
                if (next.isNotEmpty) setState(() => _selected = next.first);
              },
              semanticLabelOf: (role) => '${role.label}, ${role.description}',
              itemBuilder: (context, role, isSelected) => ElumChoiceCard(
                highlightedWord: role.roleWord,
                titleSuffix: role.labelSuffix,
                description: role.description,
                highlightColor: switch (role) {
                  AppRole.guardian => context.colors.checkDone,
                  AppRole.elumi => context.colors.roleElumi,
                },
                isSelected: isSelected,
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
