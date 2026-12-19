import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'admin_order_models.dart';
import 'orders_controller.dart';

/// Lebar minimum untuk panel detail inline di kanan tabel.
const double _panelBreakpoint = 1360;

/// (status, label desktop, label mobile)
const _statusTabs = [
  ('all', 'Semua', 'Semua'),
  ('pending', 'Menunggu Pembayaran', 'Menunggu'),
  ('paid', 'Lunas', 'Lunas'),
  ('cancelled', 'Dibatalkan', 'Dibatalkan'),
  ('expired', 'Kedaluwarsa', 'Kedaluwarsa'),
];

Color _statusColor(BuildContext context, AdminOrder order) {
  final fColors = context.fColors;
  final fCustomColors = context.fCustomColors;

  if (order.isUsed) return fColors.mutedForeground;
  return switch (order.status) {
    'paid' => fCustomColors.success,
    'pending' => fCustomColors.warning,
    'expired' => fColors.destructive,
    _ => fColors.mutedForeground,
  };
}

void _openOrder(
  BuildContext context,
  OrdersController controller,
  AdminOrder order, {
  required bool showsPanel,
}) {
  if (showsPanel) {
    controller.select(order.bookingCode);
    return;
  }
  showFormPanel(
    context,
    builder: (context, isDrawer) =>
        OrderDetailPanel(order: order, isDrawer: isDrawer),
  );
}

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < Breakpoints.desktop;
    final showsPanel = width >= _panelBreakpoint;

    return GetBuilder<OrdersController>(
      init: OrdersController(),
      builder: (controller) => Obx(() {
        final errorMessage = controller.errorMessage.value;
        final isLoading = controller.isLoading.value;

        if (errorMessage != null) {
          return ErrorState(message: errorMessage, onRetry: controller.load);
        }
        if (isLoading) return const Center(child: FCircularProgress());
        return isCompact
            ? _MobileContent(controller: controller)
            : _DesktopContent(controller: controller, showsPanel: showsPanel);
      }),
    );
  }
}

// ── Desktop ──────────────────────────────────────────────────────────

class _DesktopContent extends StatelessWidget {
  const _DesktopContent({required this.controller, required this.showsPanel});

  final OrdersController controller;
  final bool showsPanel;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SearchField(
                  textController: controller.searchController,
                  onChanged: controller.onSearchChanged,
                  hintText: 'Cari kode, nama, film, atau WhatsApp...',
                  height: 44,
                  fillColor: fColors.secondary,
                ),
                const SizedBox(height: 16),
                _StatusTabs(controller: controller, isCompact: false),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: _OrdersTable(
                      controller: controller,
                      showsPanel: showsPanel,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (showsPanel) ...[
            const SizedBox(width: 24),
            SizedBox(
              width: 340,
              child: SingleChildScrollView(
                child: _InlineDetail(controller: controller),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OrdersTable extends StatelessWidget {
  const _OrdersTable({required this.controller, required this.showsPanel});

  final OrdersController controller;
  final bool showsPanel;

  static const _columns = [
    'Kode',
    'Nama',
    'Film',
    'Jadwal',
    'Kursi',
    'Total',
    'Status',
  ];
  static const _flexes = [3, 3, 4, 4, 2, 3, 3];

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Obx(() {
      final orders = controller.filteredOrders;
      final selectedCode = showsPanel
          ? controller.selectedOrder?.bookingCode
          : null;

      if (orders.isEmpty) return const _EmptyResult();

      return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: fColors.background,
          border: Border.all(color: fColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: fColors.secondary,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  for (var index = 0; index < _columns.length; index++)
                    Expanded(
                      flex: _flexes[index],
                      child: Text(
                        _columns[index],
                        style: fTypography.body.xs2.copyWith(
                          color: fColors.mutedForeground,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            for (final order in orders) ...[
              Container(height: 1, color: fColors.border),
              _TableRow(
                order: order,
                flexes: _flexes,
                isSelected: order.bookingCode == selectedCode,
                onTap: () => _openOrder(
                  context,
                  controller,
                  order,
                  showsPanel: showsPanel,
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({
    required this.order,
    required this.flexes,
    required this.isSelected,
    required this.onTap,
  });

  final AdminOrder order;
  final List<int> flexes;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    Widget cell(int index, Widget child) =>
        Expanded(flex: flexes[index], child: child);

    final mutedStyle = fTypography.body.xs2.copyWith(
      fontSize: 13,
      color: fColors.mutedForeground,
    );

    return Material(
      color: isSelected
          ? fColors.primary.withValues(alpha: 0.06)
          : fColors.background,
      child: InkWell(
        onTap: onTap,
        hoverColor: fColors.secondary,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              cell(
                0,
                Text(
                  order.bookingCode,
                  style: fTypography.body.xs.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: isSelected ? fColors.primary : fColors.foreground,
                  ),
                ),
              ),
              cell(
                1,
                Text(
                  order.buyerName ?? '-',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: fTypography.body.xs.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              cell(
                2,
                Text(
                  order.movieTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: fTypography.body.xs,
                ),
              ),
              cell(
                3,
                Text(
                  '${tanggalSingkat(order.startsAt)} · ${formatJam(order.startsAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: mutedStyle,
                ),
              ),
              cell(
                4,
                Text(
                  order.seatLabels.isEmpty ? '-' : order.seatLabels.join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: fTypography.body.xs2.copyWith(fontSize: 13),
                ),
              ),
              cell(
                5,
                Text(
                  formatRupiah(order.totalAmount),
                  maxLines: 1,
                  style: fTypography.body.xs.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              cell(
                6,
                Align(
                  alignment: Alignment.centerLeft,
                  child: OrderStatusBadge.fromStatus(
                    order.status,
                    isUsed: order.isUsed,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Panel detail di kanan tabel (layar sangat lebar).
class _InlineDetail extends StatelessWidget {
  const _InlineDetail({required this.controller});

  final OrdersController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Obx(() {
      final order = controller.selectedOrder;
      if (order == null) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: fColors.secondary,
          border: Border.all(color: fColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(order.bookingCode, style: fTypography.display.lg),
                ),
                OrderStatusBadge.fromStatus(order.status, isUsed: order.isUsed),
              ],
            ),
            const SizedBox(height: 16),
            Container(height: 1, color: fColors.border),
            const SizedBox(height: 16),
            OrderDetailBody(
              order: order,
              showHero: false,
              boxColor: fColors.background,
            ),
          ],
        ),
      );
    });
  }
}

// ── Filter status ────────────────────────────────────────────────────

class _StatusTabs extends StatelessWidget {
  const _StatusTabs({required this.controller, required this.isCompact});

  final OrdersController controller;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final counts = controller.statusCounts;
      final selected = controller.statusFilter.value;

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: isCompact ? 16 : 0),
        child: Row(
          children: [
            for (final tab in _statusTabs) ...[
              _StatusTab(
                label: isCompact ? tab.$3 : tab.$2,
                count: counts[tab.$1] ?? 0,
                isSelected: tab.$1 == selected,
                onTap: () => controller.setStatusFilter(tab.$1),
              ),
              if (tab != _statusTabs.last) const SizedBox(width: 8),
            ],
          ],
        ),
      );
    });
  }
}

class _StatusTab extends StatelessWidget {
  const _StatusTab({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final textColor = isSelected
        ? fColors.primaryForeground
        : fColors.mutedForeground;

    return Material(
      color: isSelected ? fColors.primary : fColors.secondary,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: fTypography.body.xs2.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? fColors.primaryForeground
                      : fColors.foreground,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$count',
                style: fTypography.body.xs2.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: textColor.withValues(alpha: isSelected ? 0.85 : 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Mobile ───────────────────────────────────────────────────────────

class _MobileContent extends StatelessWidget {
  const _MobileContent({required this.controller});

  final OrdersController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: SearchField(
            textController: controller.searchController,
            onChanged: controller.onSearchChanged,
            hintText: 'Cari kode, nama, film, atau WhatsApp...',
            fillColor: fColors.secondary,
          ),
        ),
        const SizedBox(height: 12),
        _StatusTabs(controller: controller, isCompact: true),
        Expanded(child: _MobileList(controller: controller)),
      ],
    );
  }
}

/// Kartu pesanan dikelompokkan per hari. Tarik ke bawah untuk memuat ulang.
class _MobileList extends StatelessWidget {
  const _MobileList({required this.controller});

  final OrdersController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final orders = controller.filteredOrders;

      final groups = <DateTime, List<AdminOrder>>{};
      for (final order in orders) {
        final day = DateTime(
          order.createdAt.year,
          order.createdAt.month,
          order.createdAt.day,
        );
        groups.putIfAbsent(day, () => []).add(order);
      }

      return RefreshIndicator(
        onRefresh: () => controller.load(showLoading: false),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: orders.isEmpty
              ? const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: _EmptyResult(),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final entry in groups.entries) ...[
                      _DayHeader(day: entry.key, count: entry.value.length),
                      for (final order in entry.value)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _OrderCard(
                            order: order,
                            onTap: () => _openOrder(
                              context,
                              controller,
                              order,
                              showsPanel: false,
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
        ),
      );
    });
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.count});

  final DateTime day;
  final int count;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      child: Row(
        children: [
          Text(
            labelHari(day),
            style: fTypography.body.xs.copyWith(fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          Text(
            '$count pesanan',
            style: fTypography.body.xs2.copyWith(
              fontSize: 11,
              color: fColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final AdminOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Material(
      color: fColors.secondary,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: fColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: _statusColor(context, order)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              order.bookingCode,
                              style: fTypography.body.xs2.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                                color: fColors.mutedForeground,
                              ),
                            ),
                          ),
                          OrderStatusBadge.fromStatus(
                            order.status,
                            isUsed: order.isUsed,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              order.movieTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: fTypography.display.sm,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            formatRupiah(order.totalAmount),
                            style: fTypography.display.sm.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${order.buyerName ?? '-'} · '
                        '${tanggalSingkat(order.startsAt)} · ${formatJam(order.startsAt)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: fTypography.body.xs2.copyWith(
                          color: fColors.mutedForeground,
                        ),
                      ),
                      if (order.seatLabels.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.event_seat_outlined,
                              size: 14,
                              color: fColors.mutedForeground,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${capitalize(order.seatNoun)} ${order.seatLabels.join(', ')}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: fTypography.body.xs2.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyResult extends StatelessWidget {
  const _EmptyResult();

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 32,
            color: fColors.mutedForeground,
          ),
          const SizedBox(height: 8),
          Text('Pesanan tidak ditemukan', style: fTypography.display.sm),
          const SizedBox(height: 4),
          Text(
            'Coba ubah kata kunci atau filter status.',
            textAlign: TextAlign.center,
            style: fTypography.body.xs2.copyWith(
              color: fColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Detail pesanan ───────────────────────────────────────────────────

/// Detail di drawer kanan (desktop sedang) atau bottom sheet (mobile).
class OrderDetailPanel extends StatelessWidget {
  const OrderDetailPanel({
    super.key,
    required this.order,
    required this.isDrawer,
  });

  final AdminOrder order;
  final bool isDrawer;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return FormPanelFrame(
      isDrawer: isDrawer,
      title: order.bookingCode,
      body: OrderDetailBody(
        order: order,
        showHero: true,
        boxColor: fColors.secondary,
      ),
      footer: const SizedBox(height: 16),
    );
  }
}

/// Isi detail (hanya baca): aksi cepat, data pembeli, pesanan, rincian, info.
class OrderDetailBody extends StatelessWidget {
  const OrderDetailBody({
    super.key,
    required this.order,
    required this.showHero,
    required this.boxColor,
  });

  final AdminOrder order;

  /// Ringkasan besar di atas (versi bottom sheet dan drawer).
  final bool showHero;

  /// Warna kotak tiap bagian (putih di atas panel abu-abu, sebaliknya).
  final Color boxColor;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final whatsapp = order.buyerWhatsapp;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showHero) ...[
          _Hero(order: order, boxColor: boxColor),
          const SizedBox(height: 16),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            CopyButton(text: order.bookingCode, label: 'Salin Kode'),
            if (whatsapp != null && whatsapp.isNotEmpty)
              _WhatsAppButton(rawNumber: whatsapp),
          ],
        ),
        const SizedBox(height: 20),
        _Section(
          title: 'Data Pembeli',
          boxColor: boxColor,
          children: [
            InfoRow(label: 'Nama', value: order.buyerName ?? '-'),
            InfoRow(
              label: 'WhatsApp',
              value: whatsapp == null || whatsapp.isEmpty
                  ? '-'
                  : formatNomorTelepon(whatsapp),
            ),
            InfoRow(
              label: 'Email',
              value: (order.buyerEmail ?? '').isEmpty ? '-' : order.buyerEmail!,
            ),
          ],
        ),
        _Section(
          title: 'Pesanan',
          boxColor: boxColor,
          children: [
            InfoRow(label: 'Film', value: order.movieTitle),
            InfoRow(label: 'Studio', value: order.studioLabel),
            InfoRow(
              label: 'Jadwal',
              value:
                  '${tanggalSingkat(order.startsAt)} · ${formatJam(order.startsAt)}',
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  capitalize(order.seatNoun),
                  style: fTypography.body.xs2.copyWith(
                    color: fColors.mutedForeground,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: order.seatLabels.isEmpty
                      ? Text(
                          '-',
                          textAlign: TextAlign.end,
                          style: fTypography.body.xs2,
                        )
                      : Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final label in order.seatLabels)
                              _SeatChip(
                                label: label,
                                isOnGray: boxColor == fColors.secondary,
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ],
        ),
        _Section(
          title: 'Rincian',
          boxColor: boxColor,
          children: [
            InfoRow(
              label:
                  '${order.seatCount} ${order.seatNoun} × ${formatRupiah(order.unitPrice)}',
              value: formatRupiah(order.ticketTotal),
            ),
            InfoRow(
              label: 'Biaya layanan',
              value: formatRupiah(order.serviceFee),
            ),
            Container(height: 1, color: fColors.border),
            Row(
              children: [
                Text(
                  'Total',
                  style: fTypography.body.xs.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  formatRupiah(order.totalAmount),
                  style: fTypography.display.sm.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
        _Section(
          title: 'Info',
          boxColor: boxColor,
          children: [
            InfoRow(label: 'Dibuat', value: formatTanggalJam(order.createdAt)),
            if (order.status == 'paid') ...[
              InfoRow(
                label: 'Dibayar',
                value: order.paidAt == null
                    ? '-'
                    : formatTanggalJam(order.paidAt!),
              ),
              InfoRow(
                label: 'Digunakan',
                value: order.usedAt == null
                    ? 'Belum'
                    : formatTanggalJam(order.usedAt!),
              ),
            ],
            if (order.status == 'pending')
              InfoRow(
                label: 'Batas bayar',
                value: formatTanggalJam(order.expiresAt),
              ),
            if (order.status == 'expired')
              InfoRow(
                label: 'Kedaluwarsa',
                value: formatTanggalJam(order.expiresAt),
              ),
          ],
        ),
      ],
    );
  }
}

/// Ringkasan di bagian atas bottom sheet: status, film, jadwal, total.
class _Hero extends StatelessWidget {
  const _Hero({required this.order, required this.boxColor});

  final AdminOrder order;
  final Color boxColor;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: boxColor,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OrderStatusBadge.fromStatus(order.status, isUsed: order.isUsed),
          const SizedBox(height: 10),
          Text(
            order.movieTitle,
            style: fTypography.display.lg.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            '${order.studioLabel} · ${tanggalSingkat(order.startsAt)} · ${formatJam(order.startsAt)}',
            style: fTypography.body.xs2.copyWith(
              color: fColors.mutedForeground,
            ),
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: fColors.border),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                'Total',
                style: fTypography.body.xs2.copyWith(
                  color: fColors.mutedForeground,
                ),
              ),
              const Spacer(),
              Text(
                formatRupiah(order.totalAmount),
                style: fTypography.display.lg.copyWith(
                  fontWeight: FontWeight.w700,
                  color: fColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.boxColor,
    required this.children,
  });

  final String title;
  final Color boxColor;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: fTypography.body.xs.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: boxColor,
              border: Border.all(color: fColors.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < children.length; index++) ...[
                  if (index > 0) const SizedBox(height: 10),
                  children[index],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SeatChip extends StatelessWidget {
  const _SeatChip({required this.label, required this.isOnGray});

  final String label;

  /// Kotak induknya abu-abu: chip dibuat putih supaya kelihatan.
  final bool isOnGray;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isOnGray ? fColors.background : fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: fTypography.body.xs2.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Membuka chat WhatsApp dengan pembeli.
class _WhatsAppButton extends StatelessWidget {
  const _WhatsAppButton({required this.rawNumber});

  final String rawNumber;

  Future<void> _open() async {
    var digits = rawNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0')) digits = '62${digits.substring(1)}';
    await launchUrl(
      Uri.parse('https://wa.me/$digits'),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Material(
      color: fColors.background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: fColors.border),
      ),
      child: InkWell(
        onTap: _open,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.chat_outlined, size: 16, color: fColors.primary),
              const SizedBox(width: 6),
              Text(
                'WhatsApp',
                style: fTypography.body.xs2.copyWith(
                  fontWeight: FontWeight.w600,
                  color: fColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
