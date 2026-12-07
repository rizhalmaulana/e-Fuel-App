import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:signature/signature.dart';
import 'package:e_fuel/configs/app_colors.dart';
import 'package:e_fuel/configs/app_fonts.dart';
import '../controllers/approval_controller.dart';

class ApprovalView extends GetView<ApprovalController> {
  const ApprovalView({super.key});

  static const Color _pageBg = Color(0xFFF6F8FB);
  static const Color _cardBorder = Color(0xFFE5ECF3);

  String _val(dynamic v, [String suffix = ""]) {
    if (v == null || v.toString().trim().isEmpty || v.toString() == 'null') {
      return '-';
    }
    return suffix.isEmpty ? v.toString() : '$v $suffix';
  }

  String _valNum(dynamic v, [String suffix = ""]) {
    if (v == null || v.toString().trim().isEmpty || v.toString() == 'null') {
      return '-';
    }
    final parsed = double.tryParse(v.toString());
    if (parsed == null) return _val(v, suffix);
    final str =
        parsed % 1 == 0 ? parsed.toInt().toString() : parsed.toStringAsFixed(2);
    return suffix.isEmpty ? str : '$str $suffix';
  }

  String _formatDensity(dynamic v) {
    if (v == null) return '-';
    double? val = double.tryParse(v.toString());
    if (val == null) return '-';
    if (val > 2.0) val = val / 10000.0;
    final str = val.toStringAsFixed(4);
    return str.contains('.')
        ? str.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '')
        : str;
  }

  String _formatTemperature(dynamic v, [String suffix = ""]) {
    if (v == null) return '-';
    double? val = double.tryParse(v.toString());
    if (val == null) return '-';
    if (val > 100.0) val = val / 100.0;
    final formatted = val.toStringAsFixed(2);
    return suffix.isEmpty ? formatted : '$formatted $suffix';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: Obx(() => Text(
              controller.currentPage.value == 0
                  ? 'Detail Penerimaan'
                  : 'Persetujuan BAST',
              style: AppFonts.fUrbanistBold16.copyWith(color: AppColors.primaryText),
            )),
        centerTitle: true,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Obx(() => _buildStepIndicator(controller.currentPage.value)),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.primaryText, size: 19),
          onPressed: () {
            if (controller.currentPage.value > 0) {
              controller.prevPage();
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
        return PageView(
          controller: controller.pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _buildSummaryStep(),
            _buildActionStep(),
          ],
        );
      }),
      bottomNavigationBar: Obx(() {
        if (controller.isLoading.value) return const SizedBox.shrink();
        return _buildBottomBar(controller.currentPage.value);
      }),
    );
  }

  Widget _buildStepIndicator(int step) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _cardBorder)),
      ),
      child: Row(
        children: [
          _buildStepPill(index: 1, label: 'Detail', isActive: step == 0, isDone: step > 0),
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              color: step > 0 ? AppColors.primary : _cardBorder,
            ),
          ),
          _buildStepPill(index: 2, label: 'Persetujuan', isActive: step == 1, isDone: false),
        ],
      ),
    );
  }

  Widget _buildStepPill({
    required int index,
    required String label,
    required bool isActive,
    required bool isDone,
  }) {
    final bg = (isActive || isDone) ? AppColors.primary : const Color(0xFFEFF3F8);
    final fg = (isActive || isDone) ? Colors.white : AppColors.secondaryText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: isDone
              ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
              : Text(
                  '$index',
                  style: AppFonts.fUrbanistBold12.copyWith(color: fg, fontSize: 11),
                ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppFonts.fUrbanistSemiBold12.copyWith(
            color: (isActive || isDone) ? AppColors.primary : AppColors.secondaryText,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(int step) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: _cardBorder)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: step == 0
            ? SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => controller.nextPage(),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Proses Dokumen',
                        style: AppFonts.fUrbanistBold14.copyWith(color: Colors.white),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded,
                          size: 18, color: Colors.white),
                    ],
                  ),
                ),
              )
            : Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error, width: 1.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => controller.submitDecision('REJECTED'),
                        child: Text(
                          'Tolak',
                          style: AppFonts.fUrbanistBold14.copyWith(color: AppColors.error),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => controller.submitDecision('APPROVED'),
                        child: Text(
                          'Setujui',
                          style: AppFonts.fUrbanistBold14.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // --- STEP 1: SUMMARY ---
  Widget _buildSummaryStep() {
    final data = controller.detailData;
    final volPengirim = _valNum(data['volume_pengirim'] ?? data['volume_vendor'], 'Ltr');
    final volKebun = _valNum(
      data['volume_yang_diterima'] ?? data['volume_aktual'] ?? data['volume_kebun'],
      'Ltr',
    );
    final varian = _valNum(
      data['varian_solar'] ??
          data['varian_volume'] ??
          data['var_solar_tangki'] ??
          data['varian'],
      'Ltr',
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero Summary Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.local_shipping_rounded,
                          color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _val(data['no_doc']),
                            style: AppFonts.fUrbanistBold14
                                .copyWith(color: AppColors.primaryText),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_val(data['date_inbound'])}  •  PO ${_val(data['no_po'])}',
                            style: AppFonts.fUrbanistMedium12
                                .copyWith(color: AppColors.secondaryText),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  decoration: BoxDecoration(
                    color: _pageBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      _buildHeroMetric('Vol. Pengirim', volPengirim),
                      _buildVerticalDivider(),
                      _buildHeroMetric('Vol. Kebun', volKebun,
                          valueColor: AppColors.primary),
                      _buildVerticalDivider(),
                      _buildHeroMetric('Selisih', varian),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Pengiriman & Pengangkut
          _buildInfoCard(
            icon: Icons.description_outlined,
            title: 'Pengiriman & Pengangkut',
            children: [
              _buildInfoRow('Jumlah PO', _valNum(data['volume_vendor'], 'Ltr')),
              _buildInfoRow('Density', _formatDensity(data['density_vendor'])),
              _buildInfoRow('Suhu (Obs)', _formatTemperature(data['temp_vendor'])),
              const Divider(height: 16, color: _cardBorder),
              _buildInfoRow('No. Polisi', _val(data['nopol_vendor'])),
              _buildInfoRow('Nama Sopir', _val(data['supir_vendor'])),
              _buildInfoRow(
                  'Kapasitas Tangki', _valNum(data['kapasitas_vendor'], 'Ltr')),
            ],
          ),

          const SizedBox(height: 12),

          // Pemeriksaan Tera & Segel
          _buildInfoCard(
            icon: Icons.verified_outlined,
            title: 'Pemeriksaan Tera & Segel',
            children: [
              _buildInfoRow('Tinggi Tera SPB', _valNum(data['terra_vendor'], 'mm')),
              _buildInfoRow('Tinggi Sounding', _valNum(data['terra_check'], 'mm')),
              _buildInfoRow('Selisih Tera', _valNum(data['terra_var'], 'mm')),
              _buildInfoRow('Nilai Kepekaan', _val(data['tangki_peka'], 'mm/Ltr')),
              _buildInfoRow(
                  'Selisih Volume', _valNum(data['selisih_vol_tera'], 'Ltr')),
              const Divider(height: 16, color: _cardBorder),
              _buildInfoRow('Segel Atas', _val(data['segel_tangki_atas'])),
              _buildInfoRow('Segel Bawah', _val(data['segel_tangki_bawah'])),
              _buildInfoRow('Kondisi Segel', _val(data['segel_kondisi'])),
            ],
          ),

          const SizedBox(height: 12),

          // Rincian Tangki
          _buildInfoCard(
            icon: Icons.propane_tank_outlined,
            title: 'Rincian Tangki',
            children: [
              if (data['tanks'] != null && (data['tanks'] as List).isNotEmpty)
                _buildTankList(data['tanks'])
              else
                Text(
                  'Tidak ada data tangki',
                  style: AppFonts.fUrbanistRegular12
                      .copyWith(color: AppColors.secondaryText),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // Riwayat Persetujuan
          _buildInfoCard(
            icon: Icons.fact_check_outlined,
            title: 'Riwayat Persetujuan',
            children: [
              if (data['approvals'] != null &&
                  (data['approvals'] as List).isNotEmpty)
                _buildApprovalTimeline(data['approvals'])
              else
                Text(
                  'Belum ada riwayat persetujuan',
                  style: AppFonts.fUrbanistRegular12
                      .copyWith(color: AppColors.secondaryText),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // --- STEP 2: ACTION ---
  Widget _buildActionStep() {
    final data = controller.detailData;
    final dateInbound = _val(data['date_inbound']);
    final volume = _valNum(
      data['volume_yang_diterima'] ?? data['volume_aktual'] ?? 0,
      'Ltr',
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Compact Summary Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primary.withOpacity(0.22)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.receipt_long_rounded,
                      color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.noBast,
                        style: AppFonts.fUrbanistBold14
                            .copyWith(color: AppColors.primaryText),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        dateInbound,
                        style: AppFonts.fUrbanistMedium12
                            .copyWith(color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    volume,
                    style: AppFonts.fUrbanistBold12
                        .copyWith(color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Catatan Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Catatan',
                  style: AppFonts.fUrbanistBold14
                      .copyWith(color: AppColors.primaryText),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: controller.noteController,
                  maxLines: 2,
                  style: AppFonts.fUrbanistMedium14
                      .copyWith(color: AppColors.darkText),
                  decoration: InputDecoration(
                    hintText: 'Tulis catatan (wajib jika ditolak)',
                    hintStyle: AppFonts.fUrbanistRegular12
                        .copyWith(color: Colors.grey.shade400),
                    filled: true,
                    fillColor: _pageBg,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: _cardBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: _cardBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Signature Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tanda Tangan',
                      style: AppFonts.fUrbanistBold14
                          .copyWith(color: AppColors.primaryText),
                    ),
                    InkWell(
                      onTap: () => controller.signatureController.clear(),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.refresh_rounded,
                                size: 14, color: AppColors.error),
                            const SizedBox(width: 4),
                            Text(
                              'Ulangi',
                              style: AppFonts.fUrbanistSemiBold12
                                  .copyWith(color: AppColors.error),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  height: 165,
                  decoration: BoxDecoration(
                    color: _pageBg,
                    border: Border.all(color: _cardBorder),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      children: [
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.draw_rounded,
                                  color: Colors.grey.shade300, size: 28),
                              const SizedBox(height: 6),
                              Text(
                                'Tanda tangan di sini',
                                style: AppFonts.fUrbanistRegular12
                                    .copyWith(color: Colors.grey.shade400),
                              ),
                            ],
                          ),
                        ),
                        Signature(
                          controller: controller.signatureController,
                          backgroundColor: Colors.transparent,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroMetric(String label, String value, {Color? valueColor}) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: AppFonts.fUrbanistMedium10
                .copyWith(color: AppColors.secondaryText),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: AppFonts.fUrbanistBold12
                .copyWith(color: valueColor ?? AppColors.primaryText),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(width: 1, height: 28, color: _cardBorder);
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppFonts.fUrbanistBold14
                    .copyWith(color: AppColors.primaryText),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: AppFonts.fUrbanistMedium12
                  .copyWith(color: AppColors.secondaryText),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppFonts.fUrbanistSemiBold12
                  .copyWith(color: AppColors.primaryText),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApprovalTimeline(List approvals) {
    final sorted = List.from(approvals)
      ..sort((a, b) => (a['id'] ?? 0).compareTo(b['id'] ?? 0));

    return Column(
      children: List.generate(sorted.length, (index) {
        final appv = sorted[index];
        final isLast = index == sorted.length - 1;
        final status = (appv['status_approve'] ?? 'PENDING').toString().toUpperCase();

        String title = appv['level_title']?.toString() ?? '-';
        if (index == 0) title = 'Kepala Gudang';
        if (index == 1) title = 'Kasie';
        if (index == 2) title = 'Manager';

        final note = (appv['catatan'] ?? '').toString().trim();
        final rawDate = (appv['tgl_approve'] ?? '').toString();
        String dateFormatted = '-';
        if (rawDate.isNotEmpty && rawDate != 'null') {
          final parsed = DateTime.tryParse(rawDate);
          if (parsed != null) {
            final dt = parsed.toLocal();
            dateFormatted =
                '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
          } else {
            dateFormatted = rawDate;
          }
        }

        final statusColor = status == 'APPROVED'
            ? AppColors.success
            : status == 'REJECTED'
                ? AppColors.error
                : AppColors.primaryOrange;
        final statusIcon = status == 'APPROVED'
            ? Icons.check_circle_rounded
            : status == 'REJECTED'
                ? Icons.cancel_rounded
                : Icons.schedule_rounded;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Icon(statusIcon, color: statusColor, size: 20),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 3),
                        color: _cardBorder,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: AppFonts.fUrbanistBold12
                                  .copyWith(color: AppColors.primaryText),
                            ),
                          ),
                          Text(
                            dateFormatted,
                            style: AppFonts.fUrbanistRegular10
                                .copyWith(color: AppColors.secondaryText),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          status,
                          style: AppFonts.fUrbanistBold10
                              .copyWith(color: statusColor),
                        ),
                      ),
                      if (note.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _pageBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: _cardBorder),
                          ),
                          child: Text(
                            note,
                            style: AppFonts.fUrbanistRegular12
                                .copyWith(color: AppColors.darkText),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildTankList(List tanksRaw) {
    final List uniqueTanks = [];
    final seenCodes = <String>{};
    for (final t in tanksRaw) {
      final code = t['kode_tank']?.toString() ?? '';
      if (!seenCodes.contains(code)) {
        seenCodes.add(code);
        uniqueTanks.add(t);
      }
    }
    uniqueTanks.sort(
      (a, b) => (a['kode_tank']?.toString() ?? '')
          .compareTo(b['kode_tank']?.toString() ?? ''),
    );

    return Column(
      children: uniqueTanks.map((tank) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: _pageBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.storage_rounded,
                      size: 15, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    tank['nama_tank']?.toString() ??
                        tank['kode_tank']?.toString() ??
                        'Tangki',
                    style: AppFonts.fUrbanistBold12
                        .copyWith(color: AppColors.primaryText),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildTankMetric(
                    'Awal',
                    _valNum(tank['tinggi_terkini_cm'], 'mm'),
                    _valNum(tank['volume_terkini_liter'], 'Ltr'),
                  ),
                  _buildVerticalDivider(),
                  _buildTankMetric(
                    'Akhir',
                    _valNum(tank['tinggi_akhir_cm'], 'mm'),
                    _valNum(tank['volume_akhir_liter'], 'Ltr'),
                  ),
                  _buildVerticalDivider(),
                  _buildTankMetric(
                    'Masuk',
                    _valNum(tank['tinggi_var_cm'], 'mm'),
                    '+${_valNum(tank['volume_var_liter'], 'Ltr')}',
                    highlight: true,
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTankMetric(
    String label,
    String tinggi,
    String volume, {
    bool highlight = false,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppFonts.fUrbanistMedium10
                  .copyWith(color: AppColors.secondaryText),
            ),
            const SizedBox(height: 2),
            Text(
              tinggi,
              style: AppFonts.fUrbanistRegular10
                  .copyWith(color: AppColors.secondaryText),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              volume,
              style: AppFonts.fUrbanistBold12.copyWith(
                color: highlight ? AppColors.primary : AppColors.primaryText,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
