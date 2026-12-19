import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'admin_login_controller.dart';

Future<void> _submit(
  BuildContext context,
  AdminLoginController controller,
) async {
  final isSignedIn = await controller.signIn();
  if (isSignedIn && context.mounted) context.go('/admin');
}

class AdminLoginPage extends StatelessWidget {
  const AdminLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Layar lebar: panel merek di kiri, form di kanan (seperti desain).
    final isSplit = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

    return GetBuilder<AdminLoginController>(
      init: AdminLoginController(),
      builder: (controller) => FScaffold(
        childPad: false,
        child: Material(
          type: MaterialType.transparency,
          child: isSplit
              ? Row(
                  children: [
                    const Expanded(child: _BrandPanel()),
                    Expanded(
                      child: _FormPanel(controller: controller, isSplit: true),
                    ),
                  ],
                )
              : _FormPanel(controller: controller, isSplit: false),
        ),
      ),
    );
  }
}

// ── Panel kiri ───────────────────────────────────────────────────────

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return ClipRect(
      child: Container(
        color: fColors.primary,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0x660A36C7),
                    Color(0x00000000),
                    Color(0xCC02165C),
                  ],
                ),
              ),
            ),
            const Positioned(top: -96, left: -96, child: _Circle(384, 0.04)),
            const Positioned(
              bottom: -128,
              right: -80,
              child: _Circle(440, 0.05),
            ),
            const Positioned(
              top: 0,
              bottom: 0,
              left: -40,
              child: Center(child: _Circle(80, 0.06)),
            ),
            const Positioned(
              top: 0,
              bottom: 0,
              right: -40,
              child: Center(child: _Circle(80, 0.06)),
            ),
            const Positioned(
              left: 64,
              right: 64,
              top: 0,
              bottom: 0,
              child: Center(
                child: SizedBox(
                  height: 1,
                  width: double.infinity,
                  child: CustomPaint(painter: _DashedRulePainter()),
                ),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Padding(
                  padding: const EdgeInsets.all(48),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Panel Admin',
                        style: fTypography.display.xl2.copyWith(
                          fontSize: 32,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFFFFFFF),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Kelola film, jadwal, dan pesanan FRETIX.',
                        style: fTypography.body.sm.copyWith(
                          height: 1.5,
                          color: const Color(0xCCFFFFFF),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle(this.size, this.opacity);

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFFFFFF).withValues(alpha: opacity),
      ),
    );
  }
}

class _DashedRulePainter extends CustomPainter {
  const _DashedRulePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x1AFFFFFF)
      ..strokeWidth = 1;
    const dashLength = 6.0;
    const gapLength = 5.0;
    var x = 0.0;
    while (x < size.width) {
      final end = x + dashLength > size.width ? size.width : x + dashLength;
      canvas.drawLine(Offset(x, 0.5), Offset(end, 0.5), paint);
      x += dashLength + gapLength;
    }
  }

  @override
  bool shouldRepaint(_DashedRulePainter oldDelegate) => false;
}

// ── Panel form ───────────────────────────────────────────────────────

class _FormPanel extends StatelessWidget {
  const _FormPanel({required this.controller, required this.isSplit});

  final AdminLoginController controller;
  final bool isSplit;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isSplit ? 40 : 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isSplit ? 380 : 390),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: FretixLogo(height: isSplit ? 48 : 44),
              ),
              SizedBox(height: isSplit ? 28 : 16),
              if (!isSplit) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: fColors.muted,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Panel Admin',
                    style: fTypography.body.xs2.copyWith(
                      fontWeight: FontWeight.w500,
                      color: fColors.mutedForeground,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                'Masuk Admin',
                style: fTypography.display.lg.copyWith(
                  fontSize: 24,
                  height: 1.33,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Masuk untuk mengelola film, jadwal, dan pesanan.',
                style: fTypography.body.xs.copyWith(
                  color: fColors.mutedForeground,
                ),
              ),
              const SizedBox(height: 28),
              _LoginForm(controller: controller),
              const SizedBox(height: 24),
              Center(
                child: GestureDetector(
                  onTap: () => context.go('/'),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '← Kembali ke Beranda',
                      style: fTypography.body.xs2.copyWith(
                        fontSize: 13,
                        color: fColors.mutedForeground,
                      ),
                    ),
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

class _LoginForm extends StatelessWidget {
  const _LoginForm({required this.controller});

  final AdminLoginController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isPasswordVisible = controller.isPasswordVisible.value;
      final submitError = controller.submitError.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabeledTextField(
            label: 'Email',
            hintText: 'nama@email.com',
            textController: controller.emailController,
            errorText: controller.emailError.value,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              controller.emailError.value = null;
              controller.submitError.value = null;
            },
          ),
          const SizedBox(height: 16),
          LabeledTextField(
            label: 'Kata Sandi',
            hintText: '••••••••',
            textController: controller.passwordController,
            errorText: controller.passwordError.value,
            obscureText: !isPasswordVisible,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              controller.passwordError.value = null;
              controller.submitError.value = null;
            },
            onSubmitted: (_) => _submit(context, controller),
            suffix: _VisibilityToggle(
              isVisible: isPasswordVisible,
              onTap: controller.togglePasswordVisibility,
            ),
          ),
          const SizedBox(height: 16),
          if (submitError != null) NoticeText(submitError),
          _SubmitButton(controller: controller),
        ],
      );
    });
  }
}

class _VisibilityToggle extends StatelessWidget {
  const _VisibilityToggle({required this.isVisible, required this.onTap});

  final bool isVisible;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Semantics(
      label: isVisible ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi',
      button: true,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            isVisible ? FLucideIcons.eyeClosed : FLucideIcons.eye,
            size: 20,
            color: fColors.mutedForeground,
          ),
        ),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({required this.controller});

  final AdminLoginController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;
      return SizedBox(
        height: 48,
        child: Material(
          color: isSubmitting ? fColors.muted : fColors.primary,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isSubmitting ? null : () => _submit(context, controller),
            child: Center(
              child: Text(
                isSubmitting ? 'Memproses...' : 'Masuk',
                style: fTypography.display.sm.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isSubmitting
                      ? fColors.mutedForeground
                      : fColors.primaryForeground,
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
