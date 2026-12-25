import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/elum_bottom_sheet.dart';
import '../../../../core/widgets/elum_button.dart';
import '../../../../core/widgets/elum_sheet_frame.dart';
import '../../../../core/widgets/elum_secondary_button.dart';
import '../../../../core/widgets/elum_state_icon.dart';
import '../../../../core/widgets/elum_toast.dart';
import '../../../../core/widgets/pro_upsell_button.dart';
import '../../../../core/widgets/settings_group.dart';
import '../../../../core/widgets/settings_switch_tile.dart';
import '../../../../core/widgets/show_failure.dart';
import '../../../../shared/models/routine.dart';
import '../../../member/application/plan_access.dart';
import '../../../subscription/application/plan_paywall_entry.dart';
import '../../application/routine_schedule_controller.dart';
import '../../domain/routine_schedule.dart';
import 'routine_schedule_weekday_picker.dart';
import '../../../subscription/domain/plan_benefit.dart';

/// 반복 요일·시각 시트 (#782, #1080): 요일 고르기 > 시각 바퀴 > 이룸이 기기 알림 스위치 > 저장 / 반복 끄기
///
/// 이룸이 기기 알림이 꺼져 있거나 기기가 없으면 스위치 아래에 한 줄로 알린다. Pro 가 끝나 멈췄으면 그 사실과
/// 남아 있다는 것을 먼저 말하고, 저장은 막되 끄기는 둔다.
class RoutineScheduleSheet extends ConsumerStatefulWidget {
  const RoutineScheduleSheet({
    super.key,
    required this.routine,
    this.shouldReturnWithoutSaving = false,
    this.pickedSchedule,
  });

  final Routine routine;

  /// true: 서버에 저장하지 않고 고른 값을 돌려주며 닫음 (카드 확인의 예약 도구, 반복 끄기 대신 예약 안 하기)
  final bool shouldReturnWithoutSaving;

  /// 고르기만일 때 이 화면에서 앞서 고른 값 (시트를 다시 열면 그 값으로 시작, 있으면 예약 안 하기 버튼)
  final RoutineSchedule? pickedSchedule;

  /// 처음 열 때 (예약이 없을 때): 평일 오전 8시 — 등교 준비가 가장 흔하다
  static const defaultWeekdays = {1, 2, 3, 4, 5};
  static const defaultHour = 8;
  static const defaultMinute = 0;

  /// 시각 바퀴 높이 (알림 시트와 같은 값)
  static const pickerHeight = 180.0;

  static const saveButtonKey = ValueKey('routine.schedule.save');
  static const turnOffButtonKey = ValueKey('routine.schedule.turnOff');

  static Future<void> show(BuildContext context, Routine routine) =>
      showElumSheet<void>(
        context: context,
        // 가로 태블릿: 상세 옆 패널과 같은 자리에 겹쳐 열림 (닫으면 상세로, #1460)
        isSidePanelOnWideTablet: true,
        builder: (_) => RoutineScheduleSheet(routine: routine),
      );

  /// 요일·시각만 고르기 결과 3가지: 고른 반복 / (schedule: null) 예약 안 하기 / null 그냥 닫음 (저장은 부르는 쪽이 일과 저장 뒤에)
  static Future<RoutineSchedulePick?> pick(
    BuildContext context,
    Routine routine, {
    RoutineSchedule? pickedSchedule,
  }) => showElumSheet<RoutineSchedulePick>(
    context: context,
    isSidePanelOnWideTablet: true,
    builder: (_) => RoutineScheduleSheet(
      routine: routine,
      shouldReturnWithoutSaving: true,
      pickedSchedule: pickedSchedule,
    ),
  );

  @override
  ConsumerState<RoutineScheduleSheet> createState() =>
      _RoutineScheduleSheetState();
}

class _RoutineScheduleSheetState extends ConsumerState<RoutineScheduleSheet> {
  late final RoutineSchedule? _existing = ref.read(
    routineScheduleOfProvider(widget.routine.id),
  );

  /// 처음 보일 값: 이 화면에서 앞서 고른 값 > 저장된 반복 > 기본값
  late final RoutineSchedule? _initial = widget.pickedSchedule ?? _existing;

  late final Set<int> _weekdays = {
    ...(_initial?.weekdays ?? RoutineScheduleSheet.defaultWeekdays),
  };
  late int _hour = _initial?.hour ?? RoutineScheduleSheet.defaultHour;
  late int _minute = _initial?.minute ?? RoutineScheduleSheet.defaultMinute;
  late bool _isNotifyEnabled = _initial?.isNotifyEnabled ?? true;
  var _isSaving = false;

  void _toggleWeekday(int weekday) => setState(() {
    if (!_weekdays.remove(weekday)) _weekdays.add(weekday);
  });

  /// 저장: (고르기만이면 값 들고 닫기) 서버 저장 > 토스트·닫기 / 실패 팝업(코드) — 시트는 닫지 않고 고른 값을 둔다
  Future<void> _save() async {
    final schedule = RoutineSchedule(
      routineId: widget.routine.id,
      weekdays: {..._weekdays},
      hour: _hour,
      minute: _minute,
      isNotifyEnabled: _isNotifyEnabled,
    );
    // 고르기만: 저장 없이 고른 값 들고 닫기
    if (widget.shouldReturnWithoutSaving) {
      Navigator.of(context).pop<RoutineSchedulePick>((schedule: schedule));
      return;
    }
    setState(() => _isSaving = true);
    final failure = await ref.read(routineScheduleControllerProvider).save(schedule);
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (failure != null) {
      await _showFailure(failure);
      return;
    }
    showElumToast(
      context,
      context.l10n.routineScheduleSavedToast,
      state: ElumStateKind.success,
    );
    Navigator.of(context).pop();
  }

  /// 끄기: 요금제와 무관하게 언제나 된다
  Future<void> _turnOff() async {
    setState(() => _isSaving = true);
    final failure = await ref
        .read(routineScheduleControllerProvider)
        .turnOff(widget.routine.id);
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (failure != null) {
      await _showFailure(failure);
      return;
    }
    showElumToast(
      context,
      context.l10n.routineScheduleTurnedOffToast,
      state: ElumStateKind.success,
    );
    Navigator.of(context).pop();
  }

  Future<void> _showFailure(Object failure) => showRoutineScheduleSaveFailure(context, ref, failure);

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final colors = context.colors;
    final typo = context.typo;
    final l10n = context.l10n;
    final access = ref.watch(planAccessProvider);
    final canSchedule = access.canScheduleRoutines;
    // Free · 판매 중 · Pro 가 반복 일과를 줌: 저장이 꺼진 이유 + Pro 입구 (아니면 권유하지 않음)
    final shouldShowProNote = access.shouldShowTeaserFor(PlanBenefit.routineSchedule);
    final proActions = watchProUpsellActions(context, ref, highlight: PlanBenefit.routineSchedule);
    final elumiNotification =
        ref.watch(routineSchedulePlanProvider).value?.elumiNotification ??
        ElumiNotificationState.on;
    final hasNoWeekday = _weekdays.isEmpty;
    final isPaused = _existing?.isPaused ?? false;

    final noteStyle = typo.routineTileMeta.copyWith(
      color: colors.routineTileLabel,
    );

    // 틀: 제목(+ Free 면 PRO 배지) > 설명(+ Pro 안내) > (멈춤 안내) > 요일 > 시각 바퀴 > 알림 스위치(+ 기기 상태) > 저장 또는 Pro 버튼 > (있으면) 반복 끄기
    return ElumSheetFrame(
      title: l10n.routineScheduleSheetTitle,
      shouldShowProBadgeOnTitle: shouldShowProNote,
      // Pro 전용인 것을 고르기 전에 먼저 알림 (맨 아래에 두면 다 고른 뒤에야 보임)
      description: shouldShowProNote
          ? '${l10n.routineScheduleSheetBody}\n${l10n.routineScheduleProNote}'
          : l10n.routineScheduleSheetBody,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isPaused) ...[
            Text(l10n.routineSchedulePausedNote, style: noteStyle),
            SizedBox(height: space.md.h),
          ],
          RoutineScheduleWeekdayPicker(
            selectedWeekdays: _weekdays,
            onToggle: _isSaving ? null : _toggleWeekday,
          ),
          SizedBox(height: space.md.h),
          SizedBox(
            height: RoutineScheduleSheet.pickerHeight.h,
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.time,
              initialDateTime: DateTime(2000, 1, 1, _hour, _minute),
              onDateTimeChanged: (value) => setState(() {
                _hour = value.hour;
                _minute = value.minute;
              }),
            ),
          ),
          SizedBox(height: space.md.h),
          SettingsGroup(
            footer: switch (elumiNotification) {
              ElumiNotificationState.off when _isNotifyEnabled =>
                '${l10n.routineScheduleElumiNotificationOff}\n'
                    '${l10n.routineScheduleElumiNotificationOffHint}',
              ElumiNotificationState.noDevice when _isNotifyEnabled =>
                l10n.routineScheduleElumiNoDevice,
              _ => null,
            },
            children: [
              SettingsSwitchTile(
                label: l10n.routineScheduleNotifyElumi,
                value: _isNotifyEnabled,
                onChanged: (isOn) => setState(() => _isNotifyEnabled = isOn),
              ),
            ],
          ),
          // 본문 > 아래 버튼: 시트 표준 40
          SizedBox(height: ElumSheetFrame.bodyToButton.h),
          if (!shouldShowProNote && hasNoWeekday) ...[
            Text(
              l10n.routineSchedulePickDayHint,
              textAlign: TextAlign.center,
              style: noteStyle,
            ),
            SizedBox(height: space.xs.h),
          ],
          // Free · 판매 중이면 저장 자리에 공통 Pro 버튼 (그 혜택을 위로 올린 요금제 화면), 아니면 저장
          if (shouldShowProNote)
            ProUpsellButton(
              style: ProUpsellStyle.filled,
              freeTrialLabel: proActions.freeTrialLabel,
              onTap: _isSaving ? null : proActions.onStart,
            )
          else
            ElumButton(
              key: RoutineScheduleSheet.saveButtonKey,
              label: widget.shouldReturnWithoutSaving ? l10n.routineSchedulePickDone : l10n.routineScheduleSave,
              loading: _isSaving,
              onPressed: _isSaving || hasNoWeekday || !canSchedule ? null : _save,
            ),
          if (_existing != null && !widget.shouldReturnWithoutSaving) ...[
            SizedBox(height: space.xs.h),
            ElumSecondaryButton(
              key: RoutineScheduleSheet.turnOffButtonKey,
              label: l10n.routineScheduleTurnOff,
              onTap: _isSaving ? null : _turnOff,
            ),
          ],
          // 고르기만: 앞서 고른 예약을 빼고 닫기 (서버는 건드리지 않음)
          if (widget.shouldReturnWithoutSaving && widget.pickedSchedule != null) ...[
            SizedBox(height: space.xs.h),
            ElumSecondaryButton(
              label: l10n.routineSchedulePickClear,
              onTap: () => Navigator.of(context).pop<RoutineSchedulePick>((schedule: null)),
            ),
          ],
        ],
      ),
    );
  }
}

/// 고르기만 시트 결과: 고른 반복, 또는 null(예약 안 하기)
typedef RoutineSchedulePick = ({RoutineSchedule? schedule});

/// 반복 저장 실패 팝업 (서버 Pro 거절이면 실패 대신 Pro 안내) · 반복 시트와 카드 확인 예약 보내기 공통
Future<void> showRoutineScheduleSaveFailure(BuildContext context, WidgetRef ref, Object failure) async {
  if (await handleProOnlyRejection(context, ref, failure)) return;
  if (!context.mounted) return;
  await showFailure(
    context,
    failure,
    title: context.l10n.routineScheduleSaveFailedTitle,
    fallback: context.l10n.routineScheduleSaveFailedFallback,
    fallbackCode: 'E-SCHEDULE',
  );
}
