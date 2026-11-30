import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import '../../../core/widgets/app_brand.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../tourism/models/tourism_config.dart';
import '../../tourism/widgets/tourism_cover.dart';

/// A Home showcase of the existing Tourism configuration, without its own data.
class HomeTourismCarousel extends StatefulWidget {
  const HomeTourismCarousel({
    super.key,
    required this.config,
    required this.onCategoryTap,
    this.title = 'Explorar Macacu',
    this.description = '',
    this.imageUrl = '',
    this.logoUrl = '',
  });

  final TourismConfig config;
  final ValueChanged<TourismCategoryConfig> onCategoryTap;
  final String title;
  final String description;
  final String imageUrl;
  final String logoUrl;

  @override
  State<HomeTourismCarousel> createState() => _HomeTourismCarouselState();
}

class _HomeTourismCarouselState extends State<HomeTourismCarousel> {
  final _scrollController = ScrollController();
  final ValueNotifier<int> _activeCategory = ValueNotifier(0);
  double _cardExtent = 1;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateActiveCategory);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateActiveCategory)
      ..dispose();
    _activeCategory.dispose();
    super.dispose();
  }

  void _updateActiveCategory() {
    if (!_scrollController.hasClients || _cardExtent <= 0) return;
    final categoryCount = widget.config.categories
        .where((category) => category.active)
        .length;
    if (categoryCount == 0) return;
    final index = (_scrollController.offset / _cardExtent).round().clamp(
      0,
      categoryCount - 1,
    );
    if (_activeCategory.value != index) _activeCategory.value = index;
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.config.categories
        .where((category) => category.active)
        .toList(growable: false);
    if (categories.isEmpty) return const SizedBox.shrink();
    final sectionTitle = widget.title.trim().isEmpty
        ? 'Explorar Macacu'
        : widget.title.trim();
    final sectionDescription = widget.description.trim().isEmpty
        ? 'Descubra lugares especiais da cidade'
        : widget.description.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
          child: _ExploreGlassHeader(
            title: sectionTitle,
            description: sectionDescription,
            imageUrl: widget.imageUrl,
            logoUrl: widget.logoUrl,
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = ((constraints.maxWidth - 36) * .78).clamp(
              200.0,
              320.0,
            );
            _cardExtent = width + 12;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var index = 0; index < categories.length; index++)
                        Padding(
                          padding: EdgeInsets.only(
                            right: index == categories.length - 1 ? 0 : 12,
                          ),
                          child: SizedBox(
                            width: width,
                            child: ValueListenableBuilder<int>(
                              valueListenable: _activeCategory,
                              builder: (context, activeIndex, _) {
                                final visibleIndex = activeIndex.clamp(
                                  0,
                                  categories.length - 1,
                                );
                                final isActive = index == visibleIndex;
                                return AnimatedScale(
                                  scale: isActive ? 1 : .985,
                                  duration:
                                      MediaQuery.disableAnimationsOf(context)
                                      ? Duration.zero
                                      : const Duration(milliseconds: 180),
                                  curve: Curves.easeOutCubic,
                                  child: TourismCover(
                                    key: ValueKey(categories[index].key),
                                    title: categories[index].name,
                                    imageUrl: categories[index].imageUrl,
                                    showIcon: false,
                                    showAccent: false,
                                    fallbackAsset: tourismCategoryFallbackAsset(
                                      categories[index].key,
                                    ),
                                    compact: true,
                                    onTap: () =>
                                        widget.onCategoryTap(categories[index]),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (categories.length > 1)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                    child: ValueListenableBuilder<int>(
                      valueListenable: _activeCategory,
                      builder: (context, activeIndex, _) {
                        final visibleIndex = activeIndex.clamp(
                          0,
                          categories.length - 1,
                        );
                        return Semantics(
                          container: true,
                          label:
                              'Carrossel de categorias, item ${visibleIndex + 1} de ${categories.length}',
                          child: ExcludeSemantics(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (
                                  var index = 0;
                                  index < categories.length;
                                  index++
                                )
                                  AnimatedContainer(
                                    duration:
                                        MediaQuery.disableAnimationsOf(context)
                                        ? Duration.zero
                                        : const Duration(milliseconds: 180),
                                    curve: Curves.easeOutCubic,
                                    width: index == visibleIndex ? 18 : 6,
                                    height: 6,
                                    margin: const EdgeInsets.only(right: 5),
                                    decoration: BoxDecoration(
                                      color: index == visibleIndex
                                          ? AppColors.orange
                                          : AppColors.ocean.withValues(
                                              alpha: .22,
                                            ),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ExploreGlassHeader extends StatelessWidget {
  const _ExploreGlassHeader({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.logoUrl,
  });

  final String title;
  final String description;
  final String imageUrl;
  final String logoUrl;

  @override
  Widget build(BuildContext context) {
    final coverUrl = imageUrl.trim();
    if (coverUrl.isEmpty && title.trim() == 'Explorar Macacu') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Semantics(
          image: true,
          label: 'Tudo Aqui Macacu. Explorar Macacu. A cidade na sua mão.',
          child: Image.asset(
            'assets/images/explore-macacu-cover-v2.png',
            key: const ValueKey('explore-macacu-cover-art'),
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: Stack(
        children: [
          if (coverUrl.isNotEmpty)
            Positioned.fill(
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Image.network(
                  coverUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.expand(),
                ),
              ),
            ),
          BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: .88),
                    AppColors.skyTint.withValues(alpha: .66),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppRadii.card),
                border: Border.all(color: Colors.white.withValues(alpha: .94)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.ocean.withValues(alpha: .10),
                    blurRadius: 20,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppBrand(logoUrl: logoUrl, compact: true),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.orange,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(description, textAlign: TextAlign.center),
                  Text(tudoAquiAppSlogan, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
