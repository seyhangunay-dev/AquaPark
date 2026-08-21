import 'package:flutter/material.dart';
import 'dart:async';
import '../../service_locator.dart';
import 'dashboard_models.dart';
import 'kpi_card.dart';
import 'pie_chart_card.dart';
import '../../core/widgets/connection_banner.dart';
import 'dashboard_provider.dart';
import 'package:easy_localization/easy_localization.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final DashboardProvider _provider = getIt<DashboardProvider>();
  StreamSubscription<String>? _warningSub;
  StreamSubscription<String?>? _errorSub;

  @override
  void initState() {
    super.initState();
    _provider.initialize();

    //hata mesajları dinleme
    _errorSub = _provider.error$.listen((message) {
      if (mounted && message != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    });

    //uyarı mesajları dinleme
    _warningSub = _provider.warning$.listen((message) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _warningSub?.cancel();
    _provider.dispose();
    _errorSub?.cancel();
    super.dispose();
  }

  Future<void> _pickDateRange() async {
    final initialRange = DateTimeRange(
      start: _provider.startDate$.value,
      end: _provider.endDate$.value,
    );

    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: initialRange,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Date Range'.tr(),
      cancelText: 'Cancel'.tr(),
      confirmText: 'Apply'.tr(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: Colors.blue.shade700,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      _provider.setStartDate(picked.start);
      _provider.setEndDate(picked.end);
    }
  }

  Widget _presetButton(String label, int days) {
    return InkWell(
      onTap: () => _provider.selectPreset(days),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _dateRangeBox() {
    return StreamBuilder<DateTime>(
      stream: _provider.startDate$,
      builder: (context, startSnap) {
        return StreamBuilder<DateTime>(
          stream: _provider.endDate$,
          builder: (context, endSnap) {
            final start = startSnap.data ?? DateTime.now();
            final end = endSnap.data ?? DateTime.now();

            return InkWell(
              onTap: _pickDateRange,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.date_range,
                        size: 20,
                        color: Colors.blue.shade700,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Date Range'.tr(),
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_provider.formatDate(start)} - ${_provider.formatDate(end)}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _searchButton() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade600, Colors.indigo.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade300.withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: _provider.loadDashboard,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        icon: const Icon(Icons.search, size: 20, color: Colors.white),
        label: Text(
          'Search'.tr(),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  String _formatNum(num? val) {
    if (val == null) return '0';
    return NumberFormat('#,##0', context.locale.toString()).format(val);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(title: Text('Pos Park Dashboard'.tr()), centerTitle: true),
      body: ConnectionBanner(
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildContent(),
            StreamBuilder<bool>(
              stream: _provider.isLoading$,
              initialData: _provider.isLoading$.value,
              builder: (context, snapshot) {
                final isLoading = snapshot.data ?? false;
                if (!isLoading) return const SizedBox.shrink();
                return Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.5),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyOrErrorWidget(String? error) {
    final hasError = error != null && error.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasError ? Icons.error_outline_rounded : Icons.inbox_outlined,
              size: 56,
              color: hasError ? Colors.red.shade400 : Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              hasError ? error : 'No records found'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try selecting a different date range'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return StreamBuilder<String?>(
      stream: _provider.error$,
      builder: (context, errorSnapshot) {
        return StreamBuilder<DashboardData?>(
          stream: _provider.data$,
          builder: (context, dataSnapshot) {
            final data = dataSnapshot.data;
            final error = errorSnapshot.data;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  // Tarih Seçici ve Ara Butonu Satırı
                  Row(
                    children: [
                      Expanded(child: _dateRangeBox()),
                      const SizedBox(width: 8),
                      _searchButton(),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Preset Butonları
                  Row(
                    children: [
                      Expanded(child: _presetButton('Today'.tr(), 0)),
                      const SizedBox(width: 8),
                      Expanded(child: _presetButton('7 Days'.tr(), 7)),
                      const SizedBox(width: 8),
                      Expanded(child: _presetButton('30 Days'.tr(), 30)),
                      const SizedBox(width: 8),
                      Expanded(child: _presetButton('90 Days'.tr(), 90)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (data == null)
                    _emptyOrErrorWidget(error)
                  else
                    _buildDashboardBody(data),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDashboardBody(DashboardData data) {
    final s = data.summary;

    final chartColors = [
      Colors.blue,
      Colors.orange,
      Colors.green,
      Colors.red,
      Colors.purple,
      Colors.teal,
      Colors.pink,
      Colors.brown,
    ];

    final paymentSlices = data.payments.asMap().entries.map((entry) {
      return ChartSlice(
        label: entry.value.departmentName ?? '',
        value: entry.value.payment ?? 0,
        color: chartColors[entry.key % chartColors.length],
        currency: entry.value.currency,
      );
    }).toList();

    final revenueSlices = data.revenues.asMap().entries.map((entry) {
      return ChartSlice(
        label: entry.value.checkDepartmentName ?? '',
        value: entry.value.total ?? 0,
        color: chartColors[entry.key % chartColors.length],
        currency: entry.value.checkCurrency,
      );
    }).toList();

    final ticketSlices = data.tickets.asMap().entries.map((entry) {
      return ChartSlice(
        label: entry.value.ticket ?? '',
        value: (entry.value.quantity ?? 0).toDouble(),
        color: chartColors[entry.key % chartColors.length],
      );
    }).toList();

    final turnstileSlices = data.turnstiles.asMap().entries.map((entry) {
      return ChartSlice(
        label: entry.value.groupName ?? '',
        value: (entry.value.enteranceCount ?? 0).toDouble(),
        color: chartColors[entry.key % chartColors.length],
      );
    }).toList();

    return Column(
      children: [
        // --- KPI Kartları ---
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.2,
          children: [
            KpiCard(
              icon: Icons.person,
              value: _formatNum(s.agencyAdultPax),
              label: 'Agency Adult'.tr(),
              iconColor: Colors.red,
            ),
            KpiCard(
              icon: Icons.child_care,
              value: _formatNum(s.agencyChildPax),
              label: 'Agency Child'.tr(),
              iconColor: Colors.green,
            ),
            KpiCard(
              icon: Icons.person,
              value: _formatNum(s.walkinAdultPax),
              label: 'Walk-in Adult'.tr(),
              iconColor: Colors.red,
            ),
            KpiCard(
              icon: Icons.child_care,
              value: _formatNum(s.walkinChildPax),
              label: 'Walk-in Child'.tr(),
              iconColor: Colors.green,
            ),
            KpiCard(
              icon: Icons.person,
              value: _formatNum(s.membershipAdultPax),
              label: 'Member Adult'.tr(),
              iconColor: Colors.red,
            ),
            KpiCard(
              icon: Icons.child_care,
              value: _formatNum(s.membershipChildPax),
              label: 'Member Child'.tr(),
              iconColor: Colors.green,
            ),
            KpiCard(
              icon: Icons.grid_view,
              value: _formatNum(s.totalAdultPax),
              label: 'Total Adult'.tr(),
              iconColor: Colors.red,
            ),
            KpiCard(
              icon: Icons.apps,
              value: _formatNum(s.totalChildPax),
              label: 'Total Child'.tr(),
              iconColor: Colors.green,
            ),
            KpiCard(
              icon: Icons.monetization_on,
              value: _formatNum(s.agencyTotalPrice),
              label: 'Agency Total'.tr(),
              iconColor: Colors.amber,
            ),
            KpiCard(
              icon: Icons.account_balance_wallet,
              value: _formatNum(s.walkinTotalPrice),
              label: 'Walk-in Total'.tr(),
              iconColor: Colors.amber,
            ),
            KpiCard(
              icon: Icons.family_restroom,
              value: _formatNum(s.membershipTotalPrice),
              label: 'Member Total'.tr(),
              iconColor: Colors.amber,
            ),
            KpiCard(
              icon: Icons.point_of_sale,
              value: _formatNum(s.totalPrice),
              label: 'Total Entrance Revenue'.tr(),
              iconColor: Colors.amber,
            ),
          ],
        ),
        const SizedBox(height: 24),
        PieChartCard(title: 'Payments'.tr(), slices: paymentSlices),
        PieChartCard(title: 'Revenues'.tr(), slices: revenueSlices),
        PieChartCard(title: 'Tickets'.tr(), slices: ticketSlices),
        PieChartCard(title: 'Turnstile Entries'.tr(), slices: turnstileSlices),
      ],
    );
  }
}
