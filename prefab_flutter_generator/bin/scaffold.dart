import 'dart:io';

import 'package:prefab_flutter_generator/src/scaffold/command.dart';

Future<void> main(List<String> args) async {
  exitCode = await runScaffoldCommand(args);
}
