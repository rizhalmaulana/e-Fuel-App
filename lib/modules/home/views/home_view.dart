import 'package:e_fuel/modules/home/views/home_skeleton_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:e_fuel/configs/app_colors.dart';
import 'package:e_fuel/configs/app_config.dart';
import 'package:e_fuel/configs/app_fonts.dart';

import '../../../helpers/text_convert_helper.dart';
import '../../../widgets/component/safe_bottom_sheet.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 60),
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Obx(() => Text(
                      'Hi, ${controller.userName.value}',
                      style: AppFonts.fUrbanistBold16.copyWith(color: AppColors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )),
                  ),
                  const SizedBox(width: 8),
                  _buildUnitSelector(context),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_none, color: AppColors.white, size: 24),
                  onPressed: () {},
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(width: 8),
                _buildProfileAvatar(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitSelector(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Obx(() {
      final isMultiUnit = controller.availableUnits.length > 1;
      final decoration = BoxDecoration(
        color: AppColors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.white.withOpacity(0.3), width: 1),
      );

      Widget unitContent = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              controller.unitTitle.value,
              style: AppFonts.fUrbanistSemiBold12.copyWith(color: AppColors.white),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isMultiUnit) ...[
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down, color: AppColors.white, size: 16),
          ]
        ],
      );

      if (isMultiUnit) {
        return PopupMenuButton<Map<String, dynamic>>(
          offset: const Offset(0, 35),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onSelected: (unit) => controller.switchUnit(unit),
          itemBuilder: (context) => controller.availableUnits.map((u) {
            return PopupMenuItem(
              value: u,
              height: 40,
              child: Text("${u['kode_unit']} - ${u['nama_unit']}", style: AppFonts.fUrbanistMedium12),
            );
          }).toList(),
          child: Container(
            constraints: BoxConstraints(maxWidth: screenWidth * 0.4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: decoration,
            child: unitContent,
          ),
        );
      } else {
        return Container(
          constraints: BoxConstraints(maxWidth: screenWidth * 0.4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: decoration,
          child: unitContent,
        );
      }
    });
  }

  Widget _buildProfileAvatar() {
    return Builder(
      builder: (avatarContext) => PopupMenuButton<String>(
        offset: const Offset(0, 45),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onSelected: (val) {
          if (val == 'logout') {
            controller.logout();
          } else if (val == 'info') {
            _showProfileInfoSheet(avatarContext);
          }
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: 'info',
            child: _popItem(Icons.person_outline, 'Info Profile'),
          ),
          PopupMenuItem<String>(
            enabled: false,
            height: 34,
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: AppColors.secondaryText,
                  size: 16,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'v${AppConfig.displayVersion}',
                    style: AppFonts.fUrbanistMedium12.copyWith(
                      color: AppColors.secondaryText,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const PopupMenuDivider(),
          PopupMenuItem(
            value: 'logout',
            child: _popItem(
              Icons.logout,
              'Keluar',
              color: AppColors.alertSoftRed,
            ),
          ),
        ],
        child: CircleAvatar(
          backgroundColor: AppColors.white,
          radius: 20,
          child: Obx(() => Text(
                controller.profileInitials.value,
                style: AppFonts.fUrbanistBold14.copyWith(
                  color: AppColors.primary,
                ),
              )),
        ),
      ),
    );
  }

  void _showProfileInfoSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => SafeBottomSheetContainer(
        topRadius: 20,
        contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primary.withOpacity(0.12),
                  child: Obx(() => Text(
                        controller.profileInitials.value,
                        style: AppFonts.fUrbanistBold16.copyWith(
                          color: AppColors.primary,
                        ),
                      )),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.userName.value,
                            style: AppFonts.fUrbanistBold16.copyWith(
                              color: AppColors.primaryText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            controller.userAddress.value,
                            style: AppFonts.fUrbanistMedium12.copyWith(
                              color: AppColors.secondaryText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      )),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F8FB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _buildProfileInfoRow('Versi Aplikasi', AppConfig.baseVersion),
                  const Divider(height: 16),
                  _buildProfileInfoRow(
                    'Versi Patch',
                    AppConfig.patchLabel,
                    highlight: AppConfig.patchNumber != null,
                  ),
                  const Divider(height: 16),
                  _buildProfileInfoRow('Environment', AppConfig.envLabel),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.of(sheetCtx).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Tutup',
                  style: AppFonts.fUrbanistBold14.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileInfoRow(
    String label,
    String value, {
    bool highlight = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppFonts.fUrbanistMedium12.copyWith(
            color: AppColors.secondaryText,
          ),
        ),
        Text(
          value,
          style: AppFonts.fUrbanistBold12.copyWith(
            color: highlight ? AppColors.primary : AppColors.primaryText,
          ),
        ),
      ],
    );
  }

  Widget _popItem(IconData icon, String label, {Color color = AppColors.darkText}) {
    return Row(children: [Icon(icon, color: color, size: 20), const SizedBox(width: 12), Text(label, style: AppFonts.fUrbanistMedium14.copyWith(color: color))]);
  }

  Widget _buildTotalVolumeCardSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Modern slim animated progress bar saat sedang refresh
              Obx(() => AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    height: controller.isRefreshing.value ? 3 : 0,
                    child: controller.isRefreshing.value
                        ? LinearProgressIndicator(
                            backgroundColor: AppColors.primary.withOpacity(0.12),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.secondary,
                            ),
                          )
                        : const SizedBox.shrink(),
                  )),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // (Total Volume)
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "Total Volume",
                                    style: AppFonts.fUrbanistMedium12
                                        .copyWith(color: AppColors.secondaryText),
                                  ),
                                  const SizedBox(width: 6),
                                  Obx(() {
                                    if (controller.isRefreshing.value) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Sync...',
                                          style: AppFonts.fUrbanistSemiBold10
                                              .copyWith(
                                            color: AppColors.primary,
                                            fontSize: 9,
                                          ),
                                        ),
                                      );
                                    }
                                    if (controller.lastSyncLabel.value.isNotEmpty &&
                                        !controller.showOfflineBanner) {
                                      return Flexible(
                                        child: Text(
                                          '• ${controller.lastSyncLabel.value}',
                                          style: AppFonts.fUrbanistRegular10
                                              .copyWith(
                                            color: AppColors.secondary,
                                            fontSize: 9,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    }
                                    return const SizedBox.shrink();
                                  }),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Obx(() {
                                if (controller.isRefreshing.value) {
                                  return Shimmer.fromColors(
                                    baseColor: Colors.grey.shade300,
                                    highlightColor: Colors.grey.shade100,
                                    child: Container(
                                      width: 120,
                                      height: 28,
                                      margin: const EdgeInsets.only(top: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  );
                                }
                                return FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    "${TextConvertHelper().formatNumber(controller.totalVolumeDisplay.value)} L",
                                    style: AppFonts.fUrbanistBold24
                                        .copyWith(color: AppColors.primary),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),

                        const SizedBox(width: 12),

                        // (Pilih Storage)
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Pilih Storage",
                                style: AppFonts.fUrbanistMedium12
                                    .copyWith(color: AppColors.secondaryText),
                              ),
                              const SizedBox(height: 6),
                              _buildCompactCapsuleDropdown(context),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Container(
                      height: 1,
                      width: double.infinity,
                      color: AppColors.fieldBackground,
                    ),

                    Obx(() {
                      if (!controller.showOfflineBanner) {
                        return const SizedBox.shrink();
                      }

                      final bannerType = controller.networkBannerType.value;
                      final isError = bannerType == 'error';
                      final isTimeout = bannerType == 'timeout';

                      final bgColor = isError
                          ? Colors.red.shade50
                          : Colors.orange.shade50;
                      final borderColor = isError
                          ? Colors.red.shade200
                          : Colors.orange.shade300;
                      final accentColor = isError
                          ? Colors.red.shade700
                          : Colors.orange.shade800;
                      final iconData = isError
                          ? Icons.error_outline_rounded
                          : (isTimeout
                              ? Icons.warning_amber_rounded
                              : Icons.wifi_off_rounded);
                      final message =
                          controller.networkBannerMessage.value.isNotEmpty
                              ? controller.networkBannerMessage.value
                              : 'Menampilkan data terakhir tersimpan';

                      return Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          children: [
                            Icon(iconData, size: 16, color: accentColor),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                message,
                                style: AppFonts.fUrbanistMedium10.copyWith(
                                  fontSize: 11,
                                  color: accentColor,
                                  height: 1.3,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: controller.isRefreshing.value
                                  ? null
                                  : () => controller.onRefreshData(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: accentColor.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: controller.isRefreshing.value
                                    ? SizedBox(
                                        width: 12,
                                        height: 12,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 1.8,
                                          color: accentColor,
                                        ),
                                      )
                                    : Text(
                                        'Coba Lagi',
                                        style: AppFonts.fUrbanistBold10.copyWith(
                                          fontSize: 11,
                                          color: accentColor,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 8),

                    // List Tank menyamping (dengan shimmer modern saat refresh)
                    Obx(() {
                      if (controller.isRefreshing.value) {
                        return Row(
                          children: [
                            Expanded(child: _buildMicroTankShimmer()),
                            const SizedBox(width: 8),
                            Expanded(child: _buildMicroTankShimmer()),
                          ],
                        );
                      }

                      final tanks = controller.tankListDisplay.take(2).toList();

                      if (tanks.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.dns_outlined,
                                  size: 24,
                                  color: AppColors.secondaryText.withOpacity(0.5)),
                              const SizedBox(height: 4),
                              Text(
                                "Tidak ada Tank",
                                style: AppFonts.fUrbanistMedium10
                                    .copyWith(color: AppColors.secondaryText),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      }

                      return Row(
                        children: tanks.asMap().entries.map((entry) {
                          int index = entry.key;
                          var tank = entry.value;

                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                  right: index == tanks.length - 1 ? 0 : 8.0),
                              child: _buildMicroTankItem(tank),
                            ),
                          );
                        }).toList(),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMicroTankShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _buildMicroTankItem(Map<String, String> tankData) {
    String displayVol = tankData['volume'] ?? '0 L';
    String lastUpdate = tankData['last_update'] ?? '-';
    String code = tankData['code'] ?? '-';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.fieldBackground),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(code, style: AppFonts.fUrbanistMedium10.copyWith(color: AppColors.secondaryText), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 8, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(lastUpdate, style: AppFonts.fUrbanistRegular10.copyWith(fontSize: 8, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(displayVol, style: AppFonts.fUrbanistBold12.copyWith(color: AppColors.primaryText)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactCapsuleDropdown(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Obx(() {
      if (controller.storageLocations.isEmpty) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.fieldBackground)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [Text("Tidak ada Storage", style: AppFonts.fUrbanistMedium10.copyWith(color: AppColors.secondaryText))]),
        );
      }

      String? validValue = controller.storageLocations.contains(controller.selectedStorage.value)
          ? controller.selectedStorage.value
          : controller.storageLocations.first;

      return Container(
        constraints: BoxConstraints(minWidth: 100, maxWidth: screenWidth * 0.4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.fieldBackground)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: validValue,
            isDense: true,
            isExpanded: true,
            dropdownColor: AppColors.white,
            elevation: 4,
            icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.secondaryText),
            style: AppFonts.fUrbanistMedium12.copyWith(color: AppColors.primaryText),
            onChanged: (val) {
              if (val != null) controller.changeStorageLocation(val);
            },
            items: controller.storageLocations.map((String value) {
              String displayText = value.contains('-') ? value.split('-').last.trim() : value;
              return DropdownMenuItem<String>(
                value: value,
                child: Text(displayText, style: AppFonts.fUrbanistMedium12, maxLines: 1, overflow: TextOverflow.ellipsis),
              );
            }).toList(),
          ),
        ),
      );
    });
  }

  Widget _buildTabItem(String label, int index) {
    return GestureDetector(
      onTap: () => controller.changeMenuCategory(index),
      child: Obx(() {
        final isSelected = controller.selectedMenuCategory.value == index;
        Color tabColor;
        if (index == 0) {
          tabColor = AppColors.primary;
        } else if (index == 1) {
          tabColor = AppColors.primaryOrange;
        } else {
          tabColor = AppColors.primary;
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? tabColor : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isSelected ? tabColor : AppColors.fieldBackground),
          ),
          child: Text(
            label,
            style: isSelected ? AppFonts.fUrbanistSemiBold12.copyWith(color: Colors.white) : AppFonts.fUrbanistMedium12.copyWith(color: AppColors.secondaryText),
          ),
        );
      }),
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text('MENU UTAMA', style: AppFonts.fUrbanistBold14),
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.menuList.isEmpty) {
            return const SizedBox.shrink();
          }
          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: controller.availableMenuTabs.map((tab) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: _buildTabItem(tab['label'], tab['index']),
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        }),
        const SizedBox(height: 16),
        SizedBox(
          height: 110,
          child: Obx(() {
            final displayMenu = controller.filteredMenuList;
            if (displayMenu.isEmpty) {
              return Center(child: Text("Tidak ada menu tersedia", style: AppFonts.fUrbanistRegular12.copyWith(color: AppColors.secondaryText)));
            }
            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              scrollDirection: Axis.horizontal,
              itemCount: displayMenu.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final menu = displayMenu[index];
                return _menuItem(
                    menu['icon'],
                    menu['label'],
                        () => controller.handleMenuTap(menu['action'], context),
                    screenWidth
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _menuItem(String icon, String label, VoidCallback onTap, double screenWidth) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
                color: AppColors.fieldBackground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))]
            ),
            child: Center(child: Image.asset(icon, width: 32, height: 32)),
          ),
          const SizedBox(height: 10),
          SizedBox(
              width: (screenWidth * 0.22).clamp(75.0, 100.0),
              child: Text(label, textAlign: TextAlign.center, style: AppFonts.fUrbanistSemiBold10, maxLines: 2, overflow: TextOverflow.ellipsis)
          ),
        ],
      ),
    );
  }

  Widget _buildOutstandingTransaction(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(() {
                  String sectionTitle = controller.isApprover.value ? 'PROSES APPROVAL' : 'DRAFT TRANSAKSI';
                  return Text(sectionTitle, style: AppFonts.fUrbanistBold14.copyWith(color: AppColors.primaryText));
                }),
                Obx(() {
                  if (controller.isApprover.value) {
                    return Container(
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.fieldBackground),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: controller.selectedApprovalFilter.value,
                          isDense: true,
                          icon: const Icon(Icons.filter_list, size: 14, color: AppColors.secondaryText),
                          style: AppFonts.fUrbanistMedium12.copyWith(color: AppColors.primaryText),
                          onChanged: (val) {
                            if (val != null) controller.selectedApprovalFilter.value = val;
                          },
                          items: ['Semua', 'Penerimaan', 'E-BPB'].map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value, style: AppFonts.fUrbanistMedium10),
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  } else {
                    return GestureDetector(
                      onTap: () => _showDraftFilterBottomSheet(context),
                      child: Container(
                        height: 30,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: controller.isDraftFiltered ? AppColors.primary.withOpacity(0.08) : AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: controller.isDraftFiltered ? AppColors.primary : AppColors.fieldBackgroundDark,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              controller.isDraftFiltered ? Icons.filter_alt : Icons.filter_alt_outlined,
                              size: 14,
                              color: controller.isDraftFiltered ? AppColors.primary : AppColors.secondaryText,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              controller.draftFilterLabel,
                              style: AppFonts.fUrbanistMedium10.copyWith(
                                color: controller.isDraftFiltered ? AppColors.primary : AppColors.primaryText,
                                fontWeight: controller.isDraftFiltered ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                            if (controller.isDraftFiltered) ...[
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () => controller.resetDraftFilters(),
                                child: const Icon(Icons.close, size: 12, color: AppColors.primary),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Obx(() {
            if (controller.isRefreshing.value) {
              return SizedBox(
                height: 165,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  itemCount: 2,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, __) => _buildTransactionCardShimmer(screenWidth),
                ),
              );
            }

            final List<Map<String, dynamic>> displayList = controller.isApprover.value
                ? controller.filteredApprovalTransactions
                : controller.filteredOutstandingTransactions;

            if (displayList.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Container(
                  height: 110, width: double.infinity,
                  decoration: BoxDecoration(color: AppColors.fieldBackground.withOpacity(0.5), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.fieldBackground)),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.receipt_long_outlined, color: AppColors.secondaryText, size: 36),
                        const SizedBox(height: 8),
                        Text(
                            controller.isApprover.value
                                ? (controller.selectedApprovalFilter.value != 'Semua' ? "Tidak ada approval ${controller.selectedApprovalFilter.value}" : "Tidak ada transaksi berjalan")
                                : (controller.isDraftFiltered ? "Tidak ada draft yang cocok dengan filter" : "Tidak ada transaksi berjalan"),
                            style: AppFonts.fUrbanistMedium12.copyWith(color: AppColors.secondaryText)
                        ),
                        if (!controller.isApprover.value && controller.isDraftFiltered) ...[
                          const SizedBox(height: 6),
                          GestureDetector(
                            onTap: () => controller.resetDraftFilters(),
                            child: Text(
                              "Reset Filter",
                              style: AppFonts.fUrbanistBold12.copyWith(color: AppColors.primary),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }
            return SizedBox(
              height: 165,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                itemCount: displayList.length,
                itemBuilder: (context, index) {
                  final tx = displayList[index];
                  return Padding(
                    padding: EdgeInsets.only(left: index == 0 ? 0 : 4, right: 8),
                    child: _buildSimpleTransactionCard(
                        tx,
                        screenWidth,
                            () => controller.navigateToTransactionDetail(tx)
                    ),
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showDraftFilterBottomSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => SafeBottomSheetContainer(
        topRadius: 24,
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filter & Cari Draft',
                    style: AppFonts.fUrbanistBold16.copyWith(color: AppColors.primaryText),
                  ),
                  Obx(() {
                    if (controller.isDraftFiltered) {
                      return GestureDetector(
                        onTap: () => controller.resetDraftFilters(),
                        child: Text(
                          'Reset Filter',
                          style: AppFonts.fUrbanistBold14.copyWith(color: AppColors.primary),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                ],
              ),
              const SizedBox(height: 16),

              // Search Input (No BAST / No PO)
              Text(
                'Cari No BAST / No PO',
                style: AppFonts.fUrbanistBold12.copyWith(color: AppColors.primaryText),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller.draftSearchController,
                onChanged: (val) => controller.draftSearchQuery.value = val,
                style: AppFonts.fUrbanistMedium14.copyWith(color: AppColors.primaryText),
                decoration: InputDecoration(
                  hintText: 'Ketik No BAST atau No PO...',
                  hintStyle: AppFonts.fUrbanistMedium14.copyWith(color: AppColors.secondaryText),
                  prefixIcon: const Icon(Icons.search, color: AppColors.primary, size: 20),
                  suffixIcon: Obx(() {
                    if (controller.draftSearchQuery.value.isNotEmpty) {
                      return IconButton(
                        icon: const Icon(Icons.clear, size: 18, color: AppColors.secondaryText),
                        onPressed: () {
                          controller.draftSearchController.clear();
                          controller.draftSearchQuery.value = '';
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                  filled: true,
                  fillColor: AppColors.backgroundGrey,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Date Range Filter Section
              Text(
                'Filter Rentang Tanggal',
                style: AppFonts.fUrbanistBold12.copyWith(color: AppColors.primaryText),
              ),
              const SizedBox(height: 8),

              // Preset chips: Semua, Hari Ini, 7 Hari, 30 Hari
              Obx(() {
                final start = controller.draftStartDate.value;
                final end = controller.draftEndDate.value;
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);

                bool isAll = start == null && end == null;
                bool isToday = start != null && end != null &&
                    start.year == today.year && start.month == today.month && start.day == today.day &&
                    end.day == today.day;
                bool is7Days = start != null && end != null &&
                    today.difference(start).inDays >= 6 && today.difference(start).inDays <= 8;
                bool is30Days = start != null && end != null &&
                    today.difference(start).inDays >= 29 && today.difference(start).inDays <= 31;

                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildFilterChip('Semua', isAll, () => controller.setDraftDatePreset('all')),
                    _buildFilterChip('Hari Ini', isToday, () => controller.setDraftDatePreset('today')),
                    _buildFilterChip('7 Hari', is7Days, () => controller.setDraftDatePreset('7days')),
                    _buildFilterChip('30 Hari', is30Days, () => controller.setDraftDatePreset('30days')),
                  ],
                );
              }),
              const SizedBox(height: 10),

              // Custom Date Picker container
              GestureDetector(
                onTap: () => controller.pickDraftDateRange(sheetCtx),
                child: Obx(() => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundGrey,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: controller.draftStartDate.value != null ? AppColors.primary : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, color: AppColors.primary, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: () {
                          final start = controller.draftStartDate.value;
                          final end = controller.draftEndDate.value;
                          if (start != null && end != null) {
                            final startStr = DateFormat('dd MMM yyyy', 'id_ID').format(start);
                            final endStr = DateFormat('dd MMM yyyy', 'id_ID').format(end);
                            return Text(
                              startStr == endStr ? startStr : '$startStr - $endStr',
                              style: AppFonts.fUrbanistMedium14.copyWith(color: AppColors.primaryText),
                            );
                          } else if (start != null) {
                            return Text(
                              DateFormat('dd MMM yyyy', 'id_ID').format(start),
                              style: AppFonts.fUrbanistMedium14.copyWith(color: AppColors.primaryText),
                            );
                          }
                          return Text(
                            'Pilih Tanggal / Rentang Custom...',
                            style: AppFonts.fUrbanistMedium14.copyWith(color: AppColors.secondaryText),
                          );
                        }(),
                      ),
                      if (controller.draftStartDate.value != null)
                        GestureDetector(
                          onTap: () {
                            controller.draftStartDate.value = null;
                            controller.draftEndDate.value = null;
                          },
                          child: const Icon(Icons.close, size: 18, color: AppColors.secondaryText),
                        )
                      else
                        const Icon(Icons.chevron_right, size: 20, color: AppColors.secondaryText),
                    ],
                  ),
                )),
              ),

              const SizedBox(height: 24),

              // Button Terapkan
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(sheetCtx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: Text(
                    'Terapkan Filter',
                    style: AppFonts.fUrbanistBold14.copyWith(color: AppColors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.backgroundGrey,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: AppFonts.fUrbanistSemiBold12.copyWith(
            color: isSelected ? AppColors.white : AppColors.primaryText,
          ),
        ),
      ),
    );
  }

  Widget _buildSimpleTransactionCard(Map<String, dynamic> tx, double screenWidth, VoidCallback onTap) {
    String noDoc = (tx['noBast'] ?? tx['no_doc'] ?? '-').toString();
    String noPo = (tx['noPo'] ?? '-').toString();
    String tanggal = (tx['date'] ?? tx['tanggal'] ?? '-').toString();
    String rawStatus = (tx['status'] ?? 'Draft').toString();
    bool isDraft = rawStatus.toLowerCase() == 'draft';
    String type = tx['type'] ?? '';
    String displayStatus = tx['title'] ?? (isDraft ? "Draft Penerimaan" : "Penerimaan");

    Color statusColor;
    if (type == 'EBPB' || type == 'FOT') {
      statusColor = AppColors.primaryOrange;
    } else if (type == 'FIN') {
      statusColor = AppColors.fuelGreen;
    } else {
      statusColor = isDraft ? AppColors.fuelGreen : AppColors.primary;
    }

    Color statusBgColor = statusColor.withOpacity(0.1);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: (screenWidth * 0.48).clamp(160.0, 210.0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: statusBgColor, borderRadius: BorderRadius.circular(8)),
              child: Center(
                child: Text(displayStatus,
                    style: AppFonts.fUrbanistBold10.copyWith(color: statusColor)),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(noDoc, style: AppFonts.fUrbanistBold12.copyWith(color: AppColors.primaryText), maxLines: 1, overflow: TextOverflow.ellipsis),
                if (noPo != '-' && noPo.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text("PO: $noPo", style: AppFonts.fUrbanistMedium10.copyWith(color: AppColors.secondaryText), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 12, color: AppColors.secondaryText),
                    const SizedBox(width: 4),
                    Expanded(child: Text(tanggal, style: AppFonts.fUrbanistMedium10.copyWith(color: AppColors.secondaryText), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ],
                ),
              ],
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(color: AppColors.fieldBackground.withOpacity(0.5), borderRadius: BorderRadius.circular(8)),
              child: Center(
                  child: Text(
                      isDraft ? "Lanjutkan" : "Cek Detail",
                      style: AppFonts.fUrbanistSemiBold12.copyWith(color: statusColor)
                  )
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionCardShimmer(double screenWidth) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        width: (screenWidth * 0.48).clamp(160.0, 210.0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              height: 24,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 14,
                  width: 110,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 10,
                  width: 80,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
            Container(
              height: 30,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernRefreshIndicator(
    BuildContext context,
    RefreshIndicatorMode refreshState,
    double pulledExtent,
    double refreshTriggerPullDistance,
    double refreshIndicatorExtent,
  ) {
    final double progress =
        (pulledExtent / refreshTriggerPullDistance).clamp(0.0, 1.0);
    final bool isArmed = refreshState == RefreshIndicatorMode.armed;
    final bool isRefreshingNow =
        refreshState == RefreshIndicatorMode.refresh ||
            refreshState == RefreshIndicatorMode.done ||
            controller.isRefreshing.value;

    if (pulledExtent <= 4 && !isRefreshingNow) {
      return const SizedBox.shrink();
    }

    return ClipRect(
      child: Container(
        color: AppColors.primary,
        alignment: Alignment.center,
        child: OverflowBox(
          minHeight: 0,
          maxHeight: 68,
          alignment: Alignment.center,
          child: Opacity(
            opacity: isRefreshingNow ? 1.0 : progress.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: isRefreshingNow ? 1.0 : (0.85 + 0.15 * progress),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.28),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isRefreshingNow)
                      const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    else
                      AnimatedRotation(
                        turns: isArmed ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 180),
                        child: const Icon(
                          Icons.arrow_downward_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: isRefreshingNow
                          ? Obx(() => Text(
                                controller.refreshStatusText.value,
                                style: AppFonts.fUrbanistSemiBold12
                                    .copyWith(color: Colors.white),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ))
                          : Text(
                              isArmed
                                  ? 'Lepaskan untuk memperbarui'
                                  : 'Tarik ke bawah untuk memperbarui',
                              style: AppFonts.fUrbanistSemiBold12
                                  .copyWith(color: Colors.white),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const HomeSkeletonView();
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              CupertinoSliverRefreshControl(
                refreshTriggerPullDistance: 90,
                refreshIndicatorExtent: 58,
                builder: _buildModernRefreshIndicator,
                onRefresh: controller.onRefreshData,
              ),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    _buildHeader(context),
                    Transform.translate(
                      offset: const Offset(0, -35),
                      child: Column(
                        children: [
                          _buildTotalVolumeCardSection(context),
                          const SizedBox(height: 16),
                          _buildMenuSection(context),
                          _buildOutstandingTransaction(context),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}