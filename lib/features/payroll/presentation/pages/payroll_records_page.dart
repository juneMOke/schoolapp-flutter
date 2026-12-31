import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/book/payroll_book_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_records_screen.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/payroll_refresh_shortcut.dart';

/// RH · Paie ▸ Dossiers salariés : la paie et ses paiements, lus par deux cubits neufs
/// (factory : un par page).
class PayrollRecordsPage extends StatelessWidget {
  const PayrollRecordsPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<PayrollCubit>(create: (_) => getIt<PayrollCubit>()..load()),
      BlocProvider<PayrollBookCubit>(create: (_) => getIt<PayrollBookCubit>()),
    ],
    child: const PayrollRefreshShortcut(child: PayrollRecordsScreen()),
  );
}
