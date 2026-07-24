import 'package:flutter/material.dart';

class Payment {
  final String? departmentName;
  final double? payment;
  final String? currency;

  Payment({this.departmentName, this.payment, this.currency});

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      departmentName: json['DEPARTMENTNAME'],
      payment: (json['PAYMENT'] as num?)?.toDouble(),
      currency: json['CURRENCY'],
    );
  }
}

class Revenue {
  final String? checkDepartmentName;
  final double? total;
  final String? checkCurrency;

  Revenue({this.checkDepartmentName, this.total, this.checkCurrency});

  factory Revenue.fromJson(Map<String, dynamic> json) {
    return Revenue(
      checkDepartmentName: json['CHECK_DEPARTMENTNAME'],
      total: (json['TOTAL'] as num?)?.toDouble(),
      checkCurrency: json['CHECK_CURCODE'],
    );
  }
}

class Ticket {
  final String? ticket;
  final int? quantity;

  Ticket({this.ticket, this.quantity});

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      ticket: json['TICKET'],
      quantity: json['QUANTITY'],
    );
  }
}

class Turnstile {
  final String? groupName;
  final int? enteranceCount;

  Turnstile({this.groupName, this.enteranceCount});

  factory Turnstile.fromJson(Map<String, dynamic> json) {
    return Turnstile(
      groupName: json['GROUPNAME'],
      enteranceCount: json['ENTERANCECOUNT'],
    );
  }
}

class DashboardSummary {
  final int? agencyAdultPax;
  final int? agencyChildPax;
  final int? walkinAdultPax;
  final int? walkinChildPax;
  final int? membershipAdultPax;
  final int? membershipChildPax;
  final int? totalAdultPax;
  final int? totalChildPax;
  final double? agencyTotalPrice;
  final double? walkinTotalPrice;
  final double? membershipTotalPrice;
  final double? totalPrice;

  DashboardSummary({
    this.agencyAdultPax,
    this.agencyChildPax,
    this.walkinAdultPax,
    this.walkinChildPax,
    this.membershipAdultPax,
    this.membershipChildPax,
    this.totalAdultPax,
    this.totalChildPax,
    this.agencyTotalPrice,
    this.walkinTotalPrice,
    this.membershipTotalPrice,
    this.totalPrice,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      agencyAdultPax: json['AGENCY_ADULTPAX'],
      agencyChildPax: json['AGENCY_CHILDPAX'],
      walkinAdultPax: json['WALKIN_ADULTPAX'],
      walkinChildPax: json['WALKIN_CHILDPAX'],
      membershipAdultPax: json['MEMBERSHIP_ADULTPAX'],
      membershipChildPax: json['MEMBERSHIP_CHILDPAX'],
      totalAdultPax: json['TOTAL_ADULTPAX'],
      totalChildPax: json['TOTAL_CHILDPAX'],
      agencyTotalPrice: (json['AGENCY_TOTALPRICE'] as num?)?.toDouble(),
      walkinTotalPrice: (json['WALKIN_TOTALPRICE'] as num?)?.toDouble(),
      membershipTotalPrice: (json['MEMBERSHIP_TOTALPRICE'] as num?)?.toDouble(),
      totalPrice: (json['TOTALPRICE'] as num?)?.toDouble(),
    );
  }
}

class DashboardData {
  final DashboardSummary summary;
  final List<Payment> payments;
  final List<Revenue> revenues;
  final List<Ticket> tickets;
  final List<Turnstile> turnstiles;

  DashboardData({
    required this.summary,
    required this.payments,
    required this.revenues,
    required this.tickets,
    required this.turnstiles,
  });

  factory DashboardData.fromJson(List<dynamic> json) {
    List<T> section<T>(int i, T Function(Map<String, dynamic>) fromJson) {
      if (json.length <= i || json[i] is! List) return [];
      return (json[i] as List).map((e) => fromJson(e)).toList();
    }

    return DashboardData(
      summary: (json.isNotEmpty && (json[0] as List).isNotEmpty)
          ? DashboardSummary.fromJson(json[0][0])
          : DashboardSummary(),
      payments: section(1, Payment.fromJson),
      revenues: section(2, Revenue.fromJson),
      tickets: section(3, Ticket.fromJson),
      turnstiles: section(4, Turnstile.fromJson),
    );
  }
}

class ChartSlice {
  final String label;
  final double value;
  final Color color;
  final String? currency;

  ChartSlice({
    required this.label,
    required this.value,
    required this.color,
    this.currency,
  });
}