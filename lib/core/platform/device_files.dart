import 'package:material_ui/material_ui.dart';

import 'device_files_stub.dart'
    if (dart.library.io) 'device_files_io.dart' as impl;

/// Whether a device file path can be read here. False on the web, where
/// there is no local filesystem to read a picked file's path from.
bool get canReadDevicePaths => impl.canReadDevicePaths;

/// Whether the host OS is Linux (always false on the web).
bool get isLinuxHost => impl.isLinuxHost;

/// Whether the host OS is Windows (always false on the web).
bool get isWindowsHost => impl.isWindowsHost;

/// Image for a device path, or null when this platform cannot read paths
/// (the web) or the file is gone. Callers fall back to their placeholder.
ImageProvider? devicePathImage(String path) => impl.devicePathImage(path);
