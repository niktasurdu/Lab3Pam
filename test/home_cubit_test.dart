import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab3pam/data/models/health_data.dart';
import 'package:lab3pam/data/repositories/health_repository.dart';
import 'package:lab3pam/logic/home/home_cubit.dart';
import 'package:lab3pam/logic/home/home_state.dart';

class FakeRepository implements HealthRepository {
  FakeRepository(this._load);
  final Future<HealthData> Function() _load;

  @override
  Future<HealthData> loadHealthData() => _load();
}

HealthData loadFixture() {
  final raw = File('assets/data/health_data.json').readAsStringSync();
  return HealthData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

void main() {
  late HealthData data;

  setUp(() => data = loadFixture());

  test('JSON parses into models', () {
    expect(data.user.name, 'Jonathan');
    expect(data.services, hasLength(8));
    expect(data.doctors, hasLength(12));
    expect(data.details.bookLabel, 'Book an Appointment');
  });

  test('starts in Loading and emits Success after load', () async {
    final cubit = HomeCubit(FakeRepository(() async => data));
    expect(cubit.state.status, HomeStatus.loading);
    await cubit.loadData();
    expect(cubit.state.status, HomeStatus.success);
    expect(cubit.state.doctors, hasLength(12));
  });

  test('emits Empty when there are no doctors', () async {
    final empty = HealthData(
      user: data.user,
      hasUnreadNotifications: false,
      searchHint: '',
      appointment: null,
      services: data.services,
      doctors: const [],
      details: data.details,
    );
    final cubit = HomeCubit(FakeRepository(() async => empty));
    await cubit.loadData();
    expect(cubit.state.status, HomeStatus.empty);
  });

  test('emits Error when loading fails', () async {
    final cubit = HomeCubit(
        FakeRepository(() async => throw const FormatException('bad json')));
    await cubit.loadData();
    expect(cubit.state.status, HomeStatus.error);
    expect(cubit.state.errorMessage, contains('bad json'));
  });

  group('after load', () {
    late HomeCubit cubit;

    setUp(() async {
      cubit = HomeCubit(FakeRepository(() async => data));
      await cubit.loadData();
    });

    test('search matches name, specialty and clinic', () {
      cubit.search('surgeon');
      expect(cubit.state.visibleDoctors.single.name, 'Dr.Upul');
      // "Omnident Dental Clinic" -> se potrivește și după clinică.
      cubit.search('dental');
      expect(cubit.state.visibleDoctors, hasLength(3));
      cubit.search('medpark');
      expect(cubit.state.visibleDoctors, hasLength(2));
      cubit.search('zzz');
      expect(cubit.state.visibleDoctors, isEmpty);
    });

    test('category filter toggles', () {
      cubit.selectCategory('heart');
      expect(cubit.state.visibleDoctors.every((d) => d.category == 'heart'),
          isTrue);
      expect(cubit.state.visibleDoctors, hasLength(2));
      cubit.selectCategory('heart');
      expect(cubit.state.selectedCategory, isNull);
      expect(cubit.state.visibleDoctors, hasLength(12));
    });

    test('sorting by rating, distance and price', () {
      cubit.changeSort(DoctorSort.ratingDesc);
      final ratings = cubit.state.visibleDoctors.map((d) => d.rating).toList();
      expect(ratings, [...ratings]..sort((a, b) => b.compareTo(a)));

      cubit.changeSort(DoctorSort.distanceAsc);
      expect(cubit.state.visibleDoctors.first.name, 'Dr. Richar Kandowen');

      cubit.changeSort(DoctorSort.priceAsc);
      expect(cubit.state.visibleDoctors.first.price, 60);
    });

    test('toggleFavorite adds and removes', () {
      final initial = cubit.state.favorites.length;
      cubit.toggleFavorite('doctor-001');
      expect(cubit.state.favorites, hasLength(initial + 1));
      cubit.toggleFavorite('doctor-001');
      expect(cubit.state.favorites, hasLength(initial));
    });

    test('clearFilters resets query, category and sort', () {
      cubit
        ..search('dr')
        ..selectCategory('eye')
        ..changeSort(DoctorSort.priceDesc)
        ..clearFilters();
      expect(cubit.state.hasActiveFilters, isFalse);
      expect(cubit.state.sort, DoctorSort.none);
    });
  });
}
