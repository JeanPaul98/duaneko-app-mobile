import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../l10n/l10n.dart';

import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/language_sheet.dart';
import 'sign_in_or_up.dart';

const _lightStatusBar = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: Colors.transparent,
);

class _Slide {
  final String image;
  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations) text;
  const _Slide(this.image, this.title, this.text);
}

final _slides = <_Slide>[
  _Slide(
    'assets/images/imagepoubeille.jpg',
    (l) => l.slide1Title,
    (l) => l.slide1Text,
  ),
  _Slide('assets/images/ordure.png', (l) => l.slide2Title, (l) => l.slide2Text),
  _Slide('assets/images/Winner.png', (l) => l.slide3Title, (l) => l.slide3Text),
];

/// Présentation de l'application en trois écrans, avec indicateur de progression.
class OnboardingScreen extends StatefulWidget {
  final int initialPage;

  const OnboardingScreen({super.key, this.initialPage = 0});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _controller;
  late int _page;

  bool get _isLast => _page == _slides.length - 1;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage;
    _controller = PageController(initialPage: _page);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      _start();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _start() => Get.to(() => const SignInOrUp());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            flex: 11,
            child: PageView.builder(
              controller: _controller,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) =>
                  AnnotatedRegion<SystemUiOverlayStyle>(
                    value: _lightStatusBar,
                    child: _SlideImage(slide: _slides[i]),
                  ),
            ),
          ),
          Expanded(
            flex: 9,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.lg,
                  AppSpacing.page,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        for (var i = 0; i < _slides.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.only(right: 6),
                            height: 6,
                            width: i == _page ? 28 : 6,
                            decoration: BoxDecoration(
                              color: i == _page
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Expanded(
                      child: SingleChildScrollView(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          layoutBuilder: (current, previous) => Stack(
                            alignment: Alignment.topLeft,
                            children: [...previous, ?current],
                          ),
                          child: Column(
                            key: ValueKey(_page),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _slides[_page].title(context.l10n),
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _slides[_page].text(context.l10n),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        if (!_isLast) ...[
                          TextButton(
                            onPressed: _start,
                            child: Text(context.l10n.skip),
                          ),
                          const Spacer(),
                          SizedBox(
                            width: 168,
                            child: AppButton(
                              label: context.l10n.next,
                              icon: Icons.arrow_forward_rounded,
                              onPressed: _next,
                            ),
                          ),
                        ] else
                          Expanded(
                            child: AppButton(
                              label: context.l10n.getStarted,
                              icon: Icons.arrow_forward_rounded,
                              onPressed: _next,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideImage extends StatelessWidget {
  final _Slide slide;

  const _SlideImage({required this.slide});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(AppRadius.xl),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(slide.image, fit: BoxFit.cover),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.35),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.25),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          child: Stack(
            children: [
              const Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.page),
                  child: AppLogo(size: 52),
                ),
              ),
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: IconButton.filled(
                    tooltip: context.l10n.language,
                    onPressed: () => showLanguageSheet(context),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.45),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.language_rounded),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
