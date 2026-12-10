import 'dart:convert';
import 'dart:io';

/// Les réponses du contrat RESULTATS_CLASSE (§3, §4), lues depuis le disque.
Map<String, dynamic> classResultsJson() => _read('class_results.json');

Map<String, dynamic> classResultsSheetJson() =>
    _read('class_results_sheet.json');

Map<String, dynamic> _read(String name) =>
    jsonDecode(
          File('test/features/class_results/fixtures/$name').readAsStringSync(),
        )
        as Map<String, dynamic>;
