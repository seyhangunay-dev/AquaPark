import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dashboard_models.dart';

class PieChartCard extends StatelessWidget {
  final String title;
  final List<ChartSlice> slices;

  const PieChartCard({
    super.key,
    required this.title,
    required this.slices,
  });

  @override
  Widget build(BuildContext context) {
    final totalAbs = slices.fold<double>(0, (sum, s) => sum + s.value.abs());
    final isEmpty = slices.isEmpty || totalAbs == 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // BAŞLIK
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 12),

          if (isEmpty)
            _emptyMessage()
          else ...[
            // PASTA GRAFİK
            SizedBox(
              height: 150,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 1,
                  centerSpaceRadius: 0,
                  sections: slices.map((s) {
                    return PieChartSectionData(
                      value: s.value.abs(), // Negatif değerlerde grafik çökmesini önlemek için mutlak değer kullanılır
                      color: s.color,
                      title: '',
                      radius: 70,
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // LEJANT — alt alta, her biri tek satır
            Column(
              children: slices.map((s) {
                final percent = totalAbs > 0 ? (s.value.abs() / totalAbs * 100) : 0.0;
                final isNegative = s.value < 0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: s.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Etiket — solda, kalan alanı kaplar
                      Expanded(
                        child: Text(
                          s.label.isEmpty ? '-' : s.label,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF334155),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Değer ve Para Birimi — sağda
                      Text(
                        _format(context, s.value, s.currency),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: isNegative
                              ? Colors.red.shade700
                              : const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Yüzde — en sağda, sabit genişlik
                      SizedBox(
                        width: 44,
                        child: Text(
                          '%${percent.toStringAsFixed(1)}',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  /// Veri yokken gösterilen satır
  Widget _emptyMessage() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 26),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.pie_chart_outline_rounded,
              size: 18,
              color: Colors.grey.shade300,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '{} data not found'.tr(args: [title]),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tam sayıysa ondalıksız, değilse iki basamak — seçili dile ve para birimine göre
  String _format(BuildContext context, double value, String? currency) {
    final locale = context.locale.toString();
    final formatted = value == value.roundToDouble()
        ? NumberFormat('#,##0', locale).format(value)
        : NumberFormat('#,##0.00', locale).format(value);

    return currency != null && currency.isNotEmpty
        ? '$formatted $currency'
        : formatted;
  }
}