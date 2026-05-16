import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../api_service.dart';

class DocumentDetailScreen extends StatefulWidget {
  final int resourceId;
  final Color themeColor;

  const DocumentDetailScreen({
    super.key,
    required this.resourceId,
    required this.themeColor,
  });

  @override
  State<DocumentDetailScreen> createState() => _DocumentDetailScreenState();
}

class _DocumentDetailScreenState extends State<DocumentDetailScreen>
    with TickerProviderStateMixin {
  late Future<Map<String, dynamic>> _resource;
  late AnimationController _contentController;
  late AnimationController _scoreController;
  late Animation<double> _contentFade;
  late Animation<Offset> _contentSlide;
  late Animation<double> _scoreAnim;

  int _displayScore = 0;

  @override
  void initState() {
    super.initState();
    _resource = ApiService.getResourceById(widget.resourceId);

    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scoreController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _contentFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOut),
    );
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOutCubic),
    );

    _scoreAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _scoreController, curve: Curves.easeOutCubic),
    );

    _scoreController.addListener(() {
      _resource.then((r) {
        final target = r['popularity_score'] as int? ?? 0;
        setState(() {
          _displayScore = (_scoreAnim.value * target).round();
        });
      });
    });

    _resource.then((_) {
      if (mounted) {
        _contentController.forward();
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) _scoreController.forward();
        });
      }
    });
  }

  @override
  void dispose() {
    _contentController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open: $url'),
            backgroundColor: widget.themeColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A120B),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _resource,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoading();
          }
          if (snapshot.hasError) {
            return _buildError(snapshot.error.toString());
          }
          final r = snapshot.data!;
          return CustomScrollView(
            slivers: [
              // Sliver app bar with image
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: widget.themeColor,
                leading: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: false,
                  titlePadding: const EdgeInsets.only(left: 60, bottom: 16),
                  title: Text(
                    r['title'] ?? '',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  background: r['image_url'] != null
                      ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        r['image_url'],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFF2C1609),
                          child: const Icon(Icons.image_not_supported,
                              color: Colors.white24, size: 60),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              const Color(0xFF1A120B).withOpacity(0.9),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                      : Container(color: const Color(0xFF2C1609)),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _contentFade,
                  child: SlideTransition(
                    position: _contentSlide,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Chips
                          Row(
                            children: [
                              _chip(
                                (r['category'] ?? '')
                                    .toString()
                                    .replaceAll('_', ' '),
                                widget.themeColor,
                              ),
                              const SizedBox(width: 8),
                              _chip(
                                r['difficulty'] ?? 'intermediate',
                                const Color(0xFFFCB201),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Popularity score animated counter
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2C1609), // Card Background
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.05),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 15,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: widget.themeColor.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.bolt_rounded,
                                      color: widget.themeColor, size: 30),
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '$_displayScore%',
                                      style: TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        color: widget.themeColor,
                                      ),
                                    ),
                                    Text(
                                      'INDUSTRY IMPACT • ${(r['popularity_level'] ?? '').toString().toUpperCase()}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.white.withOpacity(0.5),
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Worth section
                          if (r['worth'] != null) ...[
                            _sectionTitle('Why This Skill Matters'),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: const Color(0xFF483C27).withOpacity(0.3),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: Colors.white.withOpacity(0.05)),
                              ),
                              child: Text(
                                r['worth'],
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.white.withOpacity(0.85),
                                  height: 1.6,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],

                          // Detailed content
                          _sectionTitle('Full Explanation'),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF483C27).withOpacity(0.3),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.05)),
                            ),
                            child: Text(
                              r['detailed_content'] ?? '',
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.white.withOpacity(0.85),
                                height: 1.7,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Download buttons
                          _sectionTitle('Resources'),
                          const SizedBox(height: 12),

                          if (r['image_url'] != null)
                            _ActionButton(
                              label: 'View Image',
                              icon: Icons.image_rounded,
                              color: const Color(0xFF5C6B3A),
                              onTap: () => _launchUrl(r['image_url']),
                            ),
                          if (r['pdf_url'] != null)
                            _ActionButton(
                              label: 'Download PDF',
                              icon: Icons.picture_as_pdf_rounded,
                              color: const Color(0xFFB04A2F),
                              onTap: () => _launchUrl(r['pdf_url']),
                            ),
                          if (r['word_url'] != null)
                            _ActionButton(
                              label: 'Download Word Document',
                              icon: Icons.description_rounded,
                              color: const Color(0xFF1A5276),
                              onTap: () => _launchUrl(r['word_url']),
                            ),
                          if (r['documentation_url'] != null)
                            _ActionButton(
                              label: 'Official Documentation',
                              icon: Icons.open_in_new_rounded,
                              color: widget.themeColor,
                              onTap: () => _launchUrl(r['documentation_url']),
                            ),

                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: const Color(0xFFFCB201).withOpacity(0.9),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _chip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Scaffold(
      backgroundColor: const Color(0xFF1A120B),
      body: Center(
        child: CircularProgressIndicator(color: widget.themeColor),
      ),
    );
  }

  Widget _buildError(String error) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A120B),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded,
                size: 60, color: widget.themeColor),
            const SizedBox(height: 16),
            const Text('Failed to load',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                  backgroundColor: widget.themeColor,
                  foregroundColor: Colors.white),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _bounceAnim = Tween<double>(begin: 1.0, end: 0.93).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTapDown: (_) => _bounceController.forward(),
        onTapUp: (_) {
          _bounceController.reverse();
          HapticFeedback.lightImpact();
          widget.onTap();
        },
        onTapCancel: () => _bounceController.reverse(),
        child: ScaleTransition(
          scale: _bounceAnim,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(widget.icon, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Text(
                  widget.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.download_rounded,
                    color: Colors.white70, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}