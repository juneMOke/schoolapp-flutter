import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_page_size_picker.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_pager.dart';

/// Dix lignes par page ; sans pied tant qu'une page suffit (R12).
class PayrollDashPager extends StatelessWidget {
  final int total;

  /// Ce que la liste répond : une question neuve revient à la page 1.
  final Object? question;
  final Widget Function(int from, int to) builder;

  const PayrollDashPager({
    super.key,
    required this.total,
    required this.question,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) => total <= HrPageSizePicker.sizes.first
      ? builder(0, total)
      : DashPager(total: total, question: question, builder: builder);
}
