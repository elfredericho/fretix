import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'dashboard_controller.dart';
import 'dashboard_models.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < Breakpoints.desktop;

    return GetBuilder<DashboardController>(
      init: DashboardController(),
      builder: (controller) => Obx(() {
        final errorMessage = controller.errorMessage.value;
        final isLoading = controller.isLoading.value;

        if (errorMessage != null) {
          return ErrorState(message: errorMessage, onRetry: controller.load);
        }
        if (isLoading) return const Center(child: FCircularProgress());
        return _DashboardContent(controller: controller, isCompact: isCompact);
      }),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.controller, required this.isCompact});

  final DashboardController controller;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final kpis = [
        _KpiData(
          label: 'Pendapatan Hari Ini',
          value: formatRupiah(controller.todayRevenue.value),
          caption: 'Hari ini',
          icon: Icons.payments_outlined,
          isHighlighted: true,
        ),
        _KpiData(
          label: 'Tiket Terjual',
          value: '${controller.ticketsSoldToday.value}',
          caption: 'Hari ini',
          icon: Icons.confirmation_number_outlined,
        ),
        _KpiData(
          label: 'Menunggu Pembayaran',
          value: '${controller.pendingOrderCount.value}',
          caption: 'Belum dibayar',
          showWarningDot: true,
        ),
        _KpiData(
          label: 'Okupansi',
          value: '${controller.occupancyPercent}%',
          caption: 'Rata-rata hari ini',
          icon: Icons.event_seat_outlined,
        ),
      ];
      final sales = controller.weeklySales.toList();
      final showings = controller.todayShowings.toList();
      final orders = controller.recentOrders.toList();

      final salesCard = _DashCard(
        title: 'Penjualan 7 Hari',
        subtitle: '7 hari terakhir',
        isCompact: isCompact,
        child: _SalesChart(sales: sales, isCompact: isCompact),
      );
      final scheduleCard = _DashCard(
        title: 'Jadwal Hari Ini',
        subtitle: 'Okupansi kursi per penayangan',
        isCompact: isCompact,
        action: _LinkButton(
          label: 'Lihat Semua',
          onTap: () => context.go('/admin/jadwal'),
        ),
        child: _ShowingList(showings: showings, isCompact: isCompact),
      );
      final gap = isCompact ? 16.0 : 24.0;

      return SingleChildScrollView(
        padding: EdgeInsets.all(isCompact ? 16 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _KpiGrid(kpis: kpis, isCompact: isCompact),
            SizedBox(height: gap),
            if (isCompact) ...[
              salesCard,
              SizedBox(height: gap),
              scheduleCard,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: salesCard),
                  SizedBox(width: gap),
                  Expanded(flex: 5, child: scheduleCard),
                ],
              ),
            SizedBox(height: gap),
            isCompact
                ? _OrdersCards(orders: orders)
                : _OrdersTable(orders: orders),
          ],
        ),
      );
    });
  }
}

// ── Kartu ringkasan (KPI) ────────────────────────────────────────────

class _KpiData {
  const _KpiData({
    required this.label,
    required this.value,
    required this.caption,
    this.icon,
    this.isHighlighted = false,
    this.showWarningDot = false,
  });

  final String label;
  final String value;
  final String caption;
  final IconData? icon;
  final bool isHighlighted;
  final bool showWarningDot;
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.kpis, required this.isCompact});

  final List<_KpiData> kpis;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    Widget rowOf(List<_KpiData> items, double spacing) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < items.length; index++) ...[
            if (index > 0) SizedBox(width: spacing),
            Expanded(
              child: _KpiCard(data: items[index], isCompact: isCompact),
            ),
          ],
        ],
      ),
    );

    if (!isCompact) return rowOf(kpis, 16);
    return Column(
      children: [
        rowOf(kpis.sublist(0, 2), 12),
        const SizedBox(height: 12),
        rowOf(kpis.sublist(2), 12),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.data, required this.isCompact});

  final _KpiData data;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;

    final valueSize = isCompact ? (data.isHighlighted ? 20.0 : 26.0) : 32.0;
    final valueStyle = fTypography.display.xl2.copyWith(
      fontSize: valueSize,
      height: 1.25,
      fontWeight: FontWeight.w700,
      color: data.isHighlighted ? fColors.primary : fColors.foreground,
    );

    return Container(
      padding: EdgeInsets.all(isCompact ? 14 : 20),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  data.label,
                  style: fTypography.body.xs2.copyWith(
                    color: fColors.mutedForeground,
                  ),
                ),
              ),
              if (data.showWarningDot)
                Container(
                  width: isCompact ? 8 : 10,
                  height: isCompact ? 8 : 10,
                  margin: const EdgeInsets.only(top: 3, left: 4),
                  decoration: BoxDecoration(
                    color: fCustomColors.warning,
                    shape: BoxShape.circle,
                  ),
                )
              else if (!isCompact && data.icon != null)
                Icon(
                  data.icon,
                  size: 20,
                  color: data.isHighlighted
                      ? fColors.primary
                      : fColors.mutedForeground,
                ),
            ],
          ),
          SizedBox(height: isCompact ? 8 : 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(data.value, style: valueStyle),
          ),
          const SizedBox(height: 4),
          Text(
            data.caption,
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

// ── Kartu umum ───────────────────────────────────────────────────────

class _DashCard extends StatelessWidget {
  const _DashCard({
    required this.title,
    required this.child,
    required this.isCompact,
    this.subtitle,
    this.action,
  });

  final String title;
  final String? subtitle;
  final Widget? action;
  final Widget child;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: EdgeInsets.all(isCompact ? 16 : 20),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: fTypography.display.sm),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: fTypography.body.xs2.copyWith(
                          color: fColors.mutedForeground,
                        ),
                      ),
                  ],
                ),
              ),
              ?action,
            ],
          ),
          SizedBox(height: isCompact ? 14 : 20),
          child,
        ],
      ),
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(top: 2, left: 8),
        child: Text(
          label,
          style: fTypography.body.xs2.copyWith(
            fontWeight: FontWeight.w600,
            color: fColors.primary,
          ),
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });

  final String label;
  final VoidCallback onTap;

  /// true = versi besar dengan garis biru (layar sempit).
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Material(
      color: fColors.background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isPrimary ? 12 : 8),
        side: BorderSide(color: isPrimary ? fColors.primary : fColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: isPrimary ? 13 : 6,
          ),
          child: Center(
            widthFactor: isPrimary ? null : 1,
            child: Text(
              label,
              style: fTypography.body.xs2.copyWith(
                fontSize: isPrimary ? 14 : 12,
                fontWeight: isPrimary ? FontWeight.w600 : FontWeight.w500,
                color: isPrimary ? fColors.primary : fColors.foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Grafik penjualan ─────────────────────────────────────────────────

class _SalesChart extends StatelessWidget {
  const _SalesChart({required this.sales, required this.isCompact});

  final List<DailySales> sales;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final maxRevenue = sales.fold<int>(
      0,
      (highest, day) => day.revenue > highest ? day.revenue : highest,
    );

    return SizedBox(
      height: isCompact ? 150 : 240,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: isCompact ? 0 : 24),
              child: Stack(
                children: [
                  if (!isCompact)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _GridPainter(color: fColors.border),
                      ),
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var index = 0; index < sales.length; index++)
                        Expanded(
                          child: _BarColumn(
                            day: sales[index],
                            ratio: maxRevenue == 0
                                ? 0
                                : sales[index].revenue / maxRevenue,
                            isToday: index == sales.length - 1,
                            showTooltip: !isCompact,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var index = 0; index < sales.length; index++)
                Expanded(
                  child: Center(
                    child: Text(
                      hariSingkat(sales[index].date),
                      style: fTypography.body.xs2.copyWith(
                        fontSize: 11,
                        fontWeight: index == sales.length - 1
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: index == sales.length - 1
                            ? (isCompact ? fColors.primary : fColors.foreground)
                            : fColors.mutedForeground,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BarColumn extends StatefulWidget {
  const _BarColumn({
    required this.day,
    required this.ratio,
    required this.isToday,
    required this.showTooltip,
  });

  final DailySales day;
  final double ratio;
  final bool isToday;
  final bool showTooltip;

  @override
  State<_BarColumn> createState() => _BarColumnState();
}

class _BarColumnState extends State<_BarColumn> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final heightFactor = widget.ratio.clamp(0.03, 1.0).toDouble();
    final barColor = widget.isToday
        ? fColors.primary
        : fColors.primary.withValues(alpha: _isHovered ? 0.5 : 0.28);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: heightFactor,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 36),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  if (widget.showTooltip && _isHovered)
                    Positioned(
                      top: -28,
                      left: -32,
                      right: -32,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: fColors.foreground,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            formatRupiahRingkas(widget.day.revenue),
                            softWrap: false,
                            style: fTypography.body.xs2.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: fColors.background,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Garis bantu grafik: tiga garis putus-putus dan satu garis dasar.
class _GridPainter extends CustomPainter {
  const _GridPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var index = 0; index < 3; index++) {
      _drawDashedLine(canvas, paint, size.height * index / 3, size.width);
    }
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      paint,
    );
  }

  void _drawDashedLine(Canvas canvas, Paint paint, double y, double width) {
    const dashLength = 4.0;
    const gapLength = 4.0;
    var x = 0.0;
    while (x < width) {
      final end = x + dashLength > width ? width : x + dashLength;
      canvas.drawLine(Offset(x, y), Offset(end, y), paint);
      x += dashLength + gapLength;
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => oldDelegate.color != color;
}

// ── Jadwal hari ini ──────────────────────────────────────────────────

class _ShowingList extends StatelessWidget {
  const _ShowingList({required this.showings, required this.isCompact});

  final List<ShowingOccupancy> showings;
  final bool isCompact;

  static const int _maxRows = 6;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    if (showings.isEmpty) {
      return Text(
        'Tidak ada penayangan hari ini.',
        style: fTypography.body.xs.copyWith(color: fColors.mutedForeground),
      );
    }

    final shown = showings.take(_maxRows).toList();
    final remaining = showings.length - shown.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < shown.length; index++) ...[
          if (index > 0)
            isCompact
                ? Container(height: 1, color: fColors.border)
                : const SizedBox(height: 14),
          _ShowingRow(showing: shown[index], isCompact: isCompact),
        ],
        if (remaining > 0) ...[
          const SizedBox(height: 12),
          Text(
            'dan $remaining penayangan lainnya',
            style: fTypography.body.xs2.copyWith(
              color: fColors.mutedForeground,
            ),
          ),
        ],
      ],
    );
  }
}

class _ShowingRow extends StatelessWidget {
  const _ShowingRow({required this.showing, required this.isCompact});

  final ShowingOccupancy showing;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                showing.movieTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: fTypography.body.xs.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text.rich(
              TextSpan(
                text: '${showing.percent}% ',
                style: fTypography.body.xs2.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                children: [
                  TextSpan(
                    text: '(${showing.sold}/${showing.capacity})',
                    style: fTypography.body.xs2.copyWith(
                      fontWeight: FontWeight.w400,
                      color: fColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          '${showing.studioName} · ${formatJam(showing.startsAt)}',
          style: fTypography.body.xs2.copyWith(
            fontSize: 11,
            color: fColors.mutedForeground,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 6,
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: fColors.muted,
            borderRadius: BorderRadius.circular(999),
          ),
          child: FractionallySizedBox(
            widthFactor: showing.ratio.clamp(0.0, 1.0).toDouble(),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fColors.primary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const SizedBox(height: 6),
            ),
          ),
        ),
      ],
    );

    if (isCompact) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: content,
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fColors.background,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: content,
    );
  }
}

// ── Pesanan terbaru ──────────────────────────────────────────────────

/// Layar lebar: tabel dengan kolom Kode, Film, Kursi, Total, Status.
class _OrdersTable extends StatelessWidget {
  const _OrdersTable({required this.orders});

  final List<RecentOrder> orders;

  static const _columns = ['Kode', 'Film', 'Kursi', 'Total', 'Status'];
  static const _flexes = [3, 4, 3, 3, 3];

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pesanan Terbaru', style: fTypography.display.sm),
                      Text(
                        'Transaksi terakhir',
                        style: fTypography.body.xs2.copyWith(
                          color: fColors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                _OutlineButton(
                  label: 'Lihat Semua Pesanan',
                  onTap: () => context.go('/admin/pesanan'),
                ),
              ],
            ),
          ),
          Container(height: 1, color: fColors.border),
          Container(
            color: fColors.background,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: fColors.secondary.withValues(alpha: 0.6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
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
                if (orders.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'Belum ada pesanan.',
                        style: fTypography.body.xs.copyWith(
                          color: fColors.mutedForeground,
                        ),
                      ),
                    ),
                  )
                else
                  for (final order in orders) ...[
                    Container(height: 1, color: fColors.border),
                    _OrderTableRow(order: order, flexes: _flexes),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderTableRow extends StatelessWidget {
  const _OrderTableRow({required this.order, required this.flexes});

  final RecentOrder order;
  final List<int> flexes;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Expanded(
            flex: flexes[0],
            child: Text(
              order.bookingCode,
              style: fTypography.body.xs.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ),
          Expanded(
            flex: flexes[1],
            child: Text(
              order.movieTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: fTypography.body.xs,
            ),
          ),
          Expanded(
            flex: flexes[2],
            child: Text(
              order.seatLabels.isEmpty ? '-' : order.seatLabels.join(', '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: fTypography.body.xs.copyWith(
                color: fColors.mutedForeground,
              ),
            ),
          ),
          Expanded(
            flex: flexes[3],
            child: Text(
              formatRupiah(order.totalAmount),
              style: fTypography.body.xs.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: flexes[4],
            child: Align(
              alignment: Alignment.centerLeft,
              child: OrderStatusBadge.fromStatus(order.status),
            ),
          ),
        ],
      ),
    );
  }
}

/// Layar sempit: satu kartu kecil per pesanan.
class _OrdersCards extends StatelessWidget {
  const _OrdersCards({required this.orders});

  final List<RecentOrder> orders;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return _DashCard(
      title: 'Pesanan Terbaru',
      subtitle: 'Transaksi terakhir',
      isCompact: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (orders.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Belum ada pesanan.',
                style: fTypography.body.xs.copyWith(
                  color: fColors.mutedForeground,
                ),
              ),
            )
          else
            for (final order in orders)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _OrderCard(order: order),
              ),
          const SizedBox(height: 4),
          _OutlineButton(
            label: 'Lihat Semua Pesanan',
            isPrimary: true,
            onTap: () => context.go('/admin/pesanan'),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final RecentOrder order;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fColors.background,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.bookingCode,
                  style: fTypography.body.xs2.copyWith(
                    fontSize: 11,
                    color: fColors.mutedForeground,
                  ),
                ),
              ),
              OrderStatusBadge.fromStatus(order.status),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  order.movieTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: fTypography.body.xs.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatRupiah(order.totalAmount),
                style: fTypography.display.sm,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            order.seatLabels.isEmpty
                ? 'Kursi -'
                : 'Kursi ${order.seatLabels.join(', ')}',
            style: fTypography.body.xs2.copyWith(
              color: fColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
