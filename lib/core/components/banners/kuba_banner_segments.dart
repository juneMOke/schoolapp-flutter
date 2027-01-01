import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Les onglets de période posés sur un bandeau kuba (Finances, Boutique).
const kubaBannerSegments = SegmentedTabFilterStyle(
  backgroundColor: AppColors.enrollmentBannerTabTray,
  borderColor: AppColors.calendarBannerTileBorder,
  borderRadius: AppDimensions.enrollmentDashboardTabsRadius,
  containerPadding: EdgeInsets.all(AppSpacing.xs),
  containerHeight: null,
  itemHeight: AppDimensions.enrollmentDashboardTabMinHeight,
  itemBorderRadius: AppDimensions.enrollmentDashboardTabRadius,
  selectedBackgroundColor: AppColors.blancCasse,
  selectedForegroundColor: AppColors.bleuProfond,
  unselectedForegroundColor: AppColors.kubaBannerOn,
  selectedShadow: [],
  minimumTapTarget: AppDimensions.minTouchTarget,
);
