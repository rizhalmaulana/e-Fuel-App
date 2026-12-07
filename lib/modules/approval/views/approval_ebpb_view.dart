import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:signature/signature.dart';
import 'package:e_fuel/configs/app_colors.dart';
import 'package:e_fuel/configs/app_fonts.dart';
import '../controllers/approval_ebpb_controller.dart';

class ApprovalEbpbView extends GetView<ApprovalEbpbController> {
  const ApprovalEbpbView({super.key});

  static const Color _pageBg = Color(0xFFF6F8FB);
  static const Color _cardBorder = Color(0xFFE5ECF3);

  String _val(dynamic value, [String suffix = '']) {
    if (value == null || value.toString().trim().isEmpty || value == 'null') {
      return '-';
    }
    return suffix.isEmpty ? value.toString() : '$value $suffix';
  }

  String _formatLiter(dynamic value, [String suffix = 'Ltr']) {
    if (value == null || value.toString().trim().isEmpty || value == 'null') {
      return '-';
    }
    final parsed = double.tryParse(value.toString());
    if (parsed == null) return '-';
    final formatted =
        parsed % 1 == 0 ? parsed.toInt().toString() : parsed.toStringAsFixed(2);
    return suffix.isEmpty ? formatted : '$formatted $suffix';
  }

  double _sumDetails(List<dynamic> details, List<String> keys) {
    double total = 0;
    for (final item in details) {
      if (item is! Map) continue;
      for (final k in keys) {
        if (item[k] != null) {
          total += double.tryParse(item[k].toString()) ?? 0;
          break;
        }
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: Obx(() => Text(
              controller.currentPage.value == 0
                  ? 'Detail E-BPB'
                  : 'Persetujuan E-BPB',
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

        final data = controller.detailData;
        if (data.isEmpty) {
          return Center(
            child: Text(
              'Data tidak ditemukan',
              style: AppFonts.fUrbanistMedium14
                  .copyWith(color: AppColors.secondaryText),
            ),
          );
        }

        return PageView(
          controller: controller.pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _buildSummaryStep(data),
            _buildActionStep(data),
          ],
        );
      }),
      bottomNavigationBar: Obx(() {
        if (controller.isLoading.value || controller.detailData.isEmpty) {
          return const SizedBox.shrink();
        }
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

  Widget _buildSummaryStep(Map<String, dynamic> data) {
    final details = (data['details'] as List?) ?? [];
    final approvals = (data['approvals'] as List?) ?? [];
    final totalEstimasi =
        _sumDetails(details, ['estimasi_pengisian_solar', 'estimasi_liter', 'liter']);
    final totalAktual =
        _sumDetails(details, ['aktual_pengisian_solar', 'aktual_liter', 'liter']);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderCard(
            data: data,
            totalItems: details.length,
            totalEstimasi: totalEstimasi,
            totalAktual: totalAktual,
          ),
          const SizedBox(height: 14),
          _buildSectionHeader(
            Icons.local_gas_station_outlined,
            'Daftar Transaksi (${details.length})',
          ),
          const SizedBox(height: 8),
          if (details.isNotEmpty)
            _buildDetailsList(details)
          else
            _buildEmptyCard('Tidak ada rincian transaksi'),
          const SizedBox(height: 14),
          _buildSectionHeader(Icons.fact_check_outlined, 'Riwayat Persetujuan'),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _cardBorder),
            ),
            child: approvals.isNotEmpty
                ? _buildApprovalTimeline(approvals)
                : Text(
                    'Belum ada riwayat persetujuan',
                    style: AppFonts.fUrbanistRegular12
                        .copyWith(color: AppColors.secondaryText),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionStep(Map<String, dynamic> data) {
    final details = (data['details'] as List?) ?? [];
    final totalAktual =
        _sumDetails(details, ['aktual_pengisian_solar', 'aktual_liter', 'liter']);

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
                        controller.noDoc,
                        style: AppFonts.fUrbanistBold14
                            .copyWith(color: AppColors.primaryText),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_val(data['date_inbound'])}  •  ${details.length} Transaksi',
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
                    _formatLiter(totalAktual),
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

  Widget _buildHeaderCard({
    required Map<String, dynamic> data,
    required int totalItems,
    required double totalEstimasi,
    required double totalAktual,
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
              Container(
                padding: const EdgeInsets.all(9),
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
                      _val(data['no_doc']),
                      style: AppFonts.fUrbanistBold14
                          .copyWith(color: AppColors.primaryText),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_val(data['unit'])}  •  ${_val(data['date_inbound'])}  •  ${_val(data['created_by'])}',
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
                _buildHeroMetric('Transaksi', '$totalItems Item'),
                Container(width: 1, height: 28, color: _cardBorder),
                _buildHeroMetric('Estimasi', _formatLiter(totalEstimasi)),
                Container(width: 1, height: 28, color: _cardBorder),
                _buildHeroMetric(
                  'Total Aktual',
                  _formatLiter(totalAktual),
                  valueColor: AppColors.primary,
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

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.primary),
        const SizedBox(width: 7),
        Text(
          title,
          style: AppFonts.fUrbanistBold14.copyWith(color: AppColors.primaryText),
        ),
      ],
    );
  }

  Widget _buildEmptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _cardBorder),
      ),
      child: Text(
        message,
        style: AppFonts.fUrbanistRegular12
            .copyWith(color: AppColors.secondaryText),
      ),
    );
  }

  Widget _buildDetailsList(List<dynamic> details) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: details.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = Map<String, dynamic>.from(details[index] as Map);
        final est =
            double.tryParse(item['estimasi_pengisian_solar']?.toString() ?? '') ?? 0;
        final akt =
            double.tryParse(item['aktual_pengisian_solar']?.toString() ?? '') ?? 0;
        final isDeviating = (est - akt).abs() > 5;
        final satuan = _val(item['satuan']);

        return Container(
          padding: const EdgeInsets.all(13),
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
                  Expanded(
                    child: Text(
                      _val(item['nama_unit']),
                      style: AppFonts.fUrbanistBold14
                          .copyWith(color: AppColors.primaryText),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _pageBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _cardBorder),
                    ),
                    child: Text(
                      item['no_polisi'] != null &&
                              item['no_polisi'].toString().trim().isNotEmpty
                          ? _val(item['no_polisi'])
                          : _val(item['no_io']),
                      style: AppFonts.fUrbanistSemiBold10
                          .copyWith(color: AppColors.secondaryText),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildDataColumn('Supir', _val(item['supir_check'])),
                  _buildDataColumn('Tipe',
                      '${_val(item['tipe_unit_io'])} (${_val(item['kategori_kendaraan'])})'),
                  _buildDataColumn('Jenis', _val(item['jenis_pengeluaran'])),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildDataColumn('Awal ($satuan)', _val(item['hm_km_awal'])),
                  _buildDataColumn('Akhir ($satuan)', _val(item['hm_km_akhir'])),
                  _buildDataColumn(
                      'Selisih', _val(item['varian_liter'] ?? item['varian'])),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: isDeviating
                      ? AppColors.primaryOrange.withOpacity(0.07)
                      : _pageBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isDeviating
                        ? AppColors.primaryOrange.withOpacity(0.3)
                        : _cardBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estimasi',
                            style: AppFonts.fUrbanistMedium10
                                .copyWith(color: AppColors.secondaryText),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatLiter(item['estimasi_pengisian_solar']),
                            style: AppFonts.fUrbanistBold14
                                .copyWith(color: AppColors.primaryText),
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 26, color: _cardBorder),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Aktual',
                                style: AppFonts.fUrbanistMedium10
                                    .copyWith(color: AppColors.secondaryText),
                              ),
                              if (isDeviating) ...[
                                const SizedBox(width: 4),
                                const Icon(Icons.warning_amber_rounded,
                                    size: 13, color: AppColors.primaryOrange),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatLiter(item['aktual_pengisian_solar']),
                            style: AppFonts.fUrbanistBold14.copyWith(
                              color: isDeviating
                                  ? AppColors.primaryOrange
                                  : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildApprovalTimeline(List<dynamic> approvals) {
    return Column(
      children: List.generate(approvals.length, (index) {
        final app = Map<String, dynamic>.from(approvals[index] as Map);
        final isLast = index == approvals.length - 1;
        final status = _val(app['status_approve']).toUpperCase();
        final title = _val(app['title']);
        final dateFormatted = _val(app['tgl_approve']);
        final note = (app['catatan'] ?? '').toString().trim();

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

  Widget _buildDataColumn(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppFonts.fUrbanistMedium10
                .copyWith(color: AppColors.secondaryText, fontSize: 10),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppFonts.fUrbanistSemiBold12
                .copyWith(color: AppColors.primaryText),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
