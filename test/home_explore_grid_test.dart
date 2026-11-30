import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tudo_aqui_macacu/features/home/widgets/explore_glass_intro.dart';
import 'package:tudo_aqui_macacu/redesigned_app.dart';

void main() {
  testWidgets('Água e Gás fica à esquerda de Onde comer ou Pedir no Explorar', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final width in [320.0, 393.0, 600.0]) {
      await tester.binding.setSurfaceSize(Size(width, 900));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomScrollView(
              slivers: [
                HomeCategoryGrid(
                  categories: exploreCatalog,
                  onCategoryTap: (_) {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final featured = tester.widget<CategoryTile>(
        find.byWidgetPredicate(
          (widget) =>
              widget is CategoryTile && widget.category.name == 'Onde comer?',
        ),
      );
      expect(featured.displayLabel, 'Onde comer ou Pedir?');

      final rect = tester.getRect(
        find.byWidgetPredicate(
          (widget) =>
              widget is CategoryTile && widget.category.name == 'Onde comer?',
        ),
      );
      final waterGasRect = tester.getRect(
        find.byWidgetPredicate(
          (widget) =>
              widget is CategoryTile && widget.category.name == 'Água e Gás',
        ),
      );
      expect(waterGasRect.right, lessThan(rect.left), reason: 'width=$width');
      expect(
        waterGasRect.center.dy,
        closeTo(rect.center.dy, .5),
        reason: 'width=$width',
      );
      expect(rect.top, lessThan(50), reason: 'width=$width');
      expect(tester.takeException(), isNull, reason: 'width=$width');
    }
  });

  testWidgets('Explore glass header and category surfaces fit phone widths', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final width in [320.0, 360.0, 412.0]) {
      for (final textScale in [1.0, 1.5]) {
        await tester.binding.setSurfaceSize(Size(width, 1000));
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
              child: Scaffold(
                body: CustomScrollView(
                  slivers: [
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: ExploreGlassIntro(),
                      ),
                    ),
                    HomeCategoryGrid(
                      categories: exploreCatalog,
                      glassStyle: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ExploreGlassIntro), findsOneWidget);
        final tiles = tester.widgetList<CategoryTile>(
          find.byType(CategoryTile),
        );
        expect(tiles, isNotEmpty);
        expect(tiles.every((tile) => tile.glassStyle), isTrue);
        expect(
          tester.takeException(),
          isNull,
          reason: 'width=$width textScale=$textScale',
        );
      }
    }
  });
}
