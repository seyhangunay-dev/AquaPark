class TrialBalanceModel {
  final int? trialGroupId;
  final String? trialGroup;
  final String? deptType;
  final String? departmentName;
  final String? itemGroup;
  final String? item;
  final String? productGroup;
  final int? pax;
  final String? currency;
  final double? cTotal;        // Dövizli Tutar
  final double? mcTotalNet;    // Net Tutar
  final double? mcTotal;       // Toplam Tutar

  TrialBalanceModel({
    this.trialGroupId,
    this.trialGroup,
    this.deptType,
    this.departmentName,
    this.itemGroup,
    this.item,
    this.productGroup,
    this.pax,
    this.currency,
    this.cTotal,
    this.mcTotalNet,
    this.mcTotal,
  });

  factory TrialBalanceModel.fromJson(Map<String, dynamic> json) {
    return TrialBalanceModel(
      trialGroupId: json['TRIALGROUPID'],
      trialGroup: json['TRIALGROUP'],
      deptType: json['DEPTTYPE'],
      departmentName: json['DEPARTMENTNAME'],
      itemGroup: json['ITEMGROUP'],
      item: json['ITEM'],
      productGroup: json['PRODUCT_GROUP'],
      pax: json['PAX'],
      currency: json['CURRENCY'],
      cTotal: (json['CTOTAL'] as num?)?.toDouble(),
      mcTotalNet: (json['MCTOTALNET'] as num?)?.toDouble(),
      mcTotal: (json['MCTOTAL'] as num?)?.toDouble(),
    );
  }

  /// Kart başlığı için yedekleme zinciri
  String get title => item ?? itemGroup ?? departmentName ?? '(Blanks)';}

class TrialGroup {
  final int id;
  final String name;
  final List<TrialBalanceModel> rows;

  TrialGroup({required this.id, required this.name, required this.rows});

  int get count => rows.length;
  double get totalC => rows.fold(0, (s, r) => s + (r.cTotal ?? 0));
  double get totalNet => rows.fold(0, (s, r) => s + (r.mcTotalNet ?? 0));
  double get totalMc => rows.fold(0, (s, r) => s + (r.mcTotal ?? 0));
}

class TrialData {
  final List<TrialBalanceModel> rows;

  TrialData({required this.rows});

  factory TrialData.fromJson(List<dynamic> json) {
    final list = (json.isNotEmpty ? json[0] : []) as List;
    return TrialData(rows: list.map((e) => TrialBalanceModel.fromJson(e)).toList());
  }
}

class CurrencyOption {
  final int? id;        // null = seçim yok (hepsi)
  final String name;

  const CurrencyOption({required this.id, required this.name});
}

const currencyOptions = [
  CurrencyOption(id: 142, name: 'TRY'),
  CurrencyOption(id: 149, name: 'USD'),
  CurrencyOption(id: 44, name: 'EUR'),
];

