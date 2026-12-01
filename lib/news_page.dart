import 'package:flutter/material.dart';

import 'data/news_items.dart';
import 'main.dart' show CcatColors, SiteFooter, SiteHeader;

final _newsCategories = ['All', ...latestUpdates.map((post) => post.category)];

const _featuredStory = _NewsStory(
  category: 'News',
  date: 'February 2026',
  readTime: '6 min read',
  author: 'Maya K.',
  bylineDate: 'February 18, 2026',
  title:
      'CCAT Supports “Point of Peace”: Ekaterina Korchagina’s Artist Residency & Installation at Bangkok Design Week 2026',
  excerpt:
      'Landscape architect Ekaterina Korchagina brings a temporary urban oasis to the heart of Bangkok: a place to pause, gather, and reconnect with the city.',
  artworkLabel: 'FEATURED / 01',
  accent: CcatColors.green,
  links: ['Bangkok Design Week 2026', 'Fall Studio · Point of Peace'],
  sectionHeading: 'Designing room to breathe',
  paragraphs: [
    'At the center of Bangkok Design Week, “Point of Peace” offered something increasingly rare in a busy city: a place to slow down. CCAT supported landscape architect Ekaterina Korchagina and the Fall Studio team in bringing this temporary urban oasis to life.',
    'Conceived as a pause within the city’s creative rhythm, the installation invited visitors to sit, meet, and reconnect with one another. Its simple idea became a generous public gesture—one that made room for rest as part of everyday urban life.',
    'Rather than compete with the surrounding city, the installation made space for it. A restrained palette of natural textures and soft forms helped the work feel welcoming, while its open layout let people encounter it in their own way.',
    'For the team, the project was a reminder that climate-conscious public spaces can begin with a human need. Shade, a seat, and a moment of calm can change how a street feels—and how people care for the places they share.',
  ],
);

final _newsStories = [
  _NewsStory.fromUpdatePost(
    latestUpdates[0],
    artworkLabel: 'UPDATE / 01',
    accent: CcatColors.green,
  ),
  _NewsStory.fromUpdatePost(
    latestUpdates[1],
    artworkLabel: 'UPDATE / 02',
    accent: CcatColors.purple,
  ),
  _NewsStory.fromUpdatePost(
    latestUpdates[2],
    artworkLabel: 'UPDATE / 03',
    accent: CcatColors.cyan,
  ),
];

class NewsPage extends StatefulWidget {
  const NewsPage({
    required this.isEnglish,
    required this.onLanguageChanged,
    this.onTabSelected,
    super.key,
  });

  final bool isEnglish;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<int>? onTabSelected;

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  final _scrollController = ScrollController();
  String _selectedCategory = 'All';
  _NewsStory? _selectedStory;
  var _showAllStories = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _openStory(_NewsStory story) {
    setState(() => _selectedStory = story);
    _scrollToTop();
  }

  void _backToNews() {
    setState(() => _selectedStory = null);
    _scrollToTop();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) _scrollController.jumpTo(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < 760;
    final isArticle = _selectedStory != null;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SiteHeader(
              isEnglish: widget.isEnglish,
              onLanguageSelected: widget.onLanguageChanged,
              currentIndex: 1,
              onTabSelected: (index) {
                if (index == 1) _backToNews();
                widget.onTabSelected?.call(index);
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isArticle ? 1200 : 1600,
                        ),
                        child: Padding(
                          padding: isArticle
                              ? EdgeInsets.symmetric(
                                  horizontal: isNarrow ? 24 : 56,
                                  vertical: 32,
                                )
                              : EdgeInsets.fromLTRB(
                                  isNarrow ? 24 : 56,
                                  isNarrow ? 64 : 96,
                                  isNarrow ? 24 : 56,
                                  isNarrow ? 72 : 112,
                                ),
                          child: _selectedStory == null
                              ? _NewsLanding(
                                  selectedCategory: _selectedCategory,
                                  showAllStories: _showAllStories,
                                  onCategorySelected: (category) => setState(
                                    () => _selectedCategory = category,
                                  ),
                                  onShowAll: () =>
                                      setState(() => _showAllStories = true),
                                  onStorySelected: _openStory,
                                )
                              : _NewsArticle(
                                  story: _selectedStory!,
                                  onBack: _backToNews,
                                ),
                        ),
                      ),
                    ),
                    const SiteFooter(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewsLanding extends StatelessWidget {
  const _NewsLanding({
    required this.selectedCategory,
    required this.showAllStories,
    required this.onCategorySelected,
    required this.onShowAll,
    required this.onStorySelected,
  });

  final String selectedCategory;
  final bool showAllStories;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onShowAll;
  final ValueChanged<_NewsStory> onStorySelected;

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < 760;
    final stories =
        _newsStories
            .where(
              (story) =>
                  selectedCategory == 'All' ||
                  story.category == selectedCategory,
            )
            .toList()
          ..sort((left, right) {
            final sectionOrder = _newsCategories
                .indexOf(left.category)
                .compareTo(_newsCategories.indexOf(right.category));
            if (sectionOrder != 0) return sectionOrder;
            return _newsStories
                .indexOf(left)
                .compareTo(_newsStories.indexOf(right));
          });
    final visibleStories = showAllStories ? stories : stories.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'EDITORIAL / 2026',
          style: TextStyle(
            color: CcatColors.coral,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'News & Updates',
          style: TextStyle(
            color: CcatColors.textPrimary,
            fontSize: isNarrow ? 38 : 48,
            height: 1.05,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.8,
          ),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 680),
          child: Text(
            'Latest stories, event coverage, project announcements, and '
            'international features from the CCAT ecosystem.',
            style: TextStyle(
              color: CcatColors.textMuted,
              fontSize: 16,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 34),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final category in _newsCategories)
              _NewsFilterChip(
                label: category,
                selected: category == selectedCategory,
                onPressed: () => onCategorySelected(category),
              ),
          ],
        ),
        const SizedBox(height: 56),
        _FeaturedStoryCard(
          story: _featuredStory,
          onTap: () => onStorySelected(_featuredStory),
        ),
        const SizedBox(height: 32),
        _NewsGrid(stories: visibleStories, onStorySelected: onStorySelected),
        if (!showAllStories && stories.length > visibleStories.length) ...[
          const SizedBox(height: 48),
          Center(
            child: OutlinedButton(
              onPressed: onShowAll,
              style: OutlinedButton.styleFrom(
                foregroundColor: CcatColors.textPrimary,
                side: const BorderSide(color: CcatColors.coral),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                minimumSize: const Size(150, 50),
                shape: const StadiumBorder(),
              ),
              child: const Text('Load More News'),
            ),
          ),
        ],
      ],
    );
  }
}

class _NewsFilterChip extends StatelessWidget {
  const _NewsFilterChip({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = selected ? CcatColors.gold : _categoryColor(label);
    return Semantics(
      button: true,
      selected: selected,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: selected
              ? CcatColors.textPrimary
              : _categoryTextColor(label),
          backgroundColor: selected ? color : Colors.transparent,
          side: BorderSide(color: color),
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
          minimumSize: const Size(0, 44),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        child: Text(label),
      ),
    );
  }
}

class _FeaturedStoryCard extends StatelessWidget {
  const _FeaturedStoryCard({required this.story, required this.onTap});

  final _NewsStory story;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 1000;
        final artwork = _NewsArtwork(story: story);
        final details = _FeaturedStoryDetails(
          story: story,
          onTap: onTap,
          compact: stacked,
        );

        return Material(
          color: CcatColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: CcatColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AspectRatio(aspectRatio: 1.35, child: artwork),
                    details,
                  ],
                )
              : ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 430),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        Expanded(flex: 6, child: artwork),
                        Expanded(flex: 6, child: details),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _FeaturedStoryDetails extends StatelessWidget {
  const _FeaturedStoryDetails({
    required this.story,
    required this.onTap,
    required this.compact,
  });

  final _NewsStory story;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(compact ? 28 : 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _StoryMetadata(story: story),
          const SizedBox(height: 18),
          Text(
            story.title,
            style: const TextStyle(
              color: CcatColors.textPrimary,
              fontSize: 25,
              height: 1.18,
              fontWeight: FontWeight.w700,
              letterSpacing: -.7,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            story.excerpt,
            style: const TextStyle(
              color: CcatColors.textMuted,
              fontSize: 14,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: onTap,
              style: FilledButton.styleFrom(
                backgroundColor: CcatColors.green,
                foregroundColor: CcatColors.textPrimary,
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward, size: 16),
              label: const Text('Read Full Article'),
            ),
          ),
        ],
      ),
    );
  }
}

class _NewsGrid extends StatelessWidget {
  const _NewsGrid({required this.stories, required this.onStorySelected});

  final List<_NewsStory> stories;
  final ValueChanged<_NewsStory> onStorySelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1050
            ? 4
            : constraints.maxWidth >= 620
            ? 2
            : 1;
        final gap = 18.0;
        final cardWidth =
            (constraints.maxWidth - (columns - 1) * gap) / columns;
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final cardHeight = (cardWidth / 1.9 + 310) * textScale;

        return Wrap(
          alignment: WrapAlignment.center,
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final story in stories)
              SizedBox(
                width: cardWidth,
                height: cardHeight,
                child: _NewsCard(
                  story: story,
                  onTap: () => onStorySelected(story),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({required this.story, required this.onTap});

  final _NewsStory story;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CcatColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: CcatColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(aspectRatio: 1.9, child: _NewsArtwork(story: story)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story.category,
                      style: TextStyle(
                        color: _categoryTextColor(story.category),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      story.title,
                      style: const TextStyle(
                        color: CcatColors.textPrimary,
                        fontSize: 21,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      story.excerpt,
                      style: const TextStyle(
                        color: CcatColors.textMuted,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            story.date,
                            style: const TextStyle(
                              color: CcatColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'READ MORE',
                              style: TextStyle(
                                color: story.accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: story.accent,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewsArticle extends StatelessWidget {
  const _NewsArticle({required this.story, required this.onBack});

  final _NewsStory story;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: onBack,
          style: TextButton.styleFrom(
            foregroundColor: CcatColors.textPrimary,
            minimumSize: const Size(0, 44),
            padding: EdgeInsets.zero,
          ),
          icon: const Icon(Icons.arrow_back, size: 16),
          label: const Text('All news'),
        ),
        const SizedBox(height: 24),
        _ArticleHero(story: story),
        const SizedBox(height: 48),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ArticleAuthor(story: story),
                const SizedBox(height: 22),
                for (final (index, paragraph) in story.paragraphs.indexed) ...[
                  if (index > 0) const SizedBox(height: 18),
                  if (index == 2 && story.sectionHeading != null) ...[
                    const SizedBox(height: 34),
                    Text(
                      story.sectionHeading!,
                      style: const TextStyle(
                        color: CcatColors.textPrimary,
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    paragraph,
                    style: TextStyle(
                      color: index == 0
                          ? CcatColors.textPrimary
                          : CcatColors.textMuted,
                      fontSize: index == 0 ? 17 : 15,
                      height: index == 0 ? 1.6 : 1.7,
                      fontWeight: index == 0 ? FontWeight.w600 : null,
                    ),
                  ),
                ],
                if (!story.hasFullArticleCopy) ...[
                  const SizedBox(height: 18),
                  const Text(
                    'Full article copy is not available in this local sample yet.',
                    style: TextStyle(
                      color: CcatColors.textMuted,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                const SizedBox(height: 72),
                _StoryLinks(story: story),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ArticleHero extends StatelessWidget {
  const _ArticleHero({required this.story});

  final _NewsStory story;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 850) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 1.4,
                child: _NewsArtwork(story: story, articleHero: true),
              ),
              _ArticleHeroCard(story: story),
            ],
          );
        }

        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 430),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: _NewsArtwork(story: story, articleHero: true),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: constraints.maxWidth * .53,
                  top: 44,
                  bottom: 32,
                ),
                child: _ArticleHeroCard(story: story),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ArticleHeroCard extends StatelessWidget {
  const _ArticleHeroCard({required this.story});

  final _NewsStory story;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 760 ? 22 : 32),
      decoration: BoxDecoration(
        color: CcatColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CcatColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StoryMetadata(story: story),
          const SizedBox(height: 18),
          Text(
            story.title,
            style: const TextStyle(
              color: CcatColors.textPrimary,
              fontSize: 30,
              height: 1.12,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.1,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            story.excerpt,
            style: const TextStyle(
              color: CcatColors.textMuted,
              fontSize: 14,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'SCROLL TO READ  ↓',
            style: TextStyle(
              color: story.accent,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleAuthor extends StatelessWidget {
  const _ArticleAuthor({required this.story});

  final _NewsStory story;

  @override
  Widget build(BuildContext context) {
    final author = story.author;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: CcatColors.surface, width: 2)),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (author != null)
            CircleAvatar(
              radius: 19,
              backgroundColor: story.accent,
              foregroundColor: CcatColors.textPrimary,
              child: Text(
                author
                    .split(RegExp(r'\s+'))
                    .map((part) => part.isEmpty ? '' : part[0])
                    .take(2)
                    .join(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (author != null)
                Text(
                  author,
                  style: const TextStyle(
                    color: CcatColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              Text(
                author == null
                    ? story.date
                    : 'CCAT Editorial · ${story.bylineDate ?? story.date}',
                style: const TextStyle(
                  color: CcatColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StoryLinks extends StatelessWidget {
  const _StoryLinks({required this.story});

  final _NewsStory story;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Explore the story',
          style: TextStyle(
            color: CcatColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        if (story.links.isEmpty)
          const Text(
            'Related links will be added when this story is connected to its published sources.',
            style: TextStyle(color: CcatColors.textMuted, fontSize: 13),
          )
        else
          for (final link in story.links)
            _StoryLinkRow(label: link, accent: story.accent),
      ],
    );
  }
}

class _StoryLinkRow extends StatelessWidget {
  const _StoryLinkRow({required this.label, required this.accent});

  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: accent.withValues(alpha: .35))),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const unavailable = Text(
            'Link unavailable',
            style: TextStyle(color: CcatColors.textMuted, fontSize: 12),
          );
          if (constraints.maxWidth < 480) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(label), const SizedBox(height: 6), unavailable],
            );
          }
          return Row(
            children: [
              Expanded(child: Text(label)),
              const SizedBox(width: 12),
              unavailable,
            ],
          );
        },
      ),
    );
  }
}

class _StoryMetadata extends StatelessWidget {
  const _StoryMetadata({required this.story});

  final _NewsStory story;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: story.accent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            story.category,
            style: const TextStyle(
              color: CcatColors.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          story.readTime == null
              ? story.date
              : '${story.date} · ${story.readTime}',
          style: const TextStyle(color: CcatColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}

class _NewsArtwork extends StatelessWidget {
  const _NewsArtwork({required this.story, this.articleHero = false});

  final _NewsStory story;
  final bool articleHero;

  @override
  Widget build(BuildContext context) {
    final dark = Color.lerp(story.accent, CcatColors.textPrimary, .68)!;
    final label = articleHero ? 'FIELD NOTES / 01' : story.artworkLabel;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [story.accent, dark],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Stack(
          children: [
            Align(
              alignment: articleHero ? Alignment.topLeft : Alignment.bottomLeft,
              child: Semantics(
                label: 'Tag: $label',
                child: Container(
                  color: const Color(0xFFE5E5E5),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: CcatColors.textPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .7,
                    ),
                  ),
                ),
              ),
            ),
            if (articleHero)
              const Align(
                alignment: Alignment.topRight,
                child: Text(
                  'Bangkok · Thailand',
                  style: TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            if (articleHero)
              Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Text(
                    'A quieter kind of city gathering',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            if (articleHero)
              const Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'BANGKOK DESIGN WEEK 2026',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Color _categoryColor(String category) => switch (category) {
  'News' => CcatColors.green,
  'Announcement' => CcatColors.green,
  'Insights' => CcatColors.purple,
  'Community' => CcatColors.cyan,
  'Press' => CcatColors.purple,
  'Announcements' => CcatColors.cyan,
  'Talks & Features' => CcatColors.coral,
  _ => CcatColors.gold,
};

Color _categoryTextColor(String category) => switch (category) {
  'News' => const Color(0xFF267A38),
  'Announcement' => const Color(0xFF267A38),
  'Insights' => const Color(0xFF574CFF),
  'Community' => const Color(0xFF246D83),
  'Press' => const Color(0xFF574CFF),
  'Announcements' => const Color(0xFF246D83),
  'Talks & Features' => const Color(0xFFA74323),
  _ => const Color(0xFF8A6100),
};

class _NewsStory {
  const _NewsStory({
    required this.category,
    required this.date,
    required this.title,
    required this.excerpt,
    required this.artworkLabel,
    required this.accent,
    required this.paragraphs,
    this.links = const [],
    this.readTime,
    this.author,
    this.bylineDate,
    this.sectionHeading,
    this.hasFullArticleCopy = true,
  });

  factory _NewsStory.fromUpdatePost(
    UpdatePost post, {
    required String artworkLabel,
    required Color accent,
  }) {
    return _NewsStory(
      category: post.category,
      date: post.date,
      title: post.title,
      excerpt: post.excerpt,
      artworkLabel: artworkLabel,
      accent: accent,
      paragraphs: const [],
      hasFullArticleCopy: false,
    );
  }

  final String category;
  final String date;
  final String? readTime;
  final String title;
  final String excerpt;
  final String artworkLabel;
  final Color accent;
  final List<String> paragraphs;
  final List<String> links;
  final String? author;
  final String? bylineDate;
  final String? sectionHeading;
  final bool hasFullArticleCopy;
}
