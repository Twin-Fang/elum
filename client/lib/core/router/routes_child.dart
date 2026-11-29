import 'package:go_router/go_router.dart';

import '../../features/child/presentation/child_home_screen.dart';
import '../../features/child/presentation/child_routine_detail_screen.dart';
import '../../features/child/presentation/child_stars_screen.dart';
import '../../features/child/presentation/mode_switch_screen.dart';
import '../../features/child/presentation/reward_screen.dart';
import '../../features/child/presentation/routine_done_screen.dart';
import '../../features/child/presentation/widgets/child_night_sky_backdrop.dart';
import '../../features/link/presentation/elumi_settings_screen.dart';
import '../../features/notification/presentation/elumi_home_launcher.dart';
import '../../shared/models/routine.dart';
import '../layout/adaptive_page_frame.dart';
import '../layout/screen_layout_kind.dart';
import 'app_transitions.dart';
import 'routes.dart';

/// 이룸이 화면과 화면 전환.
List<RouteBase> childRoutes() => [
  // --- 아동 모드 ---
  GoRoute(
    path: Routes.child,
    // 홈이 태블릿 구성(가운데 열·가로 두 칸)을 직접 정한다
    // 업데이트 권유는 이 자리에서만 (일과 진행 화면에는 띄우지 않음)
    // 보호자 화면 · 시작 화면에서 넘어오는 맥락 전환이라 fade (motion.md "시작 화면 → 홈")
    pageBuilder: (context, state) => fadePage(
      state,
      const ElumiHomeLauncher(child: ChildHomeScreen()),
      layoutKind: ScreenLayoutKind.adaptive,
    ),
  ),
  GoRoute(
    path: Routes.childRoutineDetail,
    // 상세 화면 진입이라 수평 슬라이드 (motion.md). 400ms 라 이룸이 300 이상 규칙도 지킨다
    pageBuilder: (context, state) {
      // extra 없이 들어오면(딥링크 등) 보여줄 일과가 없다 — 홈으로 돌린다.
      // 카드 크기·체크 버튼 자리를 화면이 태블릿에 맞게 직접 정한다
      final routine = state.extra;
      return slidePage(
        state,
        routine is Routine
            ? ChildRoutineDetailScreen(routine: routine)
            : const ChildHomeScreen(),
        layoutKind: ScreenLayoutKind.adaptive,
      );
    },
  ),
  // 이룸이 설정: 하위 화면이라 수평 슬라이드 (밤하늘 배경인 별 · 보상 · 완료 화면만 fade)
  GoRoute(
    path: Routes.childSettings,
    pageBuilder: (context, state) =>
        slidePage(state, const ElumiSettingsScreen()),
  ),
  GoRoute(
    path: Routes.childStars,
    pageBuilder: (context, state) =>
        // 태블릿에서 폰 비율 열 바깥도 같은 밤하늘로 채운다
        fadePage(
          state,
          const ChildStarsScreen(),
          backdrop: const ChildNightSkyBackdrop(hasStarField: true),
        ),
  ),
  GoRoute(
    path: Routes.childReward,
    // 보상은 `extra`로 온다. 개발자 도구로 직접 들어오면 null이라
    // 별 연출만 돈다 — 그 자체가 보상 없이 끝낸 모습이라 맞다.
    pageBuilder: (context, state) => fadePage(
      state,
      backdrop: const ChildNightSkyBackdrop(hasStarField: true),
      RewardScreen(
        reward: state.extra is ({String emoji, String text})
            ? state.extra! as ({String emoji, String text})
            : null,
      ),
    ),
  ),
  GoRoute(
    path: Routes.childRoutineDone,
    // 보상은 `extra`로 온다. 없으면(개발자 도구로 직접 들어온 경우 포함) 칩 없이 그린다.
    pageBuilder: (context, state) => fadePage(
      state,
      backdrop: const ChildNightSkyBackdrop(
        sky: ChildNightSky.routineDone,
        hasStarField: true,
      ),
      RoutineDoneScreen(
        reward: state.extra is ({String emoji, String text})
            ? state.extra! as ({String emoji, String text})
            : null,
      ),
    ),
  ),
  GoRoute(
    path: Routes.modeSwitch,
    pageBuilder: (context, state) => slidePage(
      state,
      ModeSwitchScreen(
        target: ModeSwitchTarget.fromName(state.uri.queryParameters['to']),
      ),
    ),
  ),
];
