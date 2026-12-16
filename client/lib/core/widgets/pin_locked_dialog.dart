import 'package:flutter/widgets.dart';

import '../l10n/l10n_context.dart';
import '../storage/guardian_lock_store.dart';
import 'show_failure.dart';

/// 비밀암호 잠김 안내: 이유(5번 틀림) + 남은 시간 (#1632)
Future<void> showPinLocked(BuildContext context, GuardianPinLocked locked) => showFailureMessage(
  context,
  sentence: context.l10n.pinLockedSentence(locked.remainingMinutes),
  code: 'E-PIN-LOCKED',
);
