import 'dart:io';

import 'package:flutter/services.dart';

import 'plan.dart';
import 'plan_parser.dart';

const planAsset = 'assets/plan/plan.json';

/// An imported `plan.json` in the documents folder wins over the bundled asset
/// (SPEC §10 step 3).
Future<Plan> loadPlan(Directory documents, AssetBundle bundle) async {
  final imported = File('${documents.path}/plan.json');
  final text = await imported.exists()
      ? await imported.readAsString()
      : await bundle.loadString(planAsset);
  return parsePlan(text);
}

/// SPEC §10 steps 2–3: validates [text] and saves it as the documents-folder copy.
/// Never touches the database. Throws [PlanException] when invalid.
Future<Plan> importPlan(
  Directory documents,
  String text,
  int currentVersion,
) async {
  final plan = parseImport(text, currentVersion);
  await File('${documents.path}/plan.json').writeAsString(text);
  return plan;
}
