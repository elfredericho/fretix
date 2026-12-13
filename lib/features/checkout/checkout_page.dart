import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'checkout_controller.dart';

/// Kembali ke Pilih Kursi. Kalau pesanan masih berjalan, tanya dulu.
void _leaveToSeats(BuildContext context, CheckoutController controller) {
  navigateWithLeaveGuard(
    context,
    () => context.go(controller.seatSelectionLocation),
  );
}

Future<void> _submit(
  BuildContext context,
  CheckoutController controller,
) async {
  final isSaved = await controller.submit();
  if (isSaved && context.mounted) context.go(controller.paymentLocation);
}

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key, required this.bookingCode});

  final String bookingCode;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CheckoutController>(
      init: CheckoutController(bookingCode: bookingCode),
      tag: 'checkout_$bookingCode',
      builder: (controller) => Obx(() {
        final errorMessage = controller.errorMessage.value;
        final isLoading = controller.isLoading.value;
        final order = controller.order.value;
        final movie = controller.movie.value;

        if (errorMessage != null) {
          return ErrorState(
            message: errorMessage,
            onRetry: controller.load,
            secondaryLabel: 'Kembali ke Beranda',
            onSecondary: () => context.go('/'),
          );
        }
        if (isLoading || order == null || movie == null) {
          return const Center(child: FCircularProgress());
        }
        return Breakpoints.isTwoColumn(context)
            ? _TwoColumnLayout(
                controller: controller,
                order: order,
                movie: movie,
              )
            : _SingleColumnLayout(
                controller: controller,
                order: order,
                movie: movie,
              );
      }),
    );
  }
}

// ── Tata letak ───────────────────────────────────────────────────────

class _SingleColumnLayout extends StatelessWidget {
  const _SingleColumnLayout({
    required this.controller,
    required this.order,
    required this.movie,
  });

  final CheckoutController controller;
  final BookingOrder order;
  final Movie movie;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PageTitleBar(
          title: 'Checkout',
          onBack: () => _leaveToSeats(context, controller),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CountdownNotice(controller: controller, order: order),
                const SizedBox(height: 12),
                _Card(
                  child: _OrderSummary(
                    order: order,
                    movie: movie,
                    posterWidth: 80,
                    posterHeight: 112,
                  ),
                ),
                const SizedBox(height: 12),
                _Card(
                  title: 'Data Pemesan',
                  child: _BuyerForm(controller: controller),
                ),
                const SizedBox(height: 12),
                _Card(
                  title: 'Metode Pembayaran',
                  child: _PaymentMethods(controller: controller),
                ),
                const SizedBox(height: 12),
                _Card(
                  title: 'Rincian Harga',
                  child: _PriceBreakdown(order: order),
                ),
              ],
            ),
          ),
        ),
        _BottomBar(controller: controller, order: order),
      ],
    );
  }
}

class _TwoColumnLayout extends StatelessWidget {
  const _TwoColumnLayout({
    required this.controller,
    required this.order,
    required this.movie,
  });

  final CheckoutController controller;
  final BookingOrder order;
  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => _leaveToSeats(context, controller),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      FLucideIcons.arrowLeft,
                      size: 16,
                      color: fColors.mutedForeground,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Kembali',
                      style: fTypography.body.xs2.copyWith(
                        color: fColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text('Checkout', style: fTypography.display.lg),
              const SizedBox(height: 20),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Card(
                              title: 'Data Pemesan',
                              child: _BuyerForm(controller: controller),
                            ),
                            const SizedBox(height: 16),
                            _Card(
                              title: 'Metode Pembayaran',
                              child: _PaymentMethods(controller: controller),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    SizedBox(
                      width: 360,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _CountdownNotice(
                              controller: controller,
                              order: order,
                            ),
                            const SizedBox(height: 12),
                            _SummaryCard(
                              controller: controller,
                              order: order,
                              movie: movie,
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
        ),
      ),
    );
  }
}

// ── Kartu dan ringkasan ──────────────────────────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child, this.title});

  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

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
          if (title != null) ...[
            Text(title!, style: fTypography.display.lg),
            const SizedBox(height: 16),
          ],
          child,
        ],
      ),
    );
  }
}

/// Notifikasi sisa waktu. Berubah merah di bawah 1 menit atau saat habis.
class _CountdownNotice extends StatelessWidget {
  const _CountdownNotice({required this.controller, required this.order});

  final CheckoutController controller;
  final BookingOrder order;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;

    return Obx(() {
      final isExpired = controller.isExpired.value;
      final isUrgent = controller.isTimeRunningOut;
      final remainingLabel = controller.remainingLabel;
      final color = (isExpired || isUrgent)
          ? fColors.destructive
          : fCustomColors.warning;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.timer_outlined, size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isExpired
                    ? 'Waktu pemesanan habis'
                    : 'Selesaikan dalam $remainingLabel',
                style: fTypography.body.xs.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
            if (isExpired)
              GestureDetector(
                onTap: () => context.go(controller.seatSelectionLocation),
                child: Text(
                  'Pilih ${order.seatNoun} lagi',
                  style: fTypography.body.xs2.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}

/// Poster, judul, lalu kotak info Studio / Jadwal / Kursi.
class _OrderSummary extends StatelessWidget {
  const _OrderSummary({
    required this.order,
    required this.movie,
    required this.posterWidth,
    required this.posterHeight,
  });

  final BookingOrder order;
  final Movie movie;
  final double posterWidth;
  final double posterHeight;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SizedBox(
              width: posterWidth,
              height: posterHeight,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: PosterArt(movie),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.movieTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: fTypography.display.sm,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${order.genre} · ${formatDurasi(order.durationMin)}',
                    style: fTypography.body.xs2.copyWith(
                      color: fColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: fColors.background,
            border: Border.all(color: fColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InfoRow(
                label: 'Studio',
                value: order.studioName,
                badge: StudioTypeTag(isPremium: order.isPremium),
              ),
              const SizedBox(height: 10),
              InfoRow(
                label: 'Jadwal',
                value:
                    '${tanggalSingkat(order.startsAt)} · ${formatJam(order.startsAt)}',
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    capitalize(order.seatNoun),
                    style: fTypography.body.xs2.copyWith(
                      color: fColors.mutedForeground,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        alignment: WrapAlignment.end,
                        children: [
                          for (final seatLabel in order.seatLabels)
                            _SeatLabelChip(label: seatLabel),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SeatLabelChip extends StatelessWidget {
  const _SeatLabelChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: fColors.muted,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: fTypography.body.xs2.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _PriceBreakdown extends StatelessWidget {
  const _PriceBreakdown({required this.order});

  final BookingOrder order;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PriceRow(
          label:
              '${order.seatCount} ${order.seatNoun} × ${formatRupiah(order.unitPrice)}',
          value: formatRupiah(order.ticketTotal),
        ),
        const SizedBox(height: 8),
        _PriceRow(
          label: 'Biaya layanan',
          value: formatRupiah(order.serviceFee),
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: fColors.border),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              'Total',
              style: fTypography.body.xs.copyWith(fontWeight: FontWeight.w600),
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
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: fTypography.body.xs.copyWith(color: fColors.mutedForeground),
          ),
        ),
        Text(
          value,
          style: fTypography.body.xs.copyWith(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

/// Kartu ringkasan di kolom kanan layar lebar (dengan tombol lanjut).
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.controller,
    required this.order,
    required this.movie,
  });

  final CheckoutController controller;
  final BookingOrder order;
  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OrderSummary(
            order: order,
            movie: movie,
            posterWidth: 64,
            posterHeight: 96,
          ),
          const SizedBox(height: 20),
          Text('Rincian Harga', style: context.fTypography.display.sm),
          const SizedBox(height: 12),
          _PriceBreakdown(order: order),
          const SizedBox(height: 20),
          Obx(() {
            final submitError = controller.submitError.value;
            return submitError == null
                ? const SizedBox.shrink()
                : NoticeText(submitError);
          }),
          _SubmitButton(controller: controller, height: 48, isFullWidth: true),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'Kamu akan memilih cara bayar di langkah berikutnya.',
              textAlign: TextAlign.center,
              style: context.fTypography.body.xs2.copyWith(
                fontSize: 11,
                color: fColors.mutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bar bawah di layar sempit: total dan tombol lanjut.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.controller, required this.order});

  final CheckoutController controller;
  final BookingOrder order;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: fColors.background,
        border: Border(top: BorderSide(color: fColors.border)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 20,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Obx(() {
              final submitError = controller.submitError.value;
              return submitError == null
                  ? const SizedBox.shrink()
                  : NoticeText(submitError);
            }),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total',
                      style: fTypography.body.xs2.copyWith(
                        fontSize: 11,
                        color: fColors.mutedForeground,
                      ),
                    ),
                    Text(
                      formatRupiah(order.totalAmount),
                      style: fTypography.display.lg.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                _SubmitButton(controller: controller, height: 48),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({
    required this.controller,
    required this.height,
    this.isFullWidth = false,
  });

  final CheckoutController controller;
  final double height;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;
      final isExpired = controller.isExpired.value;
      final isEnabled = controller.canSubmit;
      final contentColor = isEnabled
          ? fColors.primaryForeground
          : fColors.mutedForeground;
      final label = isExpired
          ? 'Waktu Habis'
          : (isSubmitting ? 'Memproses...' : 'Lanjut ke Pembayaran');

      return SizedBox(
        height: height,
        width: isFullWidth ? double.infinity : null,
        child: Material(
          color: isEnabled ? fColors.primary : fColors.muted,
          borderRadius: BorderRadius.circular(isFullWidth ? 12 : 14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isEnabled ? () => _submit(context, controller) : null,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  label,
                  style: fTypography.display.sm.copyWith(color: contentColor),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

// ── Formulir ─────────────────────────────────────────────────────────

class _BuyerForm extends StatelessWidget {
  const _BuyerForm({required this.controller});

  final CheckoutController controller;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TextInput(
              label: 'Nama Lengkap',
              hintText: 'Nama lengkap',
              textController: controller.nameController,
              errorText: controller.nameError.value,
              onChanged: (_) => controller.nameError.value = null,
            ),
            const SizedBox(height: 16),
            _TextInput(
              label: 'Nomor WhatsApp',
              hintText: '812-3456-7890',
              textController: controller.whatsappController,
              errorText: controller.whatsappError.value,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9 \-]')),
              ],
              prefix: const _PhonePrefix(),
              onChanged: (_) => controller.whatsappError.value = null,
            ),
            const SizedBox(height: 16),
            _TextInput(
              label: 'Email (opsional)',
              hintText: 'nama@email.com',
              textController: controller.emailController,
              errorText: controller.emailError.value,
              keyboardType: TextInputType.emailAddress,
              onChanged: (_) => controller.emailError.value = null,
            ),
          ],
        ),
      ),
    );
  }
}

class _PhonePrefix extends StatelessWidget {
  const _PhonePrefix();

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: fColors.muted,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '+62',
          style: fTypography.body.xs2.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _TextInput extends StatelessWidget {
  const _TextInput({
    required this.label,
    required this.textController,
    required this.errorText,
    required this.onChanged,
    this.hintText,
    this.keyboardType,
    this.inputFormatters,
    this.prefix,
  });

  final String label;
  final TextEditingController textController;
  final String? errorText;
  final ValueChanged<String> onChanged;
  final String? hintText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? prefix;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final hasError = errorText != null;
    final borderRadius = BorderRadius.circular(12);

    OutlineInputBorder border(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: color, width: width),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: fTypography.body.xs2.copyWith(
            fontWeight: FontWeight.w500,
            color: hasError ? fColors.destructive : fColors.foreground,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: textController,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          style: fTypography.body.xs,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: hasError
                ? fColors.destructive.withValues(alpha: 0.06)
                : fColors.background,
            hintText: hintText,
            hintStyle: fTypography.body.xs.copyWith(
              color: fColors.mutedForeground,
            ),
            prefixIcon: prefix,
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: border(hasError ? fColors.destructive : fColors.border),
            enabledBorder: border(
              hasError ? fColors.destructive : fColors.border,
            ),
            focusedBorder: border(
              hasError ? fColors.destructive : fColors.primary,
              width: 1.5,
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              errorText!,
              style: fTypography.body.xs2.copyWith(
                fontSize: 11,
                color: fColors.destructive,
              ),
            ),
          ),
      ],
    );
  }
}

// ── Metode pembayaran ────────────────────────────────────────────────

class _PaymentMethods extends StatelessWidget {
  const _PaymentMethods({required this.controller});

  final CheckoutController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selectedId = controller.paymentMethod.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final option in CheckoutController.paymentMethods) ...[
            _PaymentOption(
              option: option,
              isSelected: option.id == selectedId,
              onTap: () => controller.selectPaymentMethod(option.id),
            ),
            if (option != CheckoutController.paymentMethods.last)
              const SizedBox(height: 12),
          ],
        ],
      );
    });
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final PaymentMethodOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final accentColor = isSelected ? fColors.primary : fColors.border;

    return Semantics(
      label: option.title,
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      excludeSemantics: true,
      child: Material(
        color: fColors.background,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: accentColor, width: isSelected ? 1.5 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: accentColor, width: 1.5),
                  ),
                  child: isSelected
                      ? Center(
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: fColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(option.title, style: fTypography.display.sm),
                      const SizedBox(height: 2),
                      Text(
                        option.description,
                        style: fTypography.body.xs2.copyWith(
                          color: fColors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
