import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/health_data.dart';

/// Sursa de date a aplicației. Interfața permite înlocuirea ei în teste.
abstract class HealthRepository {
  Future<HealthData> loadHealthData();
}

/// Încarcă asincron fișierul JSON din assets și îl parsează
/// într-un isolate separat (compute), ca să nu blocheze UI-ul.
class AssetHealthRepository implements HealthRepository {
  const AssetHealthRepository({
    this.assetPath = 'assets/data/health_data.json',
    this.simulatedDelay = const Duration(milliseconds: 900),
  });

  final String assetPath;

  /// Întârziere artificială, ca starea Loading să fie vizibilă.
  final Duration simulatedDelay;

  @override
  Future<HealthData> loadHealthData() async {
    await Future<void>.delayed(simulatedDelay);
    final raw = await rootBundle.loadString(assetPath);
    return compute(_parseHealthData, raw);
  }
}

HealthData _parseHealthData(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Fișierul JSON are un format invalid.');
  }
  return HealthData.fromJson(decoded);
}
