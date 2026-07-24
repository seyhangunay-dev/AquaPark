import 'dart:async';
import 'package:rxdart/rxdart.dart';
import 'package:intl/intl.dart';
import '../../service_locator.dart';
import '../../core/services/connectivity_service.dart';
import 'trial_service.dart';
import 'trial_models.dart';
import '../../modules/login/login_response_model.dart';
import 'package:easy_localization/easy_localization.dart';



class TrialProvider {
  final trialService = getIt<TrialService>();
  final connectivityService = getIt<ConnectivityService>();

  final selectedCurrencyId$ = BehaviorSubject<int?>.seeded(
    loginResponse?.tenancy?.defaultcurrencyid ?? 142,
  );
  final isLoading$ = BehaviorSubject<bool>.seeded(false);
  final error$ = BehaviorSubject<String?>.seeded(null);
  final startDate$ = BehaviorSubject<DateTime>.seeded(DateTime.now());
  final endDate$ = BehaviorSubject<DateTime>.seeded(DateTime.now());
  final warning$ = PublishSubject<String>();

  StreamSubscription<bool>? _connectionSub;

  // Servisin verisini dışarı aç (sayfa bunu dinleyecek)
  Stream<Map<int, List<TrialBalanceModel>>> get trialData$ => trialService.trialData$;

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> loadTrial() async {
    if (_dateOnly(startDate$.value).isAfter(_dateOnly(endDate$.value))) {
      warning$.add('Start date cannot be after end date'.tr());
      return;
    }

    isLoading$.add(true);
    error$.add(null);

    try {
      await trialService.fetchTrial(
        formatDate(startDate$.value),
        formatDate(endDate$.value),
        currencyId: selectedCurrencyId$.value,
      );


    } on TimeoutException catch (_) {
      error$.add('Request timed out'.tr());
    } catch (e) {
      error$.add('Could not load data'.tr());
    } finally {
      isLoading$.add(false);
    }
  }

  void setCurrency(int? id) {
    selectedCurrencyId$.add(id);
    loadTrial();   // seçince hemen yükle
  }

  void selectPreset(int days) {
    endDate$.add(DateTime.now());
    startDate$.add(DateTime.now().subtract(Duration(days: days)));
    loadTrial();
  }

  void setStartDate(DateTime date) {
    if (_dateOnly(date).isAfter(_dateOnly(endDate$.value))) {
      warning$.add('Start date cannot be after end date, end date updated'.tr());
      endDate$.add(date);
    }
    startDate$.add(date);
  }

  void setEndDate(DateTime date) {
    if (_dateOnly(date).isBefore(_dateOnly(startDate$.value))) {
      warning$.add('End date cannot be before start date, start date updated'.tr());      startDate$.add(date);
    }
    endDate$.add(date);
  }

  /// Map'ten sıralı TrialGroup listesi üret (sayfa için)
  List<TrialGroup> buildGroups(Map<int, List<TrialBalanceModel>> map) {
    final result = map.entries.map((entry) {
      return TrialGroup(
        id: entry.key,
        name: entry.value.isNotEmpty
            ? (entry.value.first.trialGroup ?? 'Blanks')
            : 'Blanks',
        rows: entry.value,
      );
    }).toList();

    result.sort((a, b) => a.id.compareTo(b.id));   // 1, 2, 3
    return result;
  }

  String formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String formatMoney(double value, [String? locale]) =>
      NumberFormat('#,##0.00', locale).format(value);

  void initialize() {
    loadTrial();

    _connectionSub = connectivityService.connectionStream.listen((connected) {
      if (connected &&
          trialService.trialData$.value.isEmpty &&
          !isLoading$.value) {
        loadTrial();
      }
    });
  }

  void dispose() {
    _connectionSub?.cancel();
    isLoading$.close();
    error$.close();
    startDate$.close();
    endDate$.close();
    warning$.close();
    selectedCurrencyId$.close();
  }
}