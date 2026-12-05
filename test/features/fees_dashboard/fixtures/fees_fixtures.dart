import 'dart:convert';
import 'dart:io';

import 'package:school_app_flutter/features/fees_dashboard/data/fees_dashboard_wire.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_dashboard.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_page.dart';

/// Les chiffres de la maquette (samedi 5 septembre 2026 : 4 281 $ et
/// 8 732 500 FC, 63 reçus), au format du contrat back — décodés par le vrai
/// décodeur. La liste porte un paiement mixte (deux lignes, même numéro), une
/// part non ventilée, un rattrapage sans pièce et un élève non affecté.
const _dir = 'test/features/fees_dashboard/fixtures';

Map<String, dynamic> feesDashboardJson() =>
    jsonDecode(File('$_dir/fees_dashboard.json').readAsStringSync())
        as Map<String, dynamic>;

Map<String, dynamic> feesPaymentsJson() =>
    jsonDecode(File('$_dir/fees_payments.json').readAsStringSync())
        as Map<String, dynamic>;

FeesDashboard feesDashboardFixture() =>
    FeesDashboardWire.dashboard(feesDashboardJson());

FeesPaymentsPage feesPaymentsFixture() =>
    FeesDashboardWire.paymentsPage(feesPaymentsJson());
