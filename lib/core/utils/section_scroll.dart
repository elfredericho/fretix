import 'package:flutter/foundation.dart';

enum HomeSection { top, nowShowing, comingSoon }

/// Navbar minta scroll ke section, HomePage yang mengeksekusi.
class SectionScroll extends ChangeNotifier {
  HomeSection? _pending;
  HomeSection current = HomeSection.top;

  void request(HomeSection section) {
    current = section;
    _pending = section;
    notifyListeners();
  }

  /// Ambil permintaan yang belum dieksekusi (sekali pakai).
  HomeSection? consume() {
    final s = _pending;
    _pending = null;
    return s;
  }
}

final sectionScroll = SectionScroll();