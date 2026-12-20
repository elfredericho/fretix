import 'dart:async';
import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:material_ui/material_ui.dart';

import 'badges.dart';
import 'movie_widgets.dart';

const Duration _transitionDuration = Duration(milliseconds: 420);

/// Posisi satu poster di tumpukan: geser, putar, skala, dan transparansi.
class _CardPose {
  const _CardPose({
    required this.dx,
    required this.dy,
    required this.degrees,
    required this.scale,
    required this.opacity,
  });

  final double dx;
  final double dy;
  final double degrees;
  final double scale;
  final double opacity;

  static double _mix(double from, double to, double t) =>
      from + (to - from) * t;

  static _CardPose lerp(_CardPose from, _CardPose to, double t) => _CardPose(
    dx: _mix(from.dx, to.dx, t),
    dy: _mix(from.dy, to.dy, t),
    degrees: _mix(from.degrees, to.degrees, t),
    scale: _mix(from.scale, to.scale, t),
    opacity: _mix(from.opacity, to.opacity, t),
  );
}

class _PoseTween extends Tween<_CardPose> {
  _PoseTween({required _CardPose end}) : super(end: end);

  @override
  _CardPose lerp(double t) => _CardPose.lerp(begin ?? end!, end!, t);
}

/// Ukuran dan posisi poster untuk layar lebar dan layar sempit.
class _HeroLayout {
  const _HeroLayout({
    required this.height,
    required this.padding,
    required this.poses,
    required this.frontHovered,
    required this.exitNext,
    required this.exitPrevious,
    required this.pivot,
    required this.showsBadge,
  });

  final double height;
  final EdgeInsets padding;

  /// Posisi poster depan, kedua, dan ketiga.
  final List<_CardPose> poses;
  final _CardPose? frontHovered;
  final _CardPose exitNext;
  final _CardPose exitPrevious;
  final Alignment pivot;
  final bool showsBadge;

  /// Poster di luar tiga teratas: diam di belakang dan tak terlihat.
  _CardPose get hiddenPose {
    final last = poses.last;
    return _CardPose(
      dx: last.dx,
      dy: last.dy,
      degrees: last.degrees,
      scale: last.scale,
      opacity: 0,
    );
  }

  static const wide = _HeroLayout(
    height: 400,
    padding: EdgeInsets.symmetric(horizontal: 56, vertical: 40),
    poses: [
      _CardPose(dx: 0, dy: 0, degrees: 2, scale: 1, opacity: 1),
      _CardPose(dx: 12, dy: 8, degrees: 6, scale: 0.96, opacity: 0.92),
      _CardPose(dx: -14, dy: 12, degrees: -6, scale: 0.92, opacity: 0.8),
    ],
    frontHovered: _CardPose(dx: 0, dy: 0, degrees: 0, scale: 1, opacity: 1),
    exitNext: _CardPose(dx: 48, dy: -16, degrees: 12, scale: 1.06, opacity: 0),
    exitPrevious: _CardPose(
      dx: -48,
      dy: -16,
      degrees: -12,
      scale: 1.06,
      opacity: 0,
    ),
    pivot: Alignment.center,
    showsBadge: true,
  );

  static const compact = _HeroLayout(
    height: 220,
    padding: EdgeInsets.fromLTRB(16, 16, 28, 28),
    poses: [
      _CardPose(dx: 0, dy: 0, degrees: 0, scale: 1, opacity: 1),
      _CardPose(dx: 10, dy: 4, degrees: 4.5, scale: 0.94, opacity: 0.92),
      _CardPose(dx: 18, dy: 8, degrees: 9, scale: 0.88, opacity: 0.78),
    ],
    frontHovered: null,
    exitNext: _CardPose(dx: -44, dy: -6, degrees: -8, scale: 0.95, opacity: 0),
    exitPrevious: _CardPose(
      dx: -44,
      dy: -6,
      degrees: -8,
      scale: 0.95,
      opacity: 0,
    ),
    pivot: Alignment.bottomCenter,
    showsBadge: false,
  );
}

/// Carousel film unggulan di bagian atas Beranda.
///
/// Indeks aktif disimpan oleh pemanggil (controller); widget ini hanya
/// menampilkan dan menganimasikan perpindahan.
class HeroCarousel extends StatefulWidget {
  const HeroCarousel({
    super.key,
    required this.movies,
    required this.activeIndex,
    required this.onIndexChanged,
    this.onMovieTap,
  });

  final List<Movie> movies;
  final int activeIndex;
  final ValueChanged<int> onIndexChanged;
  final ValueChanged<Movie>? onMovieTap;

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel>
    with WidgetsBindingObserver {
  static const Duration _autoPlayInterval = Duration(seconds: 5);

  Timer? _autoTimer;
  bool _isInteracting = false;
  bool _isAppActive = true;

  /// Poster yang sedang terbang keluar (indeks di daftar film).
  int? _exitingIndex;
  int _exitDirection = 1;
  int _pendingDirection = 1;
  bool _isFrontHovered = false;
  double _dragDistance = 0;
  Timer? _exitTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startAutoPlay();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isAppActive = state == AppLifecycleState.resumed;
  }

  void _startAutoPlay() {
    _autoTimer?.cancel();
    if (widget.movies.length < 2) return;
    _autoTimer = Timer.periodic(_autoPlayInterval, (_) {
      if (!mounted || _isInteracting || _isFrontHovered || !_isAppActive) {
        return;
      }
      if (MediaQuery.disableAnimationsOf(context)) return;
      _goNext();
    });
  }

  @override
  void didUpdateWidget(HeroCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isSameList = oldWidget.movies.length == widget.movies.length;
    if (!isSameList) _startAutoPlay();
    if (isSameList && oldWidget.activeIndex != widget.activeIndex) {
      _exitingIndex = oldWidget.activeIndex;
      _exitDirection = _pendingDirection;
      _exitTimer?.cancel();
      _exitTimer = Timer(_transitionDuration, () {
        if (mounted) setState(() => _exitingIndex = null);
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autoTimer?.cancel();
    _exitTimer?.cancel();
    super.dispose();
  }

  bool get _canNavigate => widget.movies.length > 1 && _exitingIndex == null;

  void _goTo(int index, {int? direction}) {
    if (!_canNavigate || index == widget.activeIndex) return;
    _pendingDirection = direction ?? (index > widget.activeIndex ? 1 : -1);
    widget.onIndexChanged(index);
    _startAutoPlay();
  }

  void _goNext() =>
      _goTo((widget.activeIndex + 1) % widget.movies.length, direction: 1);

  void _goPrevious() => _goTo(
    (widget.activeIndex - 1 + widget.movies.length) % widget.movies.length,
    direction: -1,
  );

  void _onDragEnd(double threshold) {
    if (_dragDistance <= -threshold) {
      _goNext();
    } else if (_dragDistance >= threshold) {
      _goPrevious();
    }
    _dragDistance = 0;
    _isInteracting = false;
    _startAutoPlay();
  }

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final movies = widget.movies;
    if (movies.isEmpty) return const SizedBox.shrink();

    final isWide = !Breakpoints.isMobile(context);
    final layout = isWide ? _HeroLayout.wide : _HeroLayout.compact;
    final hasMany = movies.length > 1;
    final active = widget.activeIndex.clamp(0, movies.length - 1).toInt();
    final activeMovie = movies[active];
    final onTap = widget.onMovieTap;

    final info = AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.centerLeft,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: _HeroInfo(
        key: ValueKey(activeMovie.id),
        movie: activeMovie,
        isWide: isWide,
        onTap: onTap == null ? null : () => onTap(activeMovie),
      ),
    );

    final content = Row(
      children: [
        Expanded(
          flex: isWide ? 6 : 1,
          child: Align(alignment: Alignment.centerLeft, child: info),
        ),
        SizedBox(width: isWide ? 32 : 12),
        if (isWide)
          Expanded(
            flex: 4,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = math.min(208.0, constraints.maxWidth - 40);
                return Center(
                  child: _buildPosterStack(
                    active: active,
                    layout: layout,
                    width: width,
                    height: width * 1.5,
                  ),
                );
              },
            ),
          )
        else
          _buildPosterStack(
            active: active,
            layout: layout,
            width: 112,
            height: 168,
          ),
      ],
    );

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: hasMany
          ? (_) {
              _dragDistance = 0;
              _isInteracting = true;
            }
          : null,
      onHorizontalDragUpdate: hasMany
          ? (details) => _dragDistance += details.delta.dx
          : null,
      onHorizontalDragEnd: hasMany ? (_) => _onDragEnd(isWide ? 40 : 36) : null,
      onHorizontalDragCancel: hasMany
          ? () {
              _dragDistance = 0;
              _isInteracting = false;
              _startAutoPlay();
            }
          : null,
      child: Container(
        height: layout.height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: fColors.secondary,
          border: Border.all(color: fColors.border),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            Padding(padding: layout.padding, child: content),
            if (hasMany) ...[
              if (isWide) ...[
                Positioned(
                  left: 12,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _ArrowButton(
                      icon: FLucideIcons.chevronLeft,
                      label: 'Sebelumnya',
                      onTap: _goPrevious,
                    ),
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _ArrowButton(
                      icon: FLucideIcons.chevronRight,
                      label: 'Berikutnya',
                      onTap: _goNext,
                    ),
                  ),
                ),
              ],
              Positioned(
                left: 0,
                right: 0,
                bottom: isWide ? 6 : 0,
                child: Center(
                  child: _buildDots(active: active, isWide: isWide),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDots({required int active, required bool isWide}) {
    final fColors = context.fColors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < widget.movies.length; index++)
          GestureDetector(
            onTap: () => _goTo(index),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: index == active ? (isWide ? 20 : 16) : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: index == active
                      ? fColors.primary
                      : (isWide
                            ? const Color(0xFFD4D4D8)
                            : fColors.mutedForeground.withValues(alpha: 0.3)),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPosterStack({
    required int active,
    required _HeroLayout layout,
    required double width,
    required double height,
  }) {
    final movies = widget.movies;
    final total = movies.length;
    final onTap = widget.onMovieTap;

    final entries = <({int index, int layer, _CardPose pose})>[];
    for (var index = 0; index < total; index++) {
      final position = (index - active + total) % total;
      if (index == _exitingIndex) {
        entries.add((
          index: index,
          layer: 40,
          pose: _exitDirection >= 0 ? layout.exitNext : layout.exitPrevious,
        ));
      } else if (position < layout.poses.length) {
        final frontHovered = layout.frontHovered;
        final isHovered =
            position == 0 && _isFrontHovered && frontHovered != null;
        entries.add((
          index: index,
          layer: 30 - position * 10,
          pose: isHovered ? frontHovered : layout.poses[position],
        ));
      } else {
        entries.add((index: index, layer: 0, pose: layout.hiddenPose));
      }
    }
    entries.sort((first, second) => first.layer.compareTo(second.layer));

    return MouseRegion(
      onEnter: (_) => setState(() => _isFrontHovered = true),
      onExit: (_) => setState(() => _isFrontHovered = false),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final entry in entries)
              Positioned.fill(
                key: ValueKey(movies[entry.index].id),
                child: _PosterCard(
                  movie: movies[entry.index],
                  pose: entry.pose,
                  pivot: layout.pivot,
                  showsBadge: layout.showsBadge,
                  isFront: entry.layer == 30,
                  onTap: onTap == null
                      ? null
                      : () => onTap(movies[entry.index]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PosterCard extends StatelessWidget {
  const _PosterCard({
    required this.movie,
    required this.pose,
    required this.pivot,
    required this.showsBadge,
    required this.isFront,
    required this.onTap,
  });

  final Movie movie;
  final _CardPose pose;
  final Alignment pivot;
  final bool showsBadge;
  final bool isFront;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    final card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x380F172A),
            blurRadius: 24,
            spreadRadius: -6,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PosterArt(movie),
            if (showsBadge)
              Positioned(top: 4, left: 4, child: AgeBadge(movie.ageRating)),
          ],
        ),
      ),
    );

    final interactiveCard = isFront
        ? MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(onTap: onTap, child: card),
          )
        : IgnorePointer(child: card);

    return TweenAnimationBuilder<_CardPose>(
      tween: _PoseTween(end: pose),
      duration: _transitionDuration,
      curve: const Cubic(0.22, 1, 0.36, 1),
      child: interactiveCard,
      builder: (context, value, child) => Opacity(
        opacity: value.opacity.clamp(0.0, 1.0).toDouble(),
        child: Transform.translate(
          offset: Offset(value.dx, value.dy),
          child: Transform.rotate(
            angle: value.degrees * math.pi / 180,
            alignment: pivot,
            child: Transform.scale(
              scale: value.scale,
              alignment: pivot,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Teks info ────────────────────────────────────────────────────────

class _HeroInfo extends StatelessWidget {
  const _HeroInfo({
    super.key,
    required this.movie,
    required this.isWide,
    required this.onTap,
  });

  final Movie movie;
  final bool isWide;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final synopsis = movie.synopsis?.trim() ?? '';
    final chipColor = fColors.border.withValues(alpha: 0.7);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 12 : 10,
            vertical: isWide ? 4 : 3,
          ),
          decoration: BoxDecoration(
            color: chipColor,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.star, size: isWide ? 14 : 13, color: fColors.primary),
              const SizedBox(width: 4),
              Text(
                'Sorotan',
                style: fTypography.body.xs2.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: isWide ? 12 : 8),
        Text(
          movie.title,
          maxLines: isWide ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          style: fTypography.display.lg.copyWith(
            fontSize: isWide ? 36 : 18,
            height: isWide ? 1.15 : 1.35,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: isWide ? 12 : 6),
        Wrap(
          spacing: isWide ? 10 : 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 10 : 8,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: chipColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                movie.genre,
                style: fTypography.body.xs2.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              formatDurasi(movie.durationMin),
              style: fTypography.body.xs2.copyWith(
                fontWeight: FontWeight.w500,
                color: fColors.mutedForeground,
              ),
            ),
            AgeBadge(movie.ageRating),
          ],
        ),
        if (synopsis.isNotEmpty) ...[
          SizedBox(height: isWide ? 12 : 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Text(
              synopsis,
              maxLines: isWide ? 3 : 2,
              overflow: TextOverflow.ellipsis,
              style: (isWide ? fTypography.body.xs : fTypography.body.xs2)
                  .copyWith(color: fColors.mutedForeground),
            ),
          ),
        ],
        SizedBox(height: isWide ? 16 : 10),
        _CtaButton(isWide: isWide, onTap: onTap),
      ],
    );
  }
}

class _CtaButton extends StatelessWidget {
  const _CtaButton({required this.isWide, required this.onTap});

  final bool isWide;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Material(
      color: fColors.primary,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: isWide ? 48 : null,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 24 : 14,
            vertical: isWide ? 0 : 8,
          ),
          child: Text(
            'Lihat Film',
            style: fTypography.body.xs.copyWith(
              fontSize: isWide ? 14 : 12,
              fontWeight: FontWeight.w600,
              color: fColors.primaryForeground,
            ),
          ),
        ),
      ),
    );
  }
}

class _ArrowButton extends StatefulWidget {
  const _ArrowButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  State<_ArrowButton> createState() => _ArrowButtonState();
}

class _ArrowButtonState extends State<_ArrowButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final accentColor = _isHovered ? fColors.primary : fColors.foreground;

    return Semantics(
      label: widget.label,
      button: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: fColors.background,
              shape: BoxShape.circle,
              border: Border.all(
                color: _isHovered ? fColors.primary : fColors.border,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Icon(widget.icon, size: 20, color: accentColor),
          ),
        ),
      ),
    );
  }
}
