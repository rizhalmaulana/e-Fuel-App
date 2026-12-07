import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../configs/app_colors.dart';
import '../../../../configs/app_fonts.dart';
import '../../../../datas/models/report/report_ebpb_model.dart';
import '../../controllers/report_detail_ebpb_controller.dart';

class ReportDetailEbpbView extends GetView<ReportDetailEbpbController> {
  const ReportDetailEbpbView({super.key});

  static const Color _pageBg = Color(0xFFF6F8FB);
  static const Color _cardBorder = Color(0xFFE5ECF3);

  String _formatLiter(double value) {
    final formatted =
        value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(2);
    return '$formatted Ltr';
  }

  String _formatNum(double value) {
    return value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(2);
  }

  String _formatDate(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw.isEmpty ? '-' : raw;
    return DateFormat('dd MMM yyyy', 'id_ID').format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: Text(
          'Detail Laporan E-BPB',
          style: AppFonts.fUrbanistBold16.copyWith(color: AppColors.primaryText),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.primaryText, size: 19),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: _cardBorder),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final data = controller.detail.value;
        if (data == null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline_rounded,
                    size: 42, color: Colors.grey.shade400),
                const SizedBox(height: 8),
                Text(
                  'Detail E-BPB tidak tersedia',
                  style: AppFonts.fUrbanistSemiBold14
                      .copyWith(color: AppColors.secondaryText),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: controller.fetchDetail,
                  icon: const Icon(Icons.refresh_rounded,
                      size: 18, color: AppColors.primary),
                  label: Text(
                    'Muat Ulang',
                    style: AppFonts.fUrbanistBold12
                        .copyWith(color: AppColors.primary),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: controller.fetchDetail,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderCard(data),
                const SizedBox(height: 14),
                _buildSectionHeader(
                  Icons.local_gas_station_outlined,
                  'Rincian Pengeluaran (${data.details.length})',
                ),
                const SizedBox(height: 8),
                if (data.details.isEmpty)
                  _buildEmptyCard('Tidak ada rincian unit')
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: data.details.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _buildDetailItemCard(data.details[i]),
                  ),
                const SizedBox(height: 14),
                _buildSectionHeader(
                    Icons.fact_check_outlined, 'Riwayat Persetujuan'),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _cardBorder),
                  ),
                  child: data.approvals.isEmpty
                      ? Text(
                          'Belum ada riwayat persetujuan',
                          style: AppFonts.fUrbanistRegular12
                              .copyWith(color: AppColors.secondaryText),
                        )
                      : _buildApprovalTimeline(data.approvals),
                ),
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: Obx(() {
        final data = controller.detail.value;
        if (controller.isLoading.value || data == null) {
          return const SizedBox.shrink();
        }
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
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: controller.isDownloadingPdf.value
                    ? null
                    : controller.downloadAndOpenPdf,
                icon: controller.isDownloadingPdf.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.picture_as_pdf_rounded,
                        size: 19, color: Colors.white),
                label: Text(
                  controller.isDownloadingPdf.value
                      ? 'Mengunduh PDF...'
                      : 'Unduh PDF E-BPB',
                  style:
                      AppFonts.fUrbanistBold14.copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildHeaderCard(ReportEbpbDetailModel data) {
    final statusLabel = data.isFullApproved
        ? 'Disetujui'
        : data.isRejected
            ? 'Ditolak'
            : 'Menunggu';
    final statusColor = data.isFullApproved
        ? AppColors.success
        : data.isRejected
            ? AppColors.error
            : AppColors.primaryOrange;

    final unitLabel = (controller.namaUnitArg != null &&
            controller.namaUnitArg!.trim().isNotEmpty)
        ? '${controller.namaUnitArg} (${data.unit})'
        : data.unit;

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
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      data.noDoc,
                      style: AppFonts.fUrbanistBold14
                          .copyWith(color: AppColors.primaryText),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$unitLabel  •  ${_formatDate(data.dateInbound)}',
                      style: AppFonts.fUrbanistMedium12
                          .copyWith(color: AppColors.secondaryText),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Pembuat: ${data.createdBy}',
                      style: AppFonts.fUrbanistRegular12
                          .copyWith(color: AppColors.secondaryText),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  statusLabel,
                  style: AppFonts.fUrbanistBold10.copyWith(color: statusColor),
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
                _buildHeroMetric('Transaksi', '${data.details.length} Item'),
                Container(width: 1, height: 28, color: _cardBorder),
                _buildHeroMetric(
                    'Estimasi', _formatLiter(data.totalEstimasiLiter)),
                Container(width: 1, height: 28, color: _cardBorder),
                _buildHeroMetric(
                  'Total Aktual',
                  _formatLiter(data.totalAktualLiter),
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

  Widget _buildEmptyCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _cardBorder),
      ),
      child: Text(
        text,
        style: AppFonts.fUrbanistRegular12
            .copyWith(color: AppColors.secondaryText),
      ),
    );
  }

  Widget _buildDetailItemCard(ReportEbpbDetailItemModel item) {
    final isDeviating = (item.estimasiLiter - item.aktualLiter).abs() > 5;
    final title = item.namaUnit.isNotEmpty
        ? item.namaUnit
        : (item.noIo.isNotEmpty ? item.noIo : item.noDoc);
    final badge = item.noPolisi.isNotEmpty ? item.noPolisi : item.noIo;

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppFonts.fUrbanistBold14
                          .copyWith(color: AppColors.primaryText),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.noDoc.isNotEmpty)
                      Text(
                        item.noDoc,
                        style: AppFonts.fUrbanistRegular10
                            .copyWith(color: AppColors.secondaryText),
                      ),
                  ],
                ),
              ),
              if (badge.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _pageBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _cardBorder),
                  ),
                  child: Text(
                    badge,
                    style: AppFonts.fUrbanistSemiBold10
                        .copyWith(color: AppColors.secondaryText),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildDataCol(
                  'Supir', item.supirCheck.isEmpty ? '-' : item.supirCheck),
              _buildDataCol('Tipe',
                  '${item.tipeUnitIo.isEmpty ? '-' : item.tipeUnitIo} (${item.kategoriKendaraan.isEmpty ? '-' : item.kategoriKendaraan})'),
              _buildDataCol(
                  'Jenis',
                  item.jenisPengeluaran.isEmpty
                      ? '-'
                      : item.jenisPengeluaran),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildDataCol(
                  'Awal (${item.satuan})', _formatNum(item.hmKmAwal)),
              _buildDataCol(
                  'Akhir (${item.satuan})', _formatNum(item.hmKmAkhir)),
              _buildDataCol('Rasio', _formatNum(item.ratio)),
            ],
          ),
          if (item.costCenter.isNotEmpty && item.costCenter != '-' ||
              item.keterangan.isNotEmpty && item.keterangan != '-') ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (item.costCenter.isNotEmpty && item.costCenter != '-')
                  _buildDataCol('Cost Center', item.costCenter),
                if (item.keterangan.isNotEmpty && item.keterangan != '-')
                  _buildDataCol('Keterangan', item.keterangan),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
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
                        _formatLiter(item.estimasiLiter),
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
                        _formatLiter(item.aktualLiter),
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
  }

  Widget _buildDataCol(String label, String value) {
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

  Widget _buildApprovalTimeline(List<ReportEbpbApprovalModel> approvals) {
    return Column(
      children: List.generate(approvals.length, (index) {
        final app = approvals[index];
        final isLast = index == approvals.length - 1;
        final statusColor = app.statusApprove == 'APPROVED'
            ? AppColors.success
            : app.statusApprove == 'REJECTED'
                ? AppColors.error
                : AppColors.primaryOrange;
        final statusIcon = app.statusApprove == 'APPROVED'
            ? Icons.check_circle_rounded
            : app.statusApprove == 'REJECTED'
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
                              app.title,
                              style: AppFonts.fUrbanistBold12
                                  .copyWith(color: AppColors.primaryText),
                            ),
                          ),
                          Text(
                            app.tglApprove,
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
                          app.statusApprove,
                          style: AppFonts.fUrbanistBold10
                              .copyWith(color: statusColor),
                        ),
                      ),
                      if (app.catatan.isNotEmpty) ...[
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
                            app.catatan,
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
}
