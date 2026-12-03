import 'package:material_ui/material_ui.dart';

/// Web: there is no local filesystem, so nothing is readable by path.
const bool canReadDevicePaths = false;
const bool isLinuxHost = false;
const bool isWindowsHost = false;

ImageProvider? devicePathImage(String path) => null;
