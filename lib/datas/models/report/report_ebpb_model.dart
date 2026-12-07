class ReportEbpbDetailItemModel {
  final int id;
  final String noDoc;
  final String docType;
  final String noIo;
  final String namaUnit;
  final String noPolisi;
  final double kmPengisian;
  final String statusSupir;
  final String supirCheck;
  final double jumlahPengisianSolar;
  final String tipeUnitIo;
  final double hmKmAwal;
  final double hmKmAkhir;
  final double varian;
  final double ratio;
  final double estimasiLiter;
  final double aktualLiter;
  final String satuan;
  final String costCenter;
  final String keterangan;
  final String kategoriKendaraan;
  final String jenisPengeluaran;

  const ReportEbpbDetailItemModel({
    required this.id,
    required this.noDoc,
    required this.docType,
    required this.noIo,
    required this.namaUnit,
    required this.noPolisi,
    required this.kmPengisian,
    required this.statusSupir,
    required this.supirCheck,
    required this.jumlahPengisianSolar,
    required this.tipeUnitIo,
    required this.hmKmAwal,
    required this.hmKmAkhir,
    required this.varian,
    required this.ratio,
    required this.estimasiLiter,
    required this.aktualLiter,
    required this.satuan,
    required this.costCenter,
    required this.keterangan,
    required this.kategoriKendaraan,
    required this.jenisPengeluaran,
  });

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  static String _toStr(dynamic value, [String fallback = '']) {
    if (value == null) return fallback;
    final str = value.toString().trim();
    if (str.isEmpty || str == 'null') return fallback;
    return str;
  }

  factory ReportEbpbDetailItemModel.fromJson(Map<String, dynamic> json) {
    return ReportEbpbDetailItemModel(
      id: _toInt(json['id']),
      noDoc: _toStr(json['fuel_inbound_open_no_doc'] ?? json['no_doc']),
      docType: _toStr(json['doc_type']),
      noIo: _toStr(json['no_io']),
      namaUnit: _toStr(json['nama_unit']),
      noPolisi: _toStr(json['no_polisi']),
      kmPengisian: _toDouble(json['km_pengisian']),
      statusSupir: _toStr(json['status_supir']),
      supirCheck: _toStr(json['supir_check']),
      jumlahPengisianSolar: _toDouble(json['jumlah_pengisian_solar']),
      tipeUnitIo: _toStr(json['tipe_unit_io']),
      hmKmAwal: _toDouble(json['hm_km_awal']),
      hmKmAkhir: _toDouble(json['hm_km_akhir']),
      varian: _toDouble(json['varian_liter'] ?? json['varian']),
      ratio: _toDouble(json['ratio']),
      estimasiLiter: _toDouble(
        json['estimasi_pengisian_solar'] ??
            json['estimasi_liter'] ??
            json['liter'],
      ),
      aktualLiter: _toDouble(
        json['aktual_pengisian_solar'] ??
            json['aktual_liter'] ??
            json['jumlah_pengisian_solar'] ??
            json['liter'],
      ),
      satuan: _toStr(json['satuan'], 'KM'),
      costCenter: _toStr(json['cost_center']),
      keterangan: _toStr(json['keterangan']),
      kategoriKendaraan: _toStr(json['kategori_kendaraan']),
      jenisPengeluaran: _toStr(json['jenis_pengeluaran']),
    );
  }
}

class ReportEbpbHeaderModel {
  final int id;
  final String noDoc;
  final String kodeUnit;
  final String namaUnit;
  final String dateInbound;
  final String createdBy;
  final String createdAt;
  final int totalDetails;
  final List<ReportEbpbDetailItemModel> details;

  const ReportEbpbHeaderModel({
    required this.id,
    required this.noDoc,
    required this.kodeUnit,
    required this.namaUnit,
    required this.dateInbound,
    required this.createdBy,
    required this.createdAt,
    required this.totalDetails,
    required this.details,
  });

  double get totalAktualLiter =>
      details.fold(0, (sum, item) => sum + item.aktualLiter);

  double get totalEstimasiLiter =>
      details.fold(0, (sum, item) => sum + item.estimasiLiter);

  int get itemCount => totalDetails > 0 ? totalDetails : details.length;

  factory ReportEbpbHeaderModel.fromJson(Map<String, dynamic> json) {
    final rawDetails = json['details'];
    final parsedDetails = rawDetails is List
        ? rawDetails
            .whereType<Map>()
            .map((e) => ReportEbpbDetailItemModel.fromJson(
                  Map<String, dynamic>.from(e),
                ))
            .toList()
        : <ReportEbpbDetailItemModel>[];

    return ReportEbpbHeaderModel(
      id: ReportEbpbDetailItemModel._toInt(json['id']),
      noDoc: ReportEbpbDetailItemModel._toStr(json['no_doc'], '-'),
      kodeUnit: ReportEbpbDetailItemModel._toStr(json['kode_unit']),
      namaUnit: ReportEbpbDetailItemModel._toStr(json['nama_unit']),
      dateInbound: ReportEbpbDetailItemModel._toStr(json['date_inbound'], '-'),
      createdBy: ReportEbpbDetailItemModel._toStr(json['created_by'], '-'),
      createdAt: ReportEbpbDetailItemModel._toStr(json['created_at']),
      totalDetails: ReportEbpbDetailItemModel._toInt(json['total_details']),
      details: parsedDetails,
    );
  }
}

class ReportEbpbApprovalModel {
  final String level;
  final String title;
  final String statusApprove;
  final String tglApprove;
  final String catatan;
  final bool isSign;

  const ReportEbpbApprovalModel({
    required this.level,
    required this.title,
    required this.statusApprove,
    required this.tglApprove,
    required this.catatan,
    required this.isSign,
  });

  factory ReportEbpbApprovalModel.fromJson(Map<String, dynamic> json) {
    final rawTitle =
        ReportEbpbDetailItemModel._toStr(json['title'], '-');
    final upperTitle = rawTitle.toUpperCase();
    final normalizedTitle =
        (upperTitle.contains('KERANI') || upperTitle.contains('KEPALA GUDANG'))
            ? 'Asst. Traksi'
            : rawTitle;

    return ReportEbpbApprovalModel(
      level: ReportEbpbDetailItemModel._toStr(
        json['level'] ?? json['level_approval'],
      ),
      title: normalizedTitle,
      statusApprove: ReportEbpbDetailItemModel._toStr(
        json['status_approve'],
        'PENDING',
      ).toUpperCase(),
      tglApprove: ReportEbpbDetailItemModel._toStr(json['tgl_approve'], '-'),
      catatan: ReportEbpbDetailItemModel._toStr(json['catatan']),
      isSign: json['is_sign'] == true,
    );
  }
}

class ReportEbpbDetailModel {
  final String noDoc;
  final String unit;
  final String dateInbound;
  final String createdBy;
  final String createdAt;
  final String pdfUrl;
  final List<ReportEbpbDetailItemModel> details;
  final List<ReportEbpbApprovalModel> approvals;

  const ReportEbpbDetailModel({
    required this.noDoc,
    required this.unit,
    required this.dateInbound,
    required this.createdBy,
    required this.createdAt,
    required this.pdfUrl,
    required this.details,
    required this.approvals,
  });

  double get totalAktualLiter =>
      details.fold(0, (sum, item) => sum + item.aktualLiter);

  double get totalEstimasiLiter =>
      details.fold(0, (sum, item) => sum + item.estimasiLiter);

  bool get isFullApproved =>
      approvals.isNotEmpty &&
      approvals.every((a) => a.statusApprove == 'APPROVED');

  bool get isRejected => approvals.any((a) => a.statusApprove == 'REJECTED');

  factory ReportEbpbDetailModel.fromJson(Map<String, dynamic> json) {
    final rawDetails = json['details'];
    final parsedDetails = rawDetails is List
        ? rawDetails
            .whereType<Map>()
            .map((e) => ReportEbpbDetailItemModel.fromJson(
                  Map<String, dynamic>.from(e),
                ))
            .toList()
        : <ReportEbpbDetailItemModel>[];

    final rawApprovals = json['approvals'];
    final parsedApprovals = rawApprovals is List
        ? rawApprovals
            .whereType<Map>()
            .map((e) => ReportEbpbApprovalModel.fromJson(
                  Map<String, dynamic>.from(e),
                ))
            .toList()
        : <ReportEbpbApprovalModel>[];

    int rankOf(ReportEbpbApprovalModel app) {
      final levelNum = RegExp(r'\d+').firstMatch(app.level);
      if (levelNum != null) return int.parse(levelNum.group(0)!);
      final upper = app.title.toUpperCase();
      if (upper.contains('ASST')) return 1;
      if (upper.contains('KASIE')) return 2;
      if (upper.contains('MANAGER')) return 3;
      return 99;
    }

    parsedApprovals.sort((a, b) => rankOf(a).compareTo(rankOf(b)));

    return ReportEbpbDetailModel(
      noDoc: ReportEbpbDetailItemModel._toStr(json['no_doc'], '-'),
      unit: ReportEbpbDetailItemModel._toStr(
        json['unit'] ?? json['kode_unit'],
        '-',
      ),
      dateInbound: ReportEbpbDetailItemModel._toStr(json['date_inbound'], '-'),
      createdBy: ReportEbpbDetailItemModel._toStr(json['created_by'], '-'),
      createdAt: ReportEbpbDetailItemModel._toStr(json['created_at']),
      pdfUrl: ReportEbpbDetailItemModel._toStr(json['pdf_url']),
      details: parsedDetails,
      approvals: parsedApprovals,
    );
  }
}
