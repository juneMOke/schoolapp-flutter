import 'dart:async';

import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_banner.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_bottom_bar.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_cart_button.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_catalog.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_side_pane.dart';

/// La mise en page : panier à côté du catalogue dès
/// [AppBreakpoints.boutiqueSideCartMin], sinon barre en bas, feuille, et panier
/// flottant quand celui du bandeau sort de l'écran (M9).
class PosBody extends StatefulWidget {
  final PosState state;
  final String? cashierName;
  final TextEditingController searchController;
  final FocusNode searchFocus;
  final int arrivals;
  final ValueChanged<String> onSearch;
  final ValueChanged<ArticleFamily?> onFamily;
  final ValueChanged<BoutiqueArticle> onArticle;
  final VoidCallback onRetry;
  final VoidCallback onReconnect;
  final VoidCallback onOpenSheet;
  final Widget panel;

  const PosBody({
    super.key,
    required this.state,
    required this.cashierName,
    required this.searchController,
    required this.searchFocus,
    required this.arrivals,
    required this.onSearch,
    required this.onFamily,
    required this.onArticle,
    required this.onRetry,
    required this.onReconnect,
    required this.onOpenSheet,
    required this.panel,
  });

  @override
  State<PosBody> createState() => PosBodyState();
}

class PosBodyState extends State<PosBody> {
  final _frame = GlobalKey();
  final _bannerCart = GlobalKey();
  final _floatingCart = GlobalKey();
  final _panel = GlobalKey();
  final _top = GlobalKey();
  bool _side = false;
  bool _floating = false;
  int _halos = 0;

  static Rect? _rectOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
  }

  /// Le panier visible, où un article ajouté arrive (M6).
  Rect? cartTarget() {
    if (_floating) return _rectOf(_floatingCart);
    return _bannerCartHidden() ? _rectOf(_panel) : _rectOf(_bannerCart);
  }

  void backToTop() => _reveal(_top);

  bool _bannerCartHidden() {
    final cart = _rectOf(_bannerCart);
    final frame = _rectOf(_frame);
    if (cart == null || frame == null) return false;
    final gone = frame.top - cart.top;
    return gone > cart.height * AppDimensions.boutiquePosFloatAt;
  }

  void _reveal(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    unawaited(
      Scrollable.ensureVisible(
        target,
        duration: etDuration(context, AppMotion.emphasis),
        curve: AppMotion.inOut,
      ),
    );
  }

  void _openCart() {
    if (!_side) return widget.onOpenSheet();
    _reveal(_panel);
    setState(() => _halos++);
  }

  bool _onScroll(ScrollNotification scroll) {
    if (scroll.metrics.axis != Axis.vertical) return false;
    final floating = !_side && _bannerCartHidden();
    if (floating != _floating) setState(() => _floating = floating);
    return false;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth - 2 * AppDimensions.spacingL;
      _side = width >= AppBreakpoints.boutiqueSideCartMin;
      final floating = _floating && !_side;
      return Stack(
        key: _frame,
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: AppPageBackground(
              width: PageContentWidth.wide,
              bottomNavigationBar: _side
                  ? null
                  : PosBottomBar(
                      state: widget.state,
                      arrivals: widget.arrivals,
                      onOpen: widget.onOpenSheet,
                    ),
              child: _content(),
            ),
          ),
          Positioned(
            top: AppSpacing.md,
            right: AppSpacing.md,
            child: _FloatingCart(
              visible: floating,
              child: PosCartButton(
                key: _floatingCart,
                state: widget.state,
                arrivals: widget.arrivals,
                onTap: _openCart,
              ),
            ),
          ),
        ],
      );
    },
  );

  Widget _content() {
    final catalog = PosCatalog(
      state: widget.state,
      searchController: widget.searchController,
      searchFocus: widget.searchFocus,
      onSearch: widget.onSearch,
      onFamily: widget.onFamily,
      onArticle: widget.onArticle,
      onRetry: widget.onRetry,
      onReconnect: widget.onReconnect,
    );
    return Column(
      key: _top,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PosBanner(
          today: SchoolTime.today(DateTime.now()),
          cashierName: widget.cashierName,
          cartButton: PosCartButton(
            key: _bannerCart,
            state: widget.state,
            arrivals: widget.arrivals,
            onTap: _openCart,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (!_side)
          catalog
        else
          PosSidePane(
            paneWidth: AppDimensions.boutiquePosCartWidth,
            pane: EtHalo(
              key: _panel,
              haloId: _halos == 0 ? null : _halos,
              color: AppColors.orDoux,
              repeat: 1,
              delay: AppMotion.flashDelay,
              borderRadius: AppRadius.brCard,
              child: widget.panel,
            ),
            child: catalog,
          ),
      ],
    );
  }
}

/// Descend de 10 px en fondu ; invisible, il ne reçoit rien (M9).
class _FloatingCart extends StatelessWidget {
  final bool visible;
  final Widget child;

  const _FloatingCart({required this.visible, required this.child});

  @override
  Widget build(BuildContext context) {
    final duration = etDuration(context, AppMotion.entrance);
    return IgnorePointer(
      ignoring: !visible,
      child: ExcludeSemantics(
        excluding: !visible,
        child: ExcludeFocus(
          excluding: !visible,
          child: AnimatedOpacity(
            duration: duration,
            opacity: visible ? 1 : 0,
            child: AnimatedScale(
              duration: duration,
              scale: visible ? 1 : AppDimensions.boutiquePosFloatScale,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
