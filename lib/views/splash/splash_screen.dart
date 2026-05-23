import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:shimmer/shimmer.dart';
import '../home/attendance_screen.dart';
import '../intro/intro_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late VideoPlayerController _controller;
  late AnimationController _textController;
  late AnimationController _pulseController;
  late AnimationController _extraTextController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _leftSlideAnimation;
  late Animation<Offset> _rightSlideAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _videoFadeAnimation;
  
  // Cool animation for extra text
  late Animation<double> _extraTextFade;
  late Animation<double> _extraTextScale;
  late Animation<Offset> _extraTextSlide;

  bool _isInitialized = false;
  bool _navigated = false;
  bool _showVideo = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    // Main Text Gathering Animation (Left & Right)
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _leftSlideAnimation = Tween<Offset>(
      begin: const Offset(-3.0, 0.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutQuart),
    );

    _rightSlideAnimation = Tween<Offset>(
      begin: const Offset(3.0, 0.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutQuart),
    );

    // Pulse Animation & Video Fade
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _pulseAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.3), weight: 50),
      TweenSequenceItem(tween: Tween<double>(begin: 1.3, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    _videoFadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );

    // Extra phrases "Cool" animation
    _extraTextController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _extraTextFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _extraTextController, curve: const Interval(0.0, 0.6, curve: Curves.easeIn)),
    );

    _extraTextScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _extraTextController, curve: const Interval(0.2, 0.8, curve: Curves.elasticOut)),
    );

    _extraTextSlide = Tween<Offset>(begin: const Offset(0, 2), end: Offset.zero).animate(
      CurvedAnimation(parent: _extraTextController, curve: const Interval(0.2, 1.0, curve: Curves.easeOutBack)),
    );

    _textController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Delay for video sync (total ~12s per user request logic)
        Future.delayed(const Duration(milliseconds: 10500), () {
          if (mounted) {
            _pulseController.forward().then((_) {
              setState(() {
                _showVideo = false;
              });
              _extraTextController.forward();
            });
          }
        });
      }
    });

    _controller = VideoPlayerController.asset('assets/videos/splash_video.mp4');
    _controller.initialize().then((_) {
      if (mounted) {
        setState(() => _isInitialized = true);

        if (kIsWeb) {
          _controller.setVolume(0.0);
        } else {
          _controller.setVolume(1.0);
        }

        _controller.setLooping(false);
        _controller.play();

        _textController.forward();
        _controller.addListener(_videoListener);
      }
    }).catchError((e) {
      debugPrint("Video error: $e");
      _textController.forward();
    });

    _timer = Timer(const Duration(seconds: 15), _navigateNext);
  }

  void _videoListener() {
    if (_controller.value.position >= _controller.value.duration) {
      _navigateNext();
    }
  }

  Future<void> _navigateNext() async {
    if (_navigated) return;
    _navigated = true;
    _timer?.cancel();
    _controller.removeListener(_videoListener);

    final prefs = await SharedPreferences.getInstance();
    bool seen = prefs.getBool('intro_seen') ?? false;

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => seen ? const AttendanceScreen() : const IntroScreen(),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _textController.dispose();
    _pulseController.dispose();
    _extraTextController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: () {
        if (_isInitialized) {
          _controller.setVolume(1.0);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        extendBodyBehindAppBar: true,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Background
            Image.asset(
              'assets/image/2233.jpeg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(color: Colors.black),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withOpacity(0.9),
                  ],
                  stops: const [0.0, 0.3, 0.7, 1.0],
                ),
              ),
            ),

            // Video (Centered)
            if (_isInitialized && _showVideo)
              FadeTransition(
                opacity: _videoFadeAnimation,
                child: Center(
                  child: Container(
                    width: size.width * 0.72,
                    height: size.width * 0.72,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: const Color(0xFF1565C0).withOpacity(0.5),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1565C0).withOpacity(0.35),
                          blurRadius: 30,
                          spreadRadius: 3,
                        )
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: AspectRatio(
                        aspectRatio: _controller.value.aspectRatio,
                        child: VideoPlayer(_controller),
                      ),
                    ),
                  ),
                ),
              ),

            // Center Content: Main Text + Extra Phrases
            Center(
              child: SingleChildScrollView(
                child: ScaleTransition(
                  scale: _pulseAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SlideTransition(
                        position: _leftSlideAnimation,
                        child: Shimmer.fromColors(
                          baseColor: const Color(0xFFFFB300),
                          highlightColor: Colors.white,
                          child: const Text(
                            'CONCRETE PETRA',
                            style: TextStyle(
                              fontSize: 32, // Larger size
                              fontWeight: FontWeight.bold,
                              letterSpacing: 4,
                              color: Color(0xFFFFB300),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SlideTransition(
                        position: _rightSlideAnimation,
                        child: const Text(
                          'للمقاولات المتخصصة',
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 24, // Larger size
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      
                      // Extra sentences with "Cool" Animation
                      if (!_showVideo)
                        FadeTransition(
                          opacity: _extraTextFade,
                          child: ScaleTransition(
                            scale: _extraTextScale,
                            child: SlideTransition(
                              position: _extraTextSlide,
                              child: Column(
                                children: [
                                  const SizedBox(height: 40),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                    decoration: BoxDecoration(
                                      border: Border.symmetric(
                                        horizontal: BorderSide(color: const Color(0xFFFFB300).withOpacity(0.3)),
                                      ),
                                    ),
                                    child: Shimmer.fromColors(
                                      baseColor: Colors.white,
                                      highlightColor: const Color(0xFFFFB300),
                                      child: const Text(
                                        'دقة في التنفيذ.. سرعة في الإنجاز',
                                        style: TextStyle(
                                          fontFamily: 'Amiri',
                                          fontSize: 22, // Bigger & Bolder
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 15),
                                  const Text(
                                    'شريكك الموثوق في عالم الإنشاءات',
                                    style: TextStyle(
                                      fontFamily: 'Amiri',
                                      fontSize: 18,
                                      color: Color(0xFFFFB300),
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
