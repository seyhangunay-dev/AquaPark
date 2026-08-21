import 'package:rxdart/rxdart.dart';
import 'dart:async';
import '../../service_locator.dart';
import 'dashboard_service.dart';
import 'dashboard_models.dart';
import '../../core/services/connectivity_service.dart';
import 'package:easy_localization/easy_localization.dart';


class DashboardProvider {
  final dashboardService = getIt<DashboardService>();
  final connectivityService = getIt<ConnectivityService>();

  final isLoading$ = BehaviorSubject<bool>.seeded(false);
  final data$ = BehaviorSubject<DashboardData?>.seeded(null);
  final error$ = BehaviorSubject<String?>.seeded(null);
  final startDate$ = BehaviorSubject<DateTime>.seeded(DateTime.now());
  final endDate$ = BehaviorSubject<DateTime>.seeded(DateTime.now());
  final warning$ = PublishSubject<String>();

  StreamSubscription<bool>? _connectionSub;

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> loadDashboard() async {
    if (_dateOnly(startDate$.value).isAfter(_dateOnly(endDate$.value))) {
      warning$.add('Start date cannot be after end date'.tr());
      return;
    }

    isLoading$.add(true);
    error$.add(null);

    try {
      final result = await dashboardService.fetchDashboard(
        formatDate(startDate$.value),
        formatDate(endDate$.value),
      );
      data$.add(result);
    } on TimeoutException catch (_) {
      error$.add('Request timed out'.tr());
    } catch (e) {
      error$.add('Could not load data'.tr());
    } finally {
      isLoading$.add(false);
    }
  }

  void selectPreset(int days) {
    endDate$.add(DateTime.now());
    startDate$.add(DateTime.now().subtract(Duration(days: days)));
    loadDashboard();
  }
   // bunlara gerek kalmadı önceden kullanıyorduk
  void setStartDate(DateTime date) {
    if (_dateOnly(date).isAfter(_dateOnly(endDate$.value))) {
      warning$.add('Start date cannot be after end date, end date updated'.tr());
      endDate$.add(date);
    }
    startDate$.add(date);
  }

  void setEndDate(DateTime date) {
    if (_dateOnly(date).isBefore(_dateOnly(startDate$.value))) {
      warning$.add('End date cannot be before start date, start date updated'.tr());
      startDate$.add(date);
    }
    endDate$.add(date);
  }

  String formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  void initialize() {
    loadDashboard();

    _connectionSub = connectivityService.connectionStream.listen((connected) {
      if (connected && data$.value == null && !isLoading$.value) {
        loadDashboard();
      }
    });
  }

  void dispose() {
    _connectionSub?.cancel();
    isLoading$.close();
    data$.close();
    error$.close();
    startDate$.close();
    endDate$.close();
    warning$.close();
  }
}