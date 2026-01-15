import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_page_content.dart';
import '../widgets/onboarding_page_indicator.dart';
import '../widgets/onboarding_skip_button.dart';
import '../widgets/language_selection_dailog.dart';
import '../../get_started/providers/language_provider.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final onboardingProvider = Provider.of<OnboardingProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);

    // Initial check and show language dialog
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!languageProvider.languageDialogShown) {
        _showLanguageDialog(context, languageProvider);
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          PageView.builder(
            controller: onboardingProvider.pageController,
            onPageChanged: (index) {
              onboardingProvider.setCurrentPage(index);
            },
            itemCount: onboardingProvider.totalPages,
            itemBuilder: (context, index) {
              return OnboardingPageContent(
                onboardingData: onboardingProvider.onboardingPages[index],
              );
            },
          ),
          Positioned(
            left: 20,
            bottom: 30,
            child: SafeArea(
              child: OnboardingPageIndicator(
                currentPage: onboardingProvider.currentPage,
                totalPages: onboardingProvider.totalPages,
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: 20,
            child: SafeArea(
              child: OnboardingSkipButton(
                isLastPage: onboardingProvider.isLastPage,
                onSkip: () => _handleSkip(context, onboardingProvider),
                onNext: () => _handleNext(context, onboardingProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(
    BuildContext context,
    LanguageProvider languageProvider,
  ) {
    if (languageProvider.languages.isEmpty) {
      languageProvider.initializeLanguages();
    }

    languageProvider.setLanguageDialogShown(true);
    LanguageSelectionDialog.show(context).then((selectedCode) {
      if (selectedCode != null) {
        languageProvider.selectLanguage(selectedCode);
      }
    });
  }

  void _handleSkip(BuildContext context, OnboardingProvider provider) {
    if (provider.isLastPage) {
      provider.completeOnboarding();
      Navigator.of(context).pushReplacementNamed('/get-started');
    } else {
      provider.skipToEnd();
    }
  }

  void _handleNext(BuildContext context, OnboardingProvider provider) {
    if (provider.isLastPage) {
      provider.completeOnboarding();
      Navigator.of(context).pushReplacementNamed('/get-started');
    } else {
      provider.nextPage();
    }
  }
}
