import 'dart:io';

import 'package:material_ui/material_ui.dart';

const bool canReadDevicePaths = true;
bool get isLinuxHost => Platform.isLinux;
bool get isWindowsHost => Platform.isWindows;

ImageProvider? devicePathImage(String path) {
  if (path.isEmpty) return null;
  final f = File(path);
  if (!f.existsSync()) return null;
  return FileImage(f);
}
