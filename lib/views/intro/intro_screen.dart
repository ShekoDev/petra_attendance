import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../home/attendance_screen.dart';
import 'intro_page_model.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<IntroPageModel> _pages = [
    IntroPageModel(
      title: 'التوزيع اليومي',
      description: 'وزّع عمالك على المواقع في ثوانٍ بناءً على مهاراتهم',
      icon: Icons.people_alt_outlined,
      gradient: [AppTheme.primaryGreen, Colors.black],
    ),
    IntroPageModel(
      title: 'الذكاء الاصطناعي',
      description: 'زرار الـ AI بيختار الفني المناسب للموقع أوتوماتيكياً',
      icon: Icons.auto_awesome,
      gradient: [const Color(0xFF1B5E20), Colors.black],
    ),
    IntroPageModel(
      title: 'تقارير PDF',
      description: 'احترافية في التقارير — أرسل كشف الحضور للإدارة بضغطة زر',
      icon: Icons.picture_as_pdf,
      gradient: [const Color(0xFF0D47A1), Colors.black],
    ),
    IntroPageModel(
      title: 'المواقع والخرائط',
      description: 'سجّل إحداثيات كل موقع وشوفه على الخريطة',
      icon: Icons.map,
      gradient: [const Color(0xFFE65100), Colors.black],
    ),
  ];

  void _finishIntro() async {
    final prefs = await SharedPreferences.getInstance();
    // Use intro_seen to match splash_screen.dart logic
    await prefs.setBool('intro_seen', true);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AttendanceScreen()),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              if (index < _pages.length) {
                setState(() => _currentPage = index);
              }
            },
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              if (index >= _pages.length) return const SizedBox.shrink();
              final page = _pages[index];
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: page.gradient,
                  ),
                ),
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TweenAnimationBuilder(
                          tween: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero),
                          duration: const Duration(milliseconds: 800),
                          builder: (context, Offset offset, child) {
                            return FractionalTranslation(
                              translation: offset,
                              child: child,
                            );
                          },
                          child: Icon(
                            page.icon,
                            size: 150,
                            color: AppTheme.accentGold,
                          ),
                        ),
                        const SizedBox(height: 50),
                        Text(
                          page.title,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'Amiri',
                          ),
                        ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            page.description,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.white70,
                              fontFamily: 'Amiri',
                            ),
                          ),
                        ),
                        // Add bottom padding to avoid overlap with navigation controls
                        const SizedBox(height: 150),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          
          // Navigation Controls
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        height: 10,
                        width: _currentPage == index ? 25 : 10,
                        decoration: BoxDecoration(
                          color: _currentPage == index ? AppTheme.accentGold : Colors.white38,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: _finishIntro,
                        child: const Text(
                          'تخطي',
                          style: TextStyle(color: Colors.white70, fontSize: 18, fontFamily: 'Amiri'),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accentGold,
                          foregroundColor: AppTheme.primaryGreen,
                          minimumSize: const Size(120, 50),
                        ),
                        onPressed: () {
                          if (_currentPage >= _pages.length - 1) {
                            _finishIntro();
                          } else {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                        child: Text(
                          (_currentPage >= _pages.length - 1) ? 'ابدأ الآن' : 'التالي',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Amiri'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
