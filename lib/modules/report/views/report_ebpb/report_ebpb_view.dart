import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../configs/app_colors.dart';
import '../../../../configs/app_fonts.dart';
import '../../../../datas/models/report/report_ebpb_model.dart';
import '../../../../routes/app_pages.dart';
import '../../controllers/report_ebpb_controller.dart';

class ReportEbpbView extends GetView<ReportEbpbController> {
  const ReportEbpbView({super.key});

  static const Color _pageBg = Color(0xFFF6F8FB);
  static const Color _cardBorder = Color(0xFFE5ECF3);

  String _formatLiter(double value) {
    final formatted =
        value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(2);
    return '$formatted Ltr';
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
        title: Obx(() => Text(
              controller.title.value,
              style: AppFonts.fUrbanistBold16
                  .copyWith(color: AppColors.primaryText),
            )),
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
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildFilterBar(context),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                final items = controller.filteredList;
                if (items.isEmpty) {
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: controller.fetchEbpbList,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.45,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.receipt_long_outlined,
                                    size: 48, color: Colors.grey.shade300),
                                const SizedBox(height: 10),
                                Text(
                                  'Belum ada data E-BPB',
                                  style: AppFonts.fUrbanistSemiBold14
                                      .copyWith(color: AppColors.secondaryText),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: controller.fetchEbpbList,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: items.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _buildSummaryStrip(
                          docCount: items.length,
                          txCount: controller.totalDetailItems,
                          totalAktual: controller.totalAktualLiter,
                        );
                      }
                      return _buildHeaderCard(items[index - 1]);
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Obx(() {
                  final hasDate = controller.selectedDate.value.isNotEmpty;
                  return InkWell(
                    onTap: () => controller.pickDate(context),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: _pageBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: hasDate
                              ? AppColors.primary.withOpacity(0.4)
                              : _cardBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: hasDate
                                ? AppColors.primary
                                : AppColors.secondaryText,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              hasDate
                                  ? _formatDate(controller.selectedDate.value)
                                  : 'Semua Tanggal',
                              style: AppFonts.fUrbanistSemiBold12.copyWith(
                                color: hasDate
                                    ? AppColors.primary
                                    : AppColors.primaryText,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (hasDate)
                            GestureDetector(
                              onTap: controller.clearDateFilter,
                              child: const Icon(Icons.close_rounded,
                                  size: 16, color: AppColors.secondaryText),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(width: 10),
              Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 15, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      controller.activeKodeUnit.isEmpty
                          ? '-'
                          : controller.activeKodeUnit,
                      style: AppFonts.fUrbanistBold12
                          .copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 42,
            child: Obx(() => TextField(
                  controller: controller.searchController,
                  onChanged: (v) => controller.searchQuery.value = v,
                  style: AppFonts.fUrbanistMedium12
                      .copyWith(color: AppColors.primaryText),
                  decoration: InputDecoration(
                    hintText: 'Cari No. E-BPB, pembuat, atau supir...',
                    hintStyle: AppFonts.fUrbanistRegular12
                        .copyWith(color: Colors.grey.shade400),
                    prefixIcon: const Icon(Icons.search_rounded,
                        size: 18, color: AppColors.secondaryText),
                    suffixIcon: controller.searchQuery.value.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded,
                                size: 17, color: AppColors.secondaryText),
                            onPressed: controller.clearSearch,
                          )
                        : null,
                    filled: true,
                    fillColor: _pageBg,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 0),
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
                )),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStrip({
    required int docCount,
    required int txCount,
    required double totalAktual,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.16)),
      ),
      child: Row(
        children: [
          _buildSummaryCol('Dokumen', '$docCount E-BPB'),
          Container(
              width: 1,
              height: 24,
              color: AppColors.primary.withOpacity(0.18)),
          _buildSummaryCol('Transaksi', '$txCount Item'),
          Container(
              width: 1,
              height: 24,
              color: AppColors.primary.withOpacity(0.18)),
          _buildSummaryCol('Total Aktual', _formatLiter(totalAktual),
              highlight: true),
        ],
      ),
    );
  }

  Widget _buildSummaryCol(String label, String value,
      {bool highlight = false}) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: AppFonts.fUrbanistMedium10
                .copyWith(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppFonts.fUrbanistBold12.copyWith(
              color: highlight ? AppColors.primary : AppColors.primaryText,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(ReportEbpbHeaderModel item) {
    final unitText = item.namaUnit.isNotEmpty
        ? '${item.namaUnit} (${item.kodeUnit})'
        : item.kodeUnit;

    return InkWell(
      onTap: () {
        Get.toNamed(
          Routes.REPORT_DETAIL_EBPB,
          arguments: {
            'no_doc': item.noDoc,
            'nama_unit': item.namaUnit,
          },
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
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
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.receipt_long_rounded,
                      size: 18, color: AppColors.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.noDoc,
                        style: AppFonts.fUrbanistBold14
                            .copyWith(color: AppColors.primaryText),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_formatDate(item.dateInbound)}  •  ${item.createdBy}',
                        style: AppFonts.fUrbanistMedium12
                            .copyWith(color: AppColors.secondaryText),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.secondaryText, size: 22),
              ],
            ),
            if (unitText.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.apartment_rounded,
                      size: 13, color: AppColors.secondaryText),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      unitText,
                      style: AppFonts.fUrbanistRegular12
                          .copyWith(color: AppColors.secondaryText),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              decoration: BoxDecoration(
                color: _pageBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  _buildMetric('Item', '${item.itemCount} Unit'),
                  Container(width: 1, height: 24, color: _cardBorder),
                  _buildMetric('Estimasi', _formatLiter(item.totalEstimasiLiter)),
                  Container(width: 1, height: 24, color: _cardBorder),
                  _buildMetric(
                    'Aktual',
                    _formatLiter(item.totalAktualLiter),
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value, {Color? color}) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: AppFonts.fUrbanistMedium10
                .copyWith(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppFonts.fUrbanistBold12
                .copyWith(color: color ?? AppColors.primaryText),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
