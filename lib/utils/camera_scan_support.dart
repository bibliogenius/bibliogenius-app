import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/cupertino.dart' show CupertinoIcons;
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

/// Announces what the scan screen will show: the camera, read for a book's
/// barcode, or a field to type the ISBN in. Material has no plain barcode,
/// only a handheld reader.
IconData get scanEntryIcon =>
    cameraScanSupported ? CupertinoIcons.barcode : Icons.keyboard_outlined;
