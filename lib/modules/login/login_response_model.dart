


LoginResponse? loginResponse;
String? globalApiUrl;

class LoginResponse {
  LoginResponse({
    this.success,
    this.loginToken,
    this.code,
    this.usercode,
    this.roleName,
    this.adminLevel,
    this.tenantColumn,
    this.tenantTable,
    this.tenancy,
  });

  bool? success;
  String? loginToken;
  String? code;
  String? usercode;
  String? roleName;
  int? adminLevel;
  String? tenantColumn;
  String? tenantTable;
  Tenancy? tenancy;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    success: json["Success"],
    loginToken: json["LoginToken"],
    code: json["Code"],
    usercode: json["Usercode"],
    roleName: json["RoleName"],
    adminLevel: json["AdminLevel"],
    tenantColumn: json["TenantColumn"],
    tenantTable: json["TenantTable"],
    tenancy:
    json["Tenancy"] == null ? null : Tenancy.fromJson(json["Tenancy"]),
  );

  LoginResponse clone() => LoginResponse(
    success: success,
    loginToken: loginToken,
    code: code,
    usercode: usercode,
    roleName: roleName,
    adminLevel: adminLevel,
    tenantColumn: tenantColumn,
    tenantTable: tenantTable,
    tenancy: tenancy?.clone(),
  );
}

class Tenancy {
  Tenancy({
    this.guestcommentLaststateEditable,
    this.stduserdepid,
    this.reporturl,
    this.subdomain,
    this.internalchatenabled,
    this.usercode,
    this.defaultcurrencyid,
    this.defaultcurrency,
    this.ratecurrencyid,
    this.ratecurrencycode,
    this.portalid,
    this.progdate,
    this.tawktousercode,
    this.checkintime,
    this.checkouttime,
    this.allroles,
    this.tenantchangedsp,
    this.tenantname,
    this.languages,
    this.roomcapacity,
    this.packagename,
    this.taskviewmode,
    this.mainstoreid,
    this.mainstore,
    this.username,
    this.timezoneHouroffset,
    this.timezoneName,
    this.hotelid,
    this.stduserid,
    this.posmode,
    this.defaultbranchid,
    this.usetaskmaingroup,
    this.upgradedowngradereasonrequired,
  });

  bool? guestcommentLaststateEditable;
  int? stduserdepid;
  String? reporturl;
  String? subdomain;
  bool? internalchatenabled;
  String? usercode;
  int? defaultcurrencyid;
  String? defaultcurrency;
  int? ratecurrencyid;
  String? ratecurrencycode;
  int? portalid;
  DateTime? progdate;
  String? tawktousercode;
  String? checkintime;
  String? checkouttime;
  String? allroles;
  String? tenantchangedsp;
  String? tenantname;
  String? languages;
  int? roomcapacity;
  String? packagename;
  int? taskviewmode;
  int? mainstoreid;
  String? mainstore;
  String? username;
  double? timezoneHouroffset;
  String? timezoneName;
  int? hotelid;
  int? stduserid;
  String? posmode;
  int? defaultbranchid;
  bool? usetaskmaingroup;
  bool? upgradedowngradereasonrequired;

  factory Tenancy.fromJson(Map<String, dynamic> json) => Tenancy(
    guestcommentLaststateEditable: json["GUESTCOMMENT_LASTSTATE_EDITABLE"],
    stduserdepid: json["STDUSERDEPID"],
    reporturl: json["REPORTURL"],
    subdomain: json["SUBDOMAIN"],
    internalchatenabled: json["INTERNALCHATENABLED"],
    usercode: json["USERCODE"],
    defaultcurrencyid: json["DEFAULTCURRENCYID"],
    defaultcurrency: json["DEFAULTCURRENCY"],
    ratecurrencyid: json["RATECURRENCYID"],
    ratecurrencycode: json["RATECURRENCYCODE"],
    portalid: json["PORTALID"],
    progdate: json["PROGDATE"] == null
        ? null
        : DateTime.tryParse(json["PROGDATE"]),
    tawktousercode: json["TAWKTOUSERCODE"],
    checkintime: json["CHECKINTIME"],
    checkouttime: json["CHECKOUTTIME"],
    allroles: json["ALLROLES"],
    tenantchangedsp: json["TENANTCHANGEDSP"],
    tenantname: json["TENANTNAME"],
    languages: json["LANGUAGES"],
    roomcapacity: json["ROOMCAPACITY"],
    packagename: json["PACKAGENAME"],
    taskviewmode: json["TASKVIEWMODE"],
    mainstoreid: json["MAINSTOREID"],
    mainstore: json["MAINSTORE"],
    username: json["USERNAME"],
    timezoneHouroffset: (json["TIMEZONE_HOUROFFSET"] as num?)?.toDouble(),
    timezoneName: json["TIMEZONE_NAME"],
    hotelid: json["HOTELID"],
    stduserid: json["STDUSERID"],
    posmode: json["POSMODE"],
    defaultbranchid: json["DEFAULTBRANCHID"],
    usetaskmaingroup: json["USETASKMAINGROUP"],
    upgradedowngradereasonrequired:
    json["UPGRADEDOWNGRADEREASONREQUIRED"],
  );

  Tenancy clone() => Tenancy(
    guestcommentLaststateEditable: guestcommentLaststateEditable,
    stduserdepid: stduserdepid,
    reporturl: reporturl,
    subdomain: subdomain,
    internalchatenabled: internalchatenabled,
    usercode: usercode,
    defaultcurrencyid: defaultcurrencyid,
    defaultcurrency: defaultcurrency,
    ratecurrencyid: ratecurrencyid,
    ratecurrencycode: ratecurrencycode,
    portalid: portalid,
    progdate: progdate,
    tawktousercode: tawktousercode,
    checkintime: checkintime,
    checkouttime: checkouttime,
    allroles: allroles,
    tenantchangedsp: tenantchangedsp,
    tenantname: tenantname,
    languages: languages,
    roomcapacity: roomcapacity,
    packagename: packagename,
    taskviewmode: taskviewmode,
    mainstoreid: mainstoreid,
    mainstore: mainstore,
    username: username,
    timezoneHouroffset: timezoneHouroffset,
    timezoneName: timezoneName,
    hotelid: hotelid,
    stduserid: stduserid,
    posmode: posmode,
    defaultbranchid: defaultbranchid,
    usetaskmaingroup: usetaskmaingroup,
    upgradedowngradereasonrequired: upgradedowngradereasonrequired,
  );
}