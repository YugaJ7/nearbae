/// Component sizes and layout limits (SPEC §9.5, §9.7, §0.3).
abstract final class NbSizes {
  /// Minimum tap target (accessibility, §0.3).
  static const double minTapTarget = 48;

  static const double buttonHeight = 52;
  static const double chipHeight = 48;
  static const double inputHeight = 52;

  /// Visual box size of an NbCheckbox inside its 48 px tap target.
  static const double checkbox = 24;

  /// Diameter of an inactive NbPageDots dot and height of the active pill.
  static const double pageDotSize = 8;

  /// Width of the active NbPageDots pill.
  static const double pageDotActiveWidth = 24;

  static const double avatarSm = 32;
  static const double avatarMd = 42;
  static const double avatarLg = 48;

  /// Diameter of the 60-second request countdown.
  static const double countdownRing = 80;
  static const double avatarXl = 64;

  static const double iconSm = 20;
  static const double iconMd = 24;
  static const double iconStroke = 1.8;

  /// Stroke weight used in onboarding illustrations (matches 4 px at 2x).
  static const double illustrationStroke = 2;

  /// Width of the keyboard focus ring on interactive controls.
  static const double focusRingWidth = 2;

  /// Square dimension of an NbIconBadge.
  static const double iconBadge = 56;

  /// Icon container size on StateScreen.
  static const double stateIconTile = 64;

  /// Minimum height of an NbToast.
  static const double toastMinHeight = 56;

  /// Default height of an NbSkeleton line.
  static const double skeletonHeight = 16;

  /// Height of an NbSkeleton title/heading line.
  static const double skeletonTitleHeight = 18;

  /// Relative width factors for placeholder skeleton text lines.
  static const double skeletonTitleWidthFactor = 0.55;
  static const double skeletonSubtitleWidthFactor = 0.8;

  /// Default height of an NbMapCard (Set your location).
  static const double mapCardHeight = 196;

  /// Compact height of an NbMapCard (Request a new circle).
  static const double mapCardCompactHeight = 130;

  /// Smallest logo size allowed by the brand rules (§10).
  static const double logoMin = 24;

  /// Content max width on medium/expanded windows (§9.7).
  static const double contentMaxWidth = 480;

  /// Window-class breakpoints (§9.7).
  static const double breakpointMedium = 600;
  static const double breakpointExpanded = 840;

  /// System text scale is clamped to this range (§9.2).
  static const double minTextScale = 0.9;
  static const double maxTextScale = 1.3;
}
