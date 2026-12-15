import 'package:tidyalo/services/feedback.dart';

Future<void> testExecutable(Future<void> Function() testMain) async {
  AudioService.instance.platformEnabled = false;
  Haptics.platformEnabled = false;
  Motion.ambient = false;
  await testMain();
}
