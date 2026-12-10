import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab3pam/data/models/health_data.dart';
import 'package:lab3pam/data/repositories/health_repository.dart';
import 'package:lab3pam/main.dart';
import 'package:flutter/material.dart';

class _Repo implements HealthRepository {
  _Repo(this.result);
  final Future<HealthData> Function() result;
  @override
  Future<HealthData> loadHealthData() => result();
}

void main() {
  final data = HealthData.fromJson(
    jsonDecode(File('assets/data/health_data.json').readAsStringSync())
        as Map<String, dynamic>,
  );

  testWidgets('shows doctors, filters by search and opens details',
      (tester) async {
    await tester.pumpWidget(HealthApp(repository: _Repo(() async => data)));
    await tester.pump();

    expect(find.text('Hi, Jonathan'), findsOneWidget);
    expect(find.textContaining('Nearby Doctors (12)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Sonja');
    await tester.pump();
    expect(find.textContaining('Nearby Doctors (1)'), findsOneWidget);

    await tester.tap(find.text('Dr. Sonja Litel'));
    await tester.pumpAndSettle();
    expect(find.text('Book an Appointment'), findsOneWidget);
    expect(find.text('\$110.00'), findsOneWidget);
  });

  testWidgets('shows error view with retry', (tester) async {
    await tester.pumpWidget(
        HealthApp(repository: _Repo(() async => throw Exception('boom'))));
    await tester.pump();
    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
