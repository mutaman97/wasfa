import 'package:erx/app/app_theme.dart';
import 'package:erx/models/onboard_page_model.dart';
import 'package:erx/widgets/background_bubbles.dart';
import 'package:erx/widgets/onboard_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OnBoardingScreen extends StatefulWidget {
  final VoidCallback? onComplete;
  final List<OnBoardPageModel> pages;
  const OnBoardingScreen({Key? key, this.onComplete, required this.pages})
    : super(key: key);

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  int _currentPage = 0;

  bool get _isLastPage => _currentPage == widget.pages.length - 1;

  /// Advances to the next page, or completes onboarding if on the last page.
  void _onNextPressed() {
    if (_isLastPage) {
      widget.onComplete?.call();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      body: Stack(
        children: [
          const BackgroundBubbles(),
          PageView(
            onPageChanged: (value) {
              setState(() {
                _currentPage = value;
              });
            },
            controller: _pageController,
            children: [
              for (int i = 0; i < widget.pages.length; i++)
                OnBoardPage(data: widget.pages[i]),
            ],
          ),
          if (!_isLastPage)
            Positioned(
              top: 30,
              right: 10,
              child: TextButton(
                onPressed: widget.onComplete,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Skip",
                      style: GoogleFonts.nunito(
                        color: colors.textDefaultColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: colors.textDefaultColor,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Expanded(flex: 6, child: SizedBox()),
              Expanded(
                flex: 2,
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int i = 0; i < 3; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: Container(
                            height: 10,
                            width: 10,
                            decoration: BoxDecoration(
                              color: i == _currentPage
                                  ? colors.territoryColor
                                  : colors.onPrimary,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 30,
            child: Center(
              child: MaterialButton(
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
                color: colors.territoryColor,
                onPressed: _onNextPressed,
                child: Text(
                  _isLastPage ? "Get Started" : "Next",
                  style: GoogleFonts.nunito(
                    fontSize: 22,
                    color: colors.whiteColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
