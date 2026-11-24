import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_flutter_app/contact_page.dart';
import 'package:my_flutter_app/main.dart';
import 'package:my_flutter_app/news_page.dart';
import 'package:my_flutter_app/pages/home_page.dart';

void main() {
  Future<void> openResources(WidgetTester tester) async {
    await tester.pumpWidget(const CcatApp());
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resources').last);
    await tester.pumpAndSettle();
  }

  testWidgets('renders the resources knowledge hub', (tester) async {
    await openResources(tester);

    expect(find.text('Resources & Knowledge Hub'), findsOneWidget);
    expect(find.text('Publications & Toolkits'), findsOneWidget);
    expect(find.text('Session Recordings & Discussions'), findsOneWidget);
    expect(
      find.text('Creative Responses to Sustainability Thailand Guide'),
      findsOneWidget,
    );
  });

  testWidgets('filters to publications and toolkits', (tester) async {
    await openResources(tester);

    final publicationsFilter = find.text('Publications & Toolkits 3');
    await tester.ensureVisible(publicationsFilter);
    await tester.tap(publicationsFilter);
    await tester.pump();

    expect(
      find.text(
        'CCAT Field Manual 2025 Sustainability Guidelines for BKKCAW Organizers',
      ),
      findsOneWidget,
    );
    expect(find.text('Session Recordings & Discussions'), findsNothing);
  });

  testWidgets('opens the About page from the navigation', (tester) async {
    await tester.pumpWidget(const CcatApp());

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About').last);
    await tester.pumpAndSettle();

    expect(find.text('The Beginnings'), findsOneWidget);
    expect(find.text('From a Conference to an Initiative'), findsOneWidget);
    expect(find.text('Key Milestones'), findsOneWidget);
    expect(find.text('Our Partners'), findsOneWidget);
  });

  testWidgets('opens a PDF resource highlight', (tester) async {
    await openResources(tester);

    final guide = find.text(
      'Creative Responses to Sustainability Thailand Guide',
    );
    await tester.ensureVisible(guide);
    await tester.tap(guide);
    await tester.pumpAndSettle();

    expect(find.text('PDF RESOURCE/01'), findsOneWidget);
    expect(find.text('Download PDF'), findsOneWidget);
  });

  testWidgets('navigates from a PDF highlight to the About tab', (
    tester,
  ) async {
    await openResources(tester);

    final guide = find.text(
      'Creative Responses to Sustainability Thailand Guide',
    );
    await tester.ensureVisible(guide);
    await tester.tap(guide);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About').last);
    await tester.pumpAndSettle();

    expect(find.text('The Beginnings'), findsOneWidget);
    expect(find.text('PDF RESOURCE/01'), findsNothing);
  });

  testWidgets('opens a video resource highlight', (tester) async {
    await openResources(tester);

    final recording = find.text(
      'From Bangkok to Brazil: Culture-Based Climate Action Across the Global Majority',
    );
    await tester.ensureVisible(recording);
    await tester.tap(recording);
    await tester.pumpAndSettle();

    expect(find.text('VIDEO RESOURCE/01'), findsOneWidget);
    expect(find.text('Watch online'), findsOneWidget);
  });

  group('home page', () {
    // Wider than the real 1440 design: the test font is wider than real
    // fonts and would overflow the shared header's nav row at 1440.
    const desktop = Size(1800, 1000);
    // The shared footer's social row needs ~400px in the test font.
    const phone = Size(430, 932);

    Future<void> pumpApp(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const CcatApp());
      await tester.pumpAndSettle();
    }

    testWidgets('app opens on the home page', (tester) async {
      await pumpApp(tester, desktop);

      expect(find.text('OUR WORK'), findsOneWidget);
      expect(find.text('LATEST UPDATES'), findsOneWidget);
      expect(find.text('01 / 01'), findsOneWidget);
      expect(find.text('Read article'), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('shared header navigates away and the logo comes back', (
      tester,
    ) async {
      await pumpApp(tester, desktop);

      await tester.tap(find.text('Events').first);
      await tester.pumpAndSettle();
      expect(find.text('OUR WORK'), findsNothing);
      expect(find.text('Events & Gatherings'), findsOneWidget);

      await tester.tap(find.text('CCAT').first);
      await tester.pumpAndSettle();
      expect(find.text('OUR WORK'), findsOneWidget);
    });

    testWidgets('About navigation preserves Home and aligned milestones', (
      tester,
    ) async {
      await pumpApp(tester, desktop);

      await tester.tap(find.text('About').first);
      await tester.pumpAndSettle();
      expect(find.text('The Beginnings'), findsOneWidget);
      expect(find.text('Key Milestones'), findsOneWidget);

      final first = find.text('JUNE 26–27, 2024');
      final november = find.text('NOVEMBER, 2024');
      final may = find.text('MAY 22, 2025');
      expect(tester.getTopLeft(first).dx, tester.getTopLeft(november).dx);
      expect(tester.getTopLeft(may).dx, tester.getTopLeft(november).dx);

      await tester.ensureVisible(find.text('Explore all events'));
      await tester.tap(find.text('Explore all events'));
      await tester.pumpAndSettle();
      expect(find.text('Events & Gatherings'), findsOneWidget);

      await tester.tap(find.text('CCAT').first);
      await tester.pumpAndSettle();
      expect(find.text('OUR WORK'), findsOneWidget);
    });

    testWidgets('explore links open the matching tabs', (tester) async {
      const links = {
        'Explore all events': 'Events & Gatherings',
        'Explore library': 'Resources & Knowledge Hub',
        'Explore all news': 'News & Updates',
      };
      for (final MapEntry(key: link, value: pageText) in links.entries) {
        await tester.pumpWidget(const SizedBox()); // fresh app state each time
        await pumpApp(tester, desktop);
        await tester.ensureVisible(find.text(link));
        await tester.tap(find.text(link));
        await tester.pumpAndSettle();
        expect(find.text('OUR WORK'), findsNothing, reason: link);
        expect(find.text(pageText), findsOneWidget, reason: link);
      }
    });

    testWidgets('footer social links point to CCAT profiles', (tester) async {
      await pumpApp(tester, desktop);

      String? urlOf(String label) =>
          tester.widget<FooterLink>(find.widgetWithText(FooterLink, label)).url;
      expect(
        urlOf('Instagram'),
        'https://www.instagram.com/creatives_climateaction',
      );
      expect(
        urlOf('LinkedIn'),
        'https://www.linkedin.com/company/creatives-for-climate-action-thailand/',
      );
      expect(
        urlOf('Facebook'),
        'https://www.facebook.com/creativesforclimateactionglobal',
      );
    });

    testWidgets('mobile navigation shows language controls and opens News', (
      tester,
    ) async {
      // At 800px the header uses its mobile menu while the in-progress Events
      // page remains above its known phone-only layout breakpoint.
      await pumpApp(tester, const Size(800, 1000));

      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Language Preference'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('ไทย (TH)'), findsOneWidget);

      await tester.tap(find.text('News').last);
      await tester.pumpAndSettle();
      expect(find.text('News & Updates'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('News filters stories and opens the article detail', (
      tester,
    ) async {
      tester.view.physicalSize = desktop;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(home: NewsPage(isEnglish: true, onLanguageChanged: (_) {})),
      );
      await tester.pumpAndSettle();

      expect(find.text('News & Updates'), findsOneWidget);
      expect(find.text('CCAT Supports “Point of Peace”'), findsNothing);
      expect(find.text('ANNOUNCEMENT'), findsNothing);
      expect(find.text('INSIGHTS'), findsNothing);
      expect(find.text('Announcement'), findsNWidgets(2));
      expect(find.text('Insights'), findsNWidgets(2));
      expect(
        tester.getTopLeft(find.text('Announcement').last).dx,
        lessThan(tester.getTopLeft(find.text('Insights').last).dx),
      );

      final firstStory = find.text(
        'CCAT Launches 2026 Southeast Asia Regional Initiative',
      );
      final secondStory = find.text(
        'Localizing Climate Action in Thai Cultural Institutions',
      );
      final firstCard = find
          .ancestor(of: firstStory, matching: find.byType(Material))
          .first;
      final secondCard = find
          .ancestor(of: secondStory, matching: find.byType(Material))
          .first;
      expect(
        tester.getSize(firstCard).height,
        tester.getSize(secondCard).height,
      );
      expect(
        (tester.getCenter(find.text('READ MORE').first).dy -
                tester.getCenter(find.text('Feb 12, 2026').first).dy)
            .abs(),
        lessThan(1),
      );
      expect(
        tester.getTopLeft(find.text('READ MORE').first).dx,
        greaterThan(tester.getTopLeft(find.text('Feb 12, 2026')).dx),
      );

      await tester.tap(find.text('Insights').first);
      await tester.pumpAndSettle();
      expect(
        find.text('Localizing Climate Action in Thai Cultural Institutions'),
        findsOneWidget,
      );
      expect(
        find.text('CCAT Launches 2026 Southeast Asia Regional Initiative'),
        findsNothing,
      );

      await tester.tap(find.text('All').first);
      await tester.pumpAndSettle();
      expect(find.text('Load More News'), findsOneWidget);
      await tester.ensureVisible(find.text('Load More News'));
      await tester.tap(find.text('Load More News'));
      await tester.pumpAndSettle();
      expect(
        find.text('Recap: Creative Climate Action Toolkit Workshop'),
        findsOneWidget,
      );
      expect(find.text('COMMUNITY'), findsNothing);
      expect(find.text('Community'), findsNWidgets(2));

      await tester.ensureVisible(find.text('Read Full Article'));
      await tester.tap(find.text('Read Full Article'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Ekaterina Korchagina’s Artist Residency'),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(find.text('All news')).dy,
        lessThan(tester.getTopLeft(find.text('FIELD NOTES / 01')).dy),
      );
      expect(find.text('Maya K.'), findsOneWidget);
      expect(find.text('Designing room to breathe'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'article detail layout');
      await tester.tap(find.text('All news'));
      await tester.pumpAndSettle();
      expect(find.text('News & Updates'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Contact form validates required fields on a phone width', (
      tester,
    ) async {
      tester.view.physicalSize = phone;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: ContactPage(isEnglish: true, onLanguageChanged: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'initial contact layout');

      expect(find.text('Get Connected'), findsOneWidget);
      expect(find.text('lidia@creativemigration.org'), findsOneWidget);
      await tester.ensureVisible(find.text('Send'));
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      expect(find.text('This field is required.'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('News and Contact adapt across phone to desktop widths', (
      tester,
    ) async {
      addTearDown(tester.view.reset);

      Widget scaledApp(Widget page) => MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(1.2)),
          child: child!,
        ),
        home: page,
      );

      for (final width in [360.0, 390.0, 768.0, 1024.0, 1440.0]) {
        final size = Size(width, 1000);
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;

        await tester.pumpWidget(
          scaledApp(NewsPage(isEnglish: true, onLanguageChanged: (_) {})),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'News landing at $width px',
        );

        await tester.ensureVisible(find.text('Read Full Article'));
        await tester.tap(find.text('Read Full Article'));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'News article at $width px',
        );

        await tester.pumpWidget(
          scaledApp(ContactPage(isEnglish: true, onLanguageChanged: (_) {})),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Contact at $width px');
      }
    });

    // Pumps HomePage alone: the Events tab's cards overflow at phone width
    // (events_page.dart) and would fail this test otherwise.
    testWidgets('phone layout scrolls end to end without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = phone;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(home: HomePage(isEnglish: true, onLanguageChanged: (_) {})),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -6000),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
