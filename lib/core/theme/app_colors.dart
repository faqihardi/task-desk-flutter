import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

class AppColors {
  static const seed = Color(0xFF00438F);

  // [container, on] per brightness
  static const _status = {
    AppConstants.sOpen: [
      Color(0xFFD9E4FF),
      Color(0xFF00438F),
      Color(0xFF005CB8),
      Color(0xFFD2E4FF),
    ],
    AppConstants.sInProgress: [
      Color(0xFFFFE8D0),
      Color(0xFF7A4300),
      Color(0xFF5C3A00),
      Color(0xFFFFB77C),
    ],
    AppConstants.sWaitingInfo: [
      Color(0xFFFFF6C2),
      Color(0xFF5D4800),
      Color(0xFF463600),
      Color(0xFFFFE082),
    ],
    AppConstants.sResolved: [
      Color(0xFFD6F5D0),
      Color(0xFF005207),
      Color(0xFF00730F),
      Color(0xFF96F790),
    ],
    AppConstants.sClosed: [
      Color(0xFFE2E2E9),
      Color(0xFF44464F),
      Color(0xFF44464F),
      Color(0xFFC6C6D0),
    ],
  };

  static Color statusContainer(String s, Brightness b) =>
      (_status[s] ?? _status[AppConstants.sOpen]!)[b == Brightness.light
          ? 0
          : 2];
  static Color statusOn(String s, Brightness b) =>
      (_status[s] ?? _status[AppConstants.sOpen]!)[b == Brightness.light
          ? 1
          : 3];

  static const _priority = {
    AppConstants.pLow: Color(0xFF4CAF50),
    AppConstants.pMedium: Color(0xFFFF9800),
    AppConstants.pHigh: Color(0xFFF44336),
    AppConstants.pUrgent: Color(0xFFB71C1C),
  };
  static Color priority(String p) => _priority[p] ?? const Color(0xFF9E9E9E);
}
