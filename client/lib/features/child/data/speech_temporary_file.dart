import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../../../core/logger/app_logger.dart';

/// 메모리의 음성을 파일로만 재생하는 기기용 임시 파일 (앱 임시 폴더 안 전용 폴더)
/// 새로 쓸 때 폴더를 먼저 비움 > 남는 파일은 많아야 1개 (앱이 꺼져 남아도 다음에 지워짐)
class SpeechTemporaryFile {
  SpeechTemporaryFile({Future<Directory> Function()? temporaryDirectory})
      : _temporaryDirectory = temporaryDirectory ?? getTemporaryDirectory;

  final Future<Directory> Function() _temporaryDirectory;

  static const _directoryName = 'elum_remote_speech';

  /// 파일 이름 순번: 재생기가 같은 주소를 다시 읽지 않으므로 매번 다른 이름
  var _sequence = 0;

  Future<Directory> _directory() async =>
      Directory('${(await _temporaryDirectory()).path}/$_directoryName');

  Future<File> write(Uint8List bytes) async {
    await clear();
    final directory = await (await _directory()).create(recursive: true);
    return File('${directory.path}/speech_${_sequence++}.wav').writeAsBytes(bytes, flush: true);
  }

  /// 틀지 않게 된 파일 하나 지우기. 이미 지워졌으면 그대로
  Future<void> delete(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (e) {
      AppLogger.error('tts', '임시 음성 파일 지우기 실패: $e');
    }
  }

  /// 지우기 실패는 기록만 (다음 쓰기 때 다시 지움)
  Future<void> clear() async {
    try {
      final directory = await _directory();
      if (await directory.exists()) await directory.delete(recursive: true);
    } catch (e) {
      AppLogger.error('tts', '임시 음성 파일 지우기 실패: $e');
    }
  }
}
