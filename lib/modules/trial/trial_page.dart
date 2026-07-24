import 'package:flutter/material.dart';
import 'dart:async';
import '../../service_locator.dart';
import 'trial_models.dart';
import 'trial_provider.dart';
import '../../core/widgets/connection_banner.dart';
import 'package:easy_localization/easy_localization.dart';


class TrialPage extends StatefulWidget {
  const TrialPage({super.key});

  @override
  State<TrialPage> createState() => _TrialPageState();
}

class _TrialPageState extends State<TrialPage> {
  late final TrialProvider _provider = getIt<TrialProvider>();
  StreamSubscription<String>? _warningSub;



  @override
  void initState() {
    super.initState();
    _provider.initialize();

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
    super.dispose();
  }

  // --- DateRangePicker Metodu ---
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
      helpText: 'Select Date Range'.tr(),
      cancelText: 'Cancel'.tr(),
      confirmText: 'Apply'.tr(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: const Color(0xFF1E293B),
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
          border: Border.all(
            color: Colors.grey.shade300,
            width: 1,
          ),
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

  // --- Nötr Tarih Aralığı Kutusu ---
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
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_outlined,
                        size: 20, color: Colors.grey.shade700),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Date Range'.tr(),
                              style: TextStyle(
                                  fontSize: 10, color: Colors.grey.shade500)),
                          const SizedBox(height: 2),
                          Text(
                            '${_provider.formatDate(start)} - ${_provider.formatDate(end)}',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B)),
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

  // --- Canlı Ara Butonu ---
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
            color: Colors.blue.shade300.withOpacity(0.4),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: _provider.loadTrial,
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

  // --- YENİ: Döviz Seçim Kutusu ---
  Widget _currencyDropdown() {
    return StreamBuilder<int?>(
      stream: _provider.selectedCurrencyId$,
      initialData: _provider.selectedCurrencyId$.value,
      builder: (context, snapshot) {
        final selected = snapshot.data;

        return Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int?>(
              value: selected,
              icon: Icon(Icons.keyboard_arrow_down_rounded,
                  size: 18, color: Colors.grey.shade700),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
              onChanged: (int? newValue) {
                _provider.setCurrency(newValue);
              },
              items: currencyOptions.map((opt) {
                return DropdownMenuItem<int?>(
                  value: opt.id,
                  child: Text(opt.name),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        title: Text('Park Trial Balance'.tr()),
        centerTitle: true,
      ),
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

  Widget _buildContent() {
    return StreamBuilder<Map<int, List<TrialBalanceModel>>>(
      stream: _provider.trialData$,
      initialData: const {},
      builder: (context, snapshot) {
        final map = snapshot.data ?? const {};

        return SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // --- TEK SATIR: Tarih Aralığı + Döviz Dropdown + Ara Butonu ---
              Row(
                children: [
                  // 1. Tarih Aralığı (En çok yeri bu alır)
                  Expanded(
                    flex: 5,
                    child: _dateRangeBox(),
                  ),
                  const SizedBox(width: 6),

                  // 2. Döviz Seçici (Sıkıştırılmış alan)
                  _currencyDropdown(),
                  const SizedBox(width: 6),

                  // 3. Ara Butonu
                  _searchButton(),
                ],
              ),
              const SizedBox(height: 10),

              // --- PRESET BUTONLARI ---
              Row(
                children: [
                  Expanded(child: _presetButton('Today'.tr(), 0)),
                  const SizedBox(width: 6),
                  Expanded(child: _presetButton('7 Days'.tr(), 7)),
                  const SizedBox(width: 6),
                  Expanded(child: _presetButton('30 Days'.tr(), 30)),
                  const SizedBox(width: 6),
                  Expanded(child: _presetButton('90 Days'.tr(), 90)),
                ],
              ),
              const SizedBox(height: 16),

              // GRUPLAR
              if (map.isEmpty)
                _emptyStateWidget()
              else
                ..._provider.buildGroups(map).map((g) => _groupTile(g)),
            ],
          ),
        );
      },
    );
  }

  Widget _emptyStateWidget() {
    return StreamBuilder<bool>(
      stream: _provider.isLoading$,
      builder: (context, snapshot) {
        final isLoading = snapshot.data ?? false;
        if (isLoading) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 56,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'No records found'.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try selecting a different date range'.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Açılır grup kutusu
  Widget _groupTile(TrialGroup group) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          title: Text(
            '${group.name} (${group.count})',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                _totalChip('Foreign'.tr(), group.totalC),
                const SizedBox(width: 6),
                _totalChip('Net'.tr(), group.totalNet),
                const SizedBox(width: 6),
                _totalChip('Total'.tr(), group.totalMc, bold: true),
              ],
            ),
          ),
          children: group.rows.map((r) => _rowCard(r)).toList(),
        ),
      ),
    );
  }

  /// Grup başlığındaki toplam etiketi
  Widget _totalChip(String label, double value, {bool bold = false}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 8,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            _provider.formatMoney(value, context.locale.toString()),
            style: TextStyle(
              fontSize: 11,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              color: value < 0 ? Colors.red.shade700 : const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  /// Satır kartı
  Widget _rowCard(TrialBalanceModel row) {
    final total = row.mcTotal ?? 0;
    final isNegative = total < 0;

    final subParts = <String>[];
    if (row.itemGroup != null &&
        row.itemGroup!.isNotEmpty &&
        row.itemGroup != row.title) {
      subParts.add(row.itemGroup!);
    }
    if (row.departmentName != null &&
        row.departmentName!.isNotEmpty &&
        row.departmentName != row.title) {
      subParts.add(row.departmentName!);
    }
    final subtitle = subParts.join(' · ');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  row.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Total'.tr().toUpperCase(),
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade400,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    _provider.formatMoney(total, context.locale.toString()),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isNegative
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF2563EB),
                    ),
                  ),
                ],
              ),
            ],
          ),

          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],

          const SizedBox(height: 10),

          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (row.productGroup != null && row.productGroup!.isNotEmpty)
                _chip(row.productGroup!, const Color(0xFF059669)),   // ← yeni, yeşil
              if (row.currency != null && row.currency!.isNotEmpty)
                _chip(row.currency!, const Color(0xFF0891B2)),
              if (row.deptType != null &&
                  row.deptType!.isNotEmpty &&
                  row.deptType != '(Blanks)')
                _chip(row.deptType!, const Color(0xFF7C3AED)),
              if (row.pax != null && row.pax! > 0)
                _chip(
                  '{} people'.tr(
                    args: [
                      NumberFormat('#,##0', context.locale.toString()).format(
                        row.pax,
                      ),
                    ],
                  ),
                  const Color(0xFF64748B),
                ),
            ],
          ),

          const SizedBox(height: 10),
          Divider(height: 1, color: Colors.grey.shade100),
          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: _miniStat('Foreign'.tr(), row.cTotal ?? 0),
              ),
              Expanded(
                child: _miniStat('Net'.tr(), row.mcTotalNet ?? 0),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _miniStat(String label, double value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade400,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          _provider.formatMoney(value, context.locale.toString()),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }
}