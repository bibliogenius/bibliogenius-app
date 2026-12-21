import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';

/// Whether a live camera scanner can run here. `mobile_scanner` has no
/// Linux/Windows desktop backend: there, the scan screen asks for the ISBN
/// instead. Uses [defaultTargetPlatform] (not dart:io) to stay
/// web-compilable.
bool get cameraScanSupported =>
    kIsWeb ||
    switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.macOS => true,
      _ => false,
    };

/// Announces what the scan screen will show: the camera, or a field to type
/// the ISBN in.
IconData get scanEntryIcon =>
    cameraScanSupported ? Icons.qr_code_scanner : Icons.keyboard_outlined;
