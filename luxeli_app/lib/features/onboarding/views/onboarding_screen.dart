import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_page_content.dart';
import '../widgets/onboarding_page_indicator.dart';
import '../widgets/onboarding_skip_button.dart';
import '../widgets/language_selection_dailog.dart';
import '../../get_started/providers/language_provider.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final onboardingProvider = context.read<OnboardingProvider>();
      onboardingProvider.initializePageController();
      _showLanguageDialog();
    });
  }

  void _showLanguageDialog() {
    final languageProvider = context.read<LanguageProvider>();
    // Initialize languages if not already
    if (languageProvider.languages.isEmpty) {
      languageProvider.initializeLanguages();
    }

    LanguageSelectionDialog.show(context).then((selectedCode) {
      if (selectedCode != null) {
        languageProvider.selectLanguage(selectedCode);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<OnboardingProvider>(
        builder: (context, provider, child) {
          return Stack(
            children: [
              PageView.builder(
                controller: provider.pageController,
                onPageChanged: (index) {
                  provider.setCurrentPage(index);
                },
                itemCount: provider.totalPages,
                itemBuilder: (context, index) {
                  return OnboardingPageContent(
                    onboardingData: provider.onboardingPages[index],
                  );
                },
              ),
              Positioned(
                left: 20,
                bottom: 30,
                child: SafeArea(
                  child: OnboardingPageIndicator(
                    currentPage: provider.currentPage,
                    totalPages: provider.totalPages,
                  ),
                ),
              ),
              Positioned(
                right: 20,
                bottom: 20,
                child: SafeArea(
                  child: OnboardingSkipButton(
                    isLastPage: provider.isLastPage,
                    onSkip: () {
                      if (provider.isLastPage) {
                        provider.completeOnboarding();
                        if (context.mounted) {
                          Navigator.of(
                            context,
                          ).pushReplacementNamed('/get-started');
                        }
                      } else {
                        provider.skipToEnd();
                      }
                    },
                    onNext: () {
                      if (provider.isLastPage) {
                        provider.completeOnboarding();
                        if (context.mounted) {
                          Navigator.of(
                            context,
                          ).pushReplacementNamed('/get-started');
                        }
                      } else {
                        provider.nextPage();
                      }
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
