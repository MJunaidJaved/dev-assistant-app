import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'document_list_screen.dart';
import 'chatbot_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _greetingController;
  late AnimationController _cardsController;
  late AnimationController _fabController;

  late Animation<double> _greetingFade;
  late Animation<Offset> _greetingSlide;
  late List<Animation<Offset>> _cardSlides;
  late List<Animation<double>> _cardFades;
  late Animation<double> _fabScale;
  late Animation<double> _fabPulse;

  final List<Map<String, dynamic>> _categories = [
    {
      'title': 'Software Development',
      'subtitle': 'REST APIs • Git • Engineering',
      'category': 'software_development',
      'icon': Icons.terminal_rounded,
      'color': const Color(0xFFFCB201), // Bright Amber
      'textColor': const Color(0xFF2C1609), // Deep Brown for contrast
    },
    {
      'title': 'Web Development',
      'subtitle': 'Node.js • MySQL • Deployment',
      'icon': Icons.language_rounded,
      'category': 'web_development',
      'color': const Color(0xFF483C27), // Charcoal Olive
      'textColor': Colors.white,
    },
    {
      'title': 'Mobile Development',
      'subtitle': 'Flutter • HTTP • Architecture',
      'icon': Icons.phone_android_rounded,
      'category': 'mobile_app_development',
      'color': const Color(0xFF2C1609), // Deep Mocha
      'textColor': Colors.white,
    },
  ];

  @override
  void initState() {
    super.initState();

    _greetingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _cardsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _greetingFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _greetingController, curve: Curves.easeOut),
    );
    _greetingSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _greetingController, curve: Curves.easeOutCubic),
    );

    _cardSlides = List.generate(3, (i) {
      return Tween<Offset>(
        begin: const Offset(0, 0.5),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _cardsController,
        curve: Interval(i * 0.2, 0.6 + i * 0.15, curve: Curves.easeOutCubic),
      ));
    });

    _cardFades = List.generate(3, (i) {
      return Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _cardsController,
        curve: Interval(i * 0.2, 0.6 + i * 0.15, curve: Curves.easeOut),
      ));
    });

    _fabScale = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.easeInOut),
    );
    _fabPulse = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.easeInOut),
    );

    Future.delayed(const Duration(milliseconds: 200), () {
      _greetingController.forward();
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      _cardsController.forward();
    });
  }

  @override
  void dispose() {
    _greetingController.dispose();
    _cardsController.dispose();
    _fabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A120B), // Deep Mocha/Black Background
      body: SafeArea(
        child: Stack(
          children: [
            // Background decorative circles
            Positioned(
              top: -60,
              right: -60,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFCB201).withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              bottom: 100,
              left: -40,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF483C27).withOpacity(0.12),
                ),
              ),
            ),

            // Main content
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),

                  // Greeting section
                  FadeTransition(
                    opacity: _greetingFade,
                    child: SlideTransition(
                      position: _greetingSlide,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFCB201).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              '✨  Professional Learning',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFFFCB201),
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Elevate Your\nCraft 🚀',
                            style: TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.1,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Modern resources for world-class developers.',
                            style: TextStyle(
                              fontSize: 15,
                              color: const Color(0xFFFCB201).withOpacity(0.7),
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Section label
                  FadeTransition(
                    opacity: _cardFades[0],
                    child: const Text(
                      'BROWSE CATEGORIES',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92735C),
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Category cards
                  ...List.generate(_categories.length, (i) {
                    final cat = _categories[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: FadeTransition(
                        opacity: _cardFades[i],
                        child: SlideTransition(
                          position: _cardSlides[i],
                          child: _CategoryCard(
                            title: cat['title'],
                            subtitle: cat['subtitle'],
                            icon: cat['icon'],
                            color: cat['color'],
                            textColor: cat['textColor'],
                            onTap: () {
                              HapticFeedback.lightImpact();
                              Navigator.push(
                                context,
                                _slideRoute(DocumentListScreen(
                                  category: cat['category'],
                                  title: cat['title'],
                                  themeColor: cat['color'],
                                  textColor: cat['textColor'],
                                )),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 100),
                ],
              ),
            ),

            // Floating chatbot button
            Positioned(
              bottom: 24,
              right: 24,
              child: ScaleTransition(
                scale: _fabScale,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ScaleTransition(
                      scale: _fabPulse,
                      child: Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFCB201).withOpacity(0.2),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        Navigator.push(
                          context,
                          _slideRoute(const ChatbotScreen()),
                        );
                      },
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFCB201),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFCB201).withOpacity(0.3),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.insights_rounded,
                          color: Color(0xFF2C1609),
                          size: 26,
                        ),
                      ),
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

  PageRoute _slideRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, animation, __) => page,
      transitionsBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.1),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      transitionDuration: const Duration(milliseconds: 500),
    );
  }
}

class _CategoryCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _pressScale;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _pressScale = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => _pressController.forward(),
        onTapUp: (_) {
          _pressController.reverse();
          widget.onTap();
        },
        onTapCancel: () => _pressController.reverse(),
        child: AnimatedScale(
          scale: _isHovered ? 1.02 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: ScaleTransition(
            scale: _pressScale,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(_isHovered ? 0.4 : 0.25),
                    blurRadius: _isHovered ? 24 : 16,
                    offset: Offset(0, _isHovered ? 10 : 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: widget.textColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(widget.icon, color: widget.textColor, size: 30),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: TextStyle(
                            color: widget.textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.subtitle,
                          style: TextStyle(
                            color: widget.textColor.withOpacity(0.7),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: widget.textColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: widget.textColor,
                      size: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}