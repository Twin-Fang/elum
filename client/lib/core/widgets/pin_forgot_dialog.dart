import 'package:flutter/widgets.dart';

import '../l10n/l10n_context.dart';
import 'elum_dialog.dart';

/// 비밀암호 잊음: 안내 팝업 > 한 번 더 확인 > 로그인 화면(`Routes.loginPinRecovery`)
/// 여기서는 아무것도 지우지 않음. 로그인이 성공해야 암호를 지우고 새로 만듦 (#1632)
/// true = 두 번 모두 다시 로그인 고름 (닫기·바깥은 false)
Future<bool> confirmPinForgotRelogin(BuildContext context) async {
  final l10n = context.l10n;
  if (!await _askRelogin(context, l10n.pinForgotTitle, l10n.pinForgotMessage)) return false;
  if (!context.mounted) return false;
  return _askRelogin(context, l10n.pinForgotConfirmTitle, l10n.pinForgotConfirmMessage);
}

Future<bool> _askRelogin(BuildContext context, String title, String message) async {
  final l10n = context.l10n;
  final isReloginChosen = await showElumDialog<bool>(
    context: context,
    title: title,
    message: message,
    barrierDismissible: true,
    actions: [
      ElumDialogAction(label: l10n.commonClose, value: false, tone: ElumDialogTone.neutral),
      ElumDialogAction(label: l10n.pinForgotRelogin, value: true),
    ],
  );
  return isReloginChosen ?? false;
}
