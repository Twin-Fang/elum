import 'package:flutter/widgets.dart';

import '../../../shared/models/character.dart';
import '../../../shared/models/image_style.dart';
import '../presentation/widgets/elumi_choice_sheets.dart';

/// 다른 기능이 그림 방식 고르기를 쓰는 입구 (presentation 을 직접 알지 않게, tool/check_layer_imports.dart)
/// 시트(일과 만들기 알약), 목록 부품(보호자 설정, 온보딩), 바꾸기 요약(보호자 설정, #1541)
export '../presentation/widgets/image_style_change_summary.dart'
    show ImageStyleChangeSummary;
export '../presentation/widgets/image_style_choice_list.dart'
    show ImageStyleChoiceList;

/// 그림 방식 시트 > 확인한 방식 (닫았으면 null) (#1287 일과 만들기 알약)
Future<ImageStyle?> openImageStyleSheet(
  BuildContext context, {
  required ImageStyle current,
  required CardCharacter character,
}) => showElumiImageStyleSheet(context, current: current, character: character);
