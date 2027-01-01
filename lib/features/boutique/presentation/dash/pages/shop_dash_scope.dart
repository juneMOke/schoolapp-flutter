import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_dashboard_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_journal_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/pages/shop_dash_page.dart';

/// L'entrée du sous-menu : la page et ses cubits, fermés avec elle.
class ShopDashScreen extends StatelessWidget {
  const ShopDashScreen({super.key});

  @override
  Widget build(BuildContext context) => TightTextTheme(
    child: MultiBlocProvider(
      providers: [
        BlocProvider<ShopDashboardCubit>(
          create: (_) => GetIt.instance<ShopDashboardCubit>(),
        ),
        BlocProvider<ShopJournalCubit>(
          create: (_) => GetIt.instance<ShopJournalCubit>(),
        ),
      ],
      child: const ShopDashPage(),
    ),
  );
}
