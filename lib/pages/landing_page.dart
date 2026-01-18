import 'package:flutter/material.dart';
import '../config/theme.dart';
import 'login_page.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _pulseController;
  late AnimationController _badgeController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _badgeFadeAnimation;
  late Animation<Offset> _badgeSlideAnimation;
  late Animation<double> _badgeScaleAnimation;
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();

    // Fade-in animation
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    // Slide-in animation
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    // Pulse animation for icon
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Badge animation controller
    _badgeController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _badgeFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _badgeController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );
    _badgeSlideAnimation =
        Tween<Offset>(begin: const Offset(0, -0.5), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _badgeController,
            curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic),
          ),
        );
    _badgeScaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _badgeController,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    // Start animations
    _fadeController.forward();
    _slideController.forward();
    // Start badge animation with a slight delay
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _badgeController.forward();
      }
    });

    // Scroll listener
    _scrollController.addListener(() {
      if (_scrollController.offset > 50 && !_isScrolled) {
        setState(() => _isScrolled = true);
      } else if (_scrollController.offset <= 50 && _isScrolled) {
        setState(() => _isScrolled = false);
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _pulseController.dispose();
    _badgeController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Main Content
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                const SizedBox(height: 50), // Space for fixed navbar
                // Hero Section
                _buildHeroSection(context),

                // Stats Section
                _buildStatsSection(context),

                // Features Section
                _buildFeaturesSection(context),

                // How It Works Section
                _buildHowItWorksSection(context),

                // Call to Action Section
                _buildCTASection(context),

                // Footer
                _buildFooter(context),
              ],
            ),
          ),

          // Fixed Header/Navigation Bar
          _buildHeader(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 48,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(_isScrolled ? 0.95 : 1.0),
        boxShadow: _isScrolled
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ]
            : [],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo
          Row(
            children: [
              Image.asset(
                'assets/images/logoes.png',
                height: 40,
                width: 40,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 12),
              Image.asset(
                'assets/images/textlogo.png',
                height: 28,
                fit: BoxFit.contain,
              ),
            ],
          ),

          // Navigation Buttons - Only show on desktop
          if (!isMobile)
            Row(
              children: [
                _NavLink(text: 'Features', onTap: () {}),
                const SizedBox(width: 32),
                _NavLink(text: 'How It Works', onTap: () {}),
                const SizedBox(width: 32),
                _NavLink(text: 'About', onTap: () {}),
                const SizedBox(width: 32),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF4b5563),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                    ),
                  ),
                  child: const Text('Login'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Get Started',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),

          // Mobile menu icon
          if (isMobile)
            IconButton(
              icon: const Icon(Icons.menu, color: Color(0xFF1f2937)),
              onPressed: () {},
            ),
        ],
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Container(
      constraints: const BoxConstraints(minHeight: 700),
      padding: EdgeInsets.fromLTRB(
        isMobile ? 20 : 64,
        isMobile ? 10 : 10,
        isMobile ? 20 : 48,
        isMobile ? 60 : 100,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withOpacity(0.05),
            const Color(0xFF4CAF50).withOpacity(0.02),
          ],
        ),
      ),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Badge
                    Transform.translate(
                      offset: const Offset(0, -35),
                      child: FadeTransition(
                        opacity: _badgeFadeAnimation,
                        child: SlideTransition(
                          position: _badgeSlideAnimation,
                          child: ScaleTransition(
                            scale: _badgeScaleAnimation,
                            child: _AnimatedBadge(
                              icon: Icons.bolt,
                              text: 'Welcome to the Future',
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Title
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: const Text(
                        'Power Your Journey',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1f2937),
                          height: 1.1,
                          fontFamily: 'Groote',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Description
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: const Text(
                        'Fast, reliable EV charging stations for the future of sustainable transportation',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          color: Color(0xFF4b5563),
                          height: 1.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // CTA Buttons
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      alignment: WrapAlignment.center,
                      children: [
                        _GradientButton(
                          text: 'Get Started',
                          icon: Icons.arrow_forward,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginPage(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 48),

                    // Stats
                    Wrap(
                      spacing: 40,
                      runSpacing: 24,
                      alignment: WrapAlignment.center,
                      children: const [
                        _StatDisplay(number: '1,250+', label: 'Stations'),
                        _StatDisplay(number: '150+', label: 'Cities'),
                        _StatDisplay(number: '50K+', label: 'Users'),
                      ],
                    ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Left Side - Text Content
                    Expanded(
                      flex: 1,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Badge
                            Transform.translate(
                              offset: const Offset(0, -35),
                              child: FadeTransition(
                                opacity: _badgeFadeAnimation,
                                child: SlideTransition(
                                  position: _badgeSlideAnimation,
                                  child: ScaleTransition(
                                    scale: _badgeScaleAnimation,
                                    child: _AnimatedBadge(
                                      icon: Icons.bolt,
                                      text: 'Welcome to the Future',
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Title with gradient
                            Padding(
                              padding: const EdgeInsets.only(top: 0, bottom: 8),
                              child: RichText(
                                text: const TextSpan(
                                  style: TextStyle(
                                    fontSize: 56,
                                    fontWeight: FontWeight.w800,
                                    height: 1.1,
                                    fontFamily: 'Groote',
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Power\nYour\n',
                                      style: TextStyle(
                                        color: Color(0xFF1f2937),
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'Journey',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Description
                            Padding(
                              padding: const EdgeInsets.only(right: 40),
                              child: const Text(
                                'Fast, reliable EV charging stations for the future of sustainable transportation',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Color(0xFF4b5563),
                                  height: 1.8,
                                ),
                              ),
                            ),
                            const SizedBox(height: 40),

                            // CTA Buttons
                            Row(
                              children: [
                                _GradientButton(
                                  text: 'Get Started',
                                  icon: Icons.arrow_forward,
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const LoginPage(),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(width: 24),
                                TextButton.icon(
                                  onPressed: () {},
                                  icon: const Icon(Icons.play_circle_outline),
                                  label: const Text('Watch Demo'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.textPrimary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 16,
                                    ),
                                    textStyle: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 48),

                            // Stats
                            const Row(
                              children: [
                                _StatDisplay(
                                  number: '1,250+',
                                  label: 'Stations',
                                ),
                                SizedBox(width: 48),
                                _StatDisplay(number: '150+', label: 'Cities'),
                                SizedBox(width: 48),
                                _StatDisplay(number: '50K+', label: 'Users'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 80),

                    // Right Side - Phone Mockup
                    Expanded(
                      flex: 1,
                      child: Center(
                        child: SizedBox(
                          width: 500,
                          height: 700,
                          child: _PhoneMockup(pulseAnimation: _pulseAnimation),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context) {
    // Stats are now integrated in hero section
    return const SizedBox.shrink();
  }

  Widget _buildFeaturesSection(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 48,
        vertical: isMobile ? 60 : 96,
      ),
      color: const Color(0xFFF9FAFB),
      child: Column(
        children: [
          // Section Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Text(
              'FEATURES',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Why Choose Electrospot?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isMobile ? 32 : 40,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Everything you need for a seamless EV charging experience',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: Color(0xFF4b5563)),
          ),
          SizedBox(height: isMobile ? 40 : 64),

          // Features Grid
          LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount;
              double aspectRatio;
              
              if (constraints.maxWidth > 900) {
                crossAxisCount = 3;
                aspectRatio = 2.5;
              } else if (constraints.maxWidth > 600) {
                crossAxisCount = 2;
                aspectRatio = 2.0;
              } else {
                crossAxisCount = 1;
                aspectRatio = 3.5; // Wide banner style for mobile single column
              }

              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: aspectRatio,
                children: [
                  _ScrollAnimatedFeatureCard(
                    index: 0,
                    icon: Icons.search,
                    title: 'Easy Discovery',
                    description:
                        'Find charging stations near you with our intuitive search',
                    stat: '1,250+',
                    statLabel: 'Stations',
                    detail: 'Advanced filtering',
                  ),
                  _ScrollAnimatedFeatureCard(
                    index: 1,
                    icon: Icons.bolt,
                    title: 'Fast Charging',
                    description:
                        'Quick charge your vehicle with our high-speed charging network',
                    stat: '50kW',
                    statLabel: 'Max Speed',
                    detail: '30 min full charge',
                  ),
                  _ScrollAnimatedFeatureCard(
                    index: 2,
                    icon: Icons.location_on,
                    title: 'Real-time Availability',
                    description:
                        'Check live station availability and avoid waiting in queues',
                    stat: '24/7',
                    statLabel: 'Live Updates',
                    detail: 'Instant notifications',
                  ),
                  _ScrollAnimatedFeatureCard(
                    index: 3,
                    icon: Icons.payment,
                    title: 'Secure Payments',
                    description:
                        'Safe and secure payment options for hassle-free transactions',
                    stat: '5+',
                    statLabel: 'Methods',
                    detail: 'QR, UPI, Cards',
                  ),
                  _ScrollAnimatedFeatureCard(
                    index: 4,
                    icon: Icons.notifications_active,
                    title: 'Smart Notifications',
                    description:
                        'Get real-time updates about your charging session',
                    stat: 'Real-time',
                    statLabel: 'Alerts',
                    detail: 'Session tracking',
                  ),
                  _ScrollAnimatedFeatureCard(
                    index: 5,
                    icon: Icons.eco,
                    title: 'Eco-Friendly',
                    description:
                        'Contribute to a greener future with sustainable energy',
                    stat: '100%',
                    statLabel: 'Green Energy',
                    detail: 'Carbon neutral',
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHowItWorksSection(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 48,
        vertical: isMobile ? 60 : 96,
      ),
      color: Colors.white,
      child: Column(
        children: [
          // Section Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Text(
              'HOW IT WORKS',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Get Charged in 3 Simple Steps',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isMobile ? 32 : 40,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Start your journey towards sustainable transportation today',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: Color(0xFF4b5563)),
          ),
          SizedBox(height: isMobile ? 40 : 64),

          // Steps
          isMobile
              ? const Column(
                  children: [
                    _StepCard(
                      number: '1',
                      icon: Icons.location_searching,
                      title: 'Find a Station',
                      description:
                          'Use our app to locate the nearest charging station',
                    ),
                    SizedBox(height: 32),
                    _StepCard(
                      number: '2',
                      icon: Icons.ev_station,
                      title: 'Plug In & Charge',
                      description:
                          'Connect your vehicle and start charging instantly',
                    ),
                    SizedBox(height: 32),
                    _StepCard(
                      number: '3',
                      icon: Icons.payment,
                      title: 'Pay & Go',
                      description: 'Complete payment securely and hit the road',
                    ),
                  ],
                )
              : const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _StepCard(
                        number: '1',
                        icon: Icons.location_searching,
                        title: 'Find a Station',
                        description:
                            'Use our app to locate the nearest charging station',
                      ),
                    ),
                    SizedBox(width: 48),
                    Expanded(
                      child: _StepCard(
                        number: '2',
                        icon: Icons.ev_station,
                        title: 'Plug In & Charge',
                        description:
                            'Connect your vehicle and start charging instantly',
                      ),
                    ),
                    SizedBox(width: 48),
                    Expanded(
                      child: _StepCard(
                        number: '3',
                        icon: Icons.payment,
                        title: 'Pay & Go',
                        description:
                            'Complete payment securely and hit the road',
                      ),
                    ),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildCTASection(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 48,
        vertical: isMobile ? 60 : 80,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: Column(
        children: [
          Text(
            'Ready to Start Charging?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isMobile ? 32 : 40,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          SizedBox(height: isMobile ? 16 : 24),
          const Text(
            'Join thousands of EV drivers who trust Electrospot for their charging needs',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: Colors.white, height: 1.6),
          ),
          SizedBox(height: isMobile ? 32 : 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginPage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 32 : 48,
                    vertical: isMobile ? 16 : 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 8,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Get Started Now',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 48,
        vertical: isMobile ? 40 : 64,
      ),
      color: const Color(0xFF111827),
      child: Column(
        children: [
          isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo and Description
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/logoes.png',
                          height: 40,
                          width: 40,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 12),
                        Image.asset(
                          'assets/images/textlogo.png',
                          height: 28,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Power Your Journey with sustainable EV charging solutions',
                      style: TextStyle(
                        color: Color(0xFF9CA3AF),
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Quick Links
                    const Text(
                      'Quick Links',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildFooterLink('Find Stations'),
                    _buildFooterLink('How It Works'),
                    _buildFooterLink('Features'),
                    _buildFooterLink('Support'),
                    const SizedBox(height: 32),

                    // Company
                    const Text(
                      'Company',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildFooterLink('About Us'),
                    _buildFooterLink('Contact Us'),
                    _buildFooterLink('Privacy Policy'),
                    _buildFooterLink('Terms of Service'),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo and Tagline
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Image.asset(
                                'assets/images/logoes.png',
                                height: 40,
                                width: 40,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(width: 12),
                              Image.asset(
                                'assets/images/textlogo.png',
                                height: 28,
                                fit: BoxFit.contain,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Power Your Journey with sustainable\nEV charging solutions for the future',
                            style: TextStyle(
                              color: Color(0xFF9CA3AF),
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Social Links
                          Row(
                            children: [
                              _SocialIconButton(
                                icon: Icons.facebook,
                                onPressed: () {},
                              ),
                              const SizedBox(width: 12),
                              _SocialIconButton(
                                icon: Icons.link,
                                onPressed: () {},
                              ),
                              const SizedBox(width: 12),
                              _SocialIconButton(
                                icon: Icons.email,
                                onPressed: () {},
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Quick Links
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Quick Links',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildFooterLink('Find Stations'),
                          _buildFooterLink('How It Works'),
                          _buildFooterLink('Features'),
                          _buildFooterLink('Support'),
                        ],
                      ),
                    ),

                    // Company
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Company',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildFooterLink('About Us'),
                          _buildFooterLink('Contact Us'),
                          _buildFooterLink('Privacy Policy'),
                          _buildFooterLink('Terms of Service'),
                        ],
                      ),
                    ),
                  ],
                ),
          SizedBox(height: isMobile ? 32 : 48),
          Divider(color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 24),
          Text(
            '© 2025 Electrospot. All rights reserved.',
            textAlign: TextAlign.center,
            style: TextStyle(color: const Color(0xFF9CA3AF), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterLink(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {},
        child: Text(
          text,
          style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
        ),
      ),
    );
  }
}

// ============================================================================
// HELPER WIDGETS
// ============================================================================

// Navigation Link Widget
class _NavLink extends StatefulWidget {
  final String text;
  final VoidCallback onTap;

  const _NavLink({required this.text, required this.onTap});

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.text,
              style: TextStyle(
                color: _isHovered
                    ? AppColors.primary
                    : const Color(0xFF4b5563),
                fontWeight: FontWeight.w500,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 2,
              width: _isHovered ? 40 : 0,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.all(Radius.circular(1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Gradient Button Widget
class _GradientButton extends StatefulWidget {
  final String text;
  final IconData icon;
  final VoidCallback onPressed;

  const _GradientButton({
    required this.text,
    required this.icon,
    required this.onPressed,
  });

  @override
  State<_GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<_GradientButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0, _isHovered ? -3 : 0, 0),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, Color(0xFF006400)],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: const Color(
                  0xFF228B22,
                ).withOpacity(_isHovered ? 0.4 : 0.2),
                blurRadius: _isHovered ? 20 : 10,
                offset: Offset(0, _isHovered ? 8 : 4),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: widget.onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.text,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(widget.icon, size: 20, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Stat Display Widget
class _StatDisplay extends StatelessWidget {
  final String number;
  final String label;

  const _StatDisplay({required this.number, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          number,
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
            height: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Color(0xFF6b7280)),
        ),
      ],
    );
  }
}

// Scroll Animated Feature Card Widget
class _ScrollAnimatedFeatureCard extends StatefulWidget {
  final int index;
  final IconData icon;
  final String title;
  final String description;
  final String stat;
  final String statLabel;
  final String detail;

  const _ScrollAnimatedFeatureCard({
    required this.index,
    required this.icon,
    required this.title,
    required this.description,
    required this.stat,
    required this.statLabel,
    required this.detail,
  });

  @override
  State<_ScrollAnimatedFeatureCard> createState() =>
      _ScrollAnimatedFeatureCardState();
}

class _ScrollAnimatedFeatureCardState extends State<_ScrollAnimatedFeatureCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;
  final GlobalKey _key = GlobalKey();
  bool _hasAnimated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 600 + (widget.index * 100)),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic),
          ),
        );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    // Check visibility after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkVisibility();
    });

    // Fallback: animate after delay if not triggered by scroll
    Future.delayed(Duration(milliseconds: 300 + (widget.index * 150)), () {
      if (mounted && !_hasAnimated) {
        setState(() {
          _hasAnimated = true;
        });
        _controller.forward();
      }
    });
  }

  void _checkVisibility() {
    if (_hasAnimated || !mounted) return;

    final RenderObject? renderObject = _key.currentContext?.findRenderObject();
    if (renderObject != null && renderObject is RenderBox) {
      final position = renderObject.localToGlobal(Offset.zero);
      final size = renderObject.size;
      final screenHeight = MediaQuery.of(context).size.height;

      // Check if card is visible in viewport (more lenient threshold)
      // Card is visible if any part of it is on screen
      if (position.dy < screenHeight + 200 &&
          position.dy + size.height > -200) {
        if (mounted) {
          setState(() {
            _hasAnimated = true;
          });
          _controller.forward();
        }
      }
    } else {
      // If render object not available yet, trigger animation anyway after short delay
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && !_hasAnimated) {
          setState(() {
            _hasAnimated = true;
          });
          _controller.forward();
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Re-check visibility when dependencies change
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkVisibility();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Listen to scroll changes
    if (!_hasAnimated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkVisibility();
      });
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: _FeatureCard(
            key: _key,
            icon: widget.icon,
            title: widget.title,
            description: widget.description,
            stat: widget.stat,
            statLabel: widget.statLabel,
            detail: widget.detail,
          ),
        ),
      ),
    );
  }
}

// Feature Card Widget
class _FeatureCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final String stat;
  final String statLabel;
  final String detail;

  const _FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.stat,
    required this.statLabel,
    required this.detail,
  });

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _isHovered ? -2 : 0, 0),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24), // Increased from 12 for rounded pill look
          border: Border.all(
            color: _isHovered
                ? AppColors.primary.withOpacity(0.5)
                : Colors.grey.withOpacity(0.1),
            width: _isHovered ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered
                  ? AppColors.primary.withOpacity(0.15)
                  : Colors.black.withOpacity(0.05),
              blurRadius: _isHovered ? 12 : 6,
              offset: const Offset(0, 3),
              spreadRadius: _isHovered ? 1 : 0,
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left: Icon Container
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary.withOpacity(0.2),
                    AppColors.primary.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(16), // Increased from 10
              ),
              child: Icon(
                widget.icon,
                size: 20,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            
            // Middle: Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 16, // Increased from 14
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1f2937),
                          letterSpacing: -0.2,
                        ),
                      ),
                      // Inline Stat Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          widget.stat,
                          style: const TextStyle(
                            fontSize: 12, // Increased from 10
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12, // Increased from 10
                      color: Colors.grey.shade600,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Step Card Widget
class _StepCard extends StatelessWidget {
  final String number;
  final IconData icon;
  final String title;
  final String description;

  const _StepCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 48, color: AppColors.primary),
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      number,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1f2937),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          description,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF4b5563),
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

// Social Icon Button Widget
class _SocialIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _SocialIconButton({required this.icon, required this.onPressed});

  @override
  State<_SocialIconButton> createState() => _SocialIconButtonState();
}

class _SocialIconButtonState extends State<_SocialIconButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0, _isHovered ? -3 : 0, 0),
        child: InkWell(
          onTap: widget.onPressed,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _isHovered
                  ? AppColors.primary
                  : Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(widget.icon, size: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

// Phone Mockup Widget
class _PhoneMockup extends StatefulWidget {
  final Animation<double> pulseAnimation;

  const _PhoneMockup({required this.pulseAnimation});

  @override
  State<_PhoneMockup> createState() => _PhoneMockupState();
}

class _PhoneMockupState extends State<_PhoneMockup>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -15, end: 15).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _floatAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // Floating Cards around phone
              Positioned(
                top: 20,
                left: -40,
                child: _FloatingCard(
                  icon: Icons.bolt,
                  title: 'Fast Charging',
                  value: '85%',
                  delay: 0,
                ),
              ),
              Positioned(
                top: 180,
                right: -60,
                child: _FloatingCard(
                  icon: Icons.location_on,
                  title: 'Nearby',
                  value: '12 Stations',
                  delay: 1,
                ),
              ),
              Positioned(
                bottom: 100,
                left: -30,
                child: _FloatingCard(
                  icon: Icons.eco,
                  title: 'Saved CO₂',
                  value: '120 kg',
                  delay: 2,
                ),
              ),

              // Phone Device
              Container(
                width: 280,
                height: 580,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1f2937), Color(0xFF111827)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 40,
                      offset: const Offset(0, 20),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(12),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    color: Colors.white,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: Column(
                      children: [
                        // Phone Status Bar
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                '9:41',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Row(
                                children: [
                                  Icon(
                                    Icons.signal_cellular_4_bar,
                                    size: 16,
                                    color: Colors.black,
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.wifi,
                                    size: 16,
                                    color: Colors.black,
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.battery_full,
                                    size: 16,
                                    color: Colors.black,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // App Content
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header
                                const Text(
                                  'Find Stations',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1f2937),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on,
                                      size: 14,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Near You',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),

                                // Station Cards
                                Expanded(
                                  child: ListView(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    children: const [
                                      _StationCard(
                                        name: 'Downtown Station',
                                        distance: '0.5 km',
                                        status: 'Available',
                                        isAvailable: true,
                                      ),
                                      SizedBox(height: 12),
                                      _StationCard(
                                        name: 'City Center',
                                        distance: '1.2 km',
                                        status: 'Available',
                                        isAvailable: true,
                                      ),
                                      SizedBox(height: 12),
                                      _StationCard(
                                        name: 'Mall Parking',
                                        distance: '2.0 km',
                                        status: 'Busy',
                                        isAvailable: false,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
        );
      },
    );
  }
}

// Floating Card Widget
class _FloatingCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String value;
  final int delay;

  const _FloatingCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.delay,
  });

  @override
  State<_FloatingCard> createState() => _FloatingCardState();
}

class _FloatingCardState extends State<_FloatingCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    // Add delay before starting animation
    Future.delayed(Duration(milliseconds: widget.delay * 300), () {
      if (mounted) {
        _controller.repeat(reverse: true);
      }
    });

    _floatAnimation = Tween<double>(
      begin: -10,
      end: 10,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _fadeAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.icon,
                      color: AppColors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.value,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1f2937),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// Station Card Widget (for phone mockup)
class _StationCard extends StatelessWidget {
  final String name;
  final String distance;
  final String status;
  final bool isAvailable;

  const _StationCard({
    required this.name,
    required this.distance,
    required this.status,
    required this.isAvailable,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  distance,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isAvailable
                  ? AppColors.primary.withOpacity(0.1)
                  : Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isAvailable ? AppColors.primary : Colors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Animated Badge Widget with hover effects
class _AnimatedBadge extends StatefulWidget {
  final IconData icon;
  final String text;

  const _AnimatedBadge({required this.icon, required this.text});

  @override
  State<_AnimatedBadge> createState() => _AnimatedBadgeState();
}

class _AnimatedBadgeState extends State<_AnimatedBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _hoverScaleAnimation;
  late Animation<double> _iconRotationAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _hoverScaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );
    _iconRotationAnimation = Tween<double>(begin: 0.0, end: 0.2).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  void _handleHover(bool isHovered) {
    setState(() => _isHovered = isHovered);
    if (isHovered) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _handleHover(true),
      onExit: (_) => _handleHover(false),
      cursor: SystemMouseCursors.click,
      child: AnimatedBuilder(
        animation: _hoverController,
        builder: (context, child) {
          return Transform.scale(
            scale: _hoverScaleAnimation.value,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _isHovered
                    ? AppColors.primary.withOpacity(0.15)
                    : AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(50),
                boxShadow: _isHovered
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 12,
                          spreadRadius: 0,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.rotate(
                    angle: _iconRotationAnimation.value,
                    child: Icon(
                      widget.icon,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.text,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
