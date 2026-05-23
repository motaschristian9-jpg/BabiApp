import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'core/theme.dart';
import 'data/app_state.dart';
import 'presentation/feed_tab.dart';
import 'presentation/gallery_tab.dart';
import 'presentation/chat_tab.dart';
import 'presentation/status_tab.dart';
import 'presentation/login_page.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: true, // DevicePreview active for pixel-perfect emulator skin testing
      builder: (context) => const BabiApp(),
    ),
  );
}

class BabiApp extends StatelessWidget {
  const BabiApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AppState globalState = AppState();

    return CouplesStateProvider(
      state: globalState,
      child: MaterialApp(
        title: 'BabiApp',
        debugShowCheckedModeBanner: false,
        locale: DevicePreview.locale(context),
        builder: DevicePreview.appBuilder,
        theme: AppTheme.lightTheme, // Playful Bento Light Theme is active!
        home: _AuthGate(state: globalState),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  final AppState state;
  const _AuthGate({required this.state});

  @override
  Widget build(BuildContext context) {
    // Rebuild whenever AppState notifies
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        if (!state.isLoggedIn) {
          return const LoginPage();
        }
        return const CoupleAppShell();
      },
    );
  }
}

class CoupleAppShell extends StatefulWidget {
  const CoupleAppShell({Key? key}) : super(key: key);

  @override
  State<CoupleAppShell> createState() => _CoupleAppShellState();
}

class _CoupleAppShellState extends State<CoupleAppShell> with SingleTickerProviderStateMixin {
  int _currentTab = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentTab);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = CouplesStateProvider.of(context);

    // Dynamic swipeable tab modules
    final List<Widget> tabs = [
      const FeedTab(),
      const GalleryTab(),
      ChatTab(onBack: () {
        _pageController.jumpToPage(0); // Clean jump back to Feed
      }),
      const StatusTab(),
    ];

    return Scaffold(
      body: Stack(
        children: [
          // Marshmallow Cream gradient backdrop
          Container(
            decoration: const BoxDecoration(
              gradient: AppTheme.creamGradient,
            ),
          ),
          
          // Swipeable PageView with clamped swipe kinetics
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentTab = index;
              });
            },
            physics: const ClampingScrollPhysics(),
            children: tabs,
          ),
        ],
      ),
      bottomNavigationBar: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: _currentTab == 2 ? 0.0 : (60.0 + MediaQuery.of(context).padding.bottom),
        curve: Curves.easeInOut,
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(), // Prevents vertical flex overflow during transition
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: _currentTab == 2 ? 0.0 : 1.0,
            child: Container(
              height: 60.0 + MediaQuery.of(context).padding.bottom,
              decoration: const BoxDecoration(
                color: AppTheme.surface,
                border: Border(
                  top: BorderSide(color: AppTheme.border, width: 2.0),
                ),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavIcon(0, Icons.home_outlined, Icons.home_rounded, state),
                  _buildNavIcon(1, Icons.photo_library_outlined, Icons.photo_library_rounded, state),
                  _buildNavIcon(2, Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, state),
                  _buildNavIcon(3, Icons.favorite_border_rounded, Icons.favorite_rounded, state),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavIcon(int tabIndex, IconData outlineIcon, IconData filledIcon, AppState state) {
    final isSelected = _currentTab == tabIndex;

    // Instagram-style custom profile avatar indicator
    if (tabIndex == 3) {
      return GestureDetector(
        onTap: () {
          _pageController.jumpToPage(tabIndex);
        },
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? AppTheme.primary : Colors.transparent,
              width: 2.5,
            ),
          ),
          child: CircleAvatar(
            radius: 12,
            backgroundImage: NetworkImage(state.currentUserAvatar),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        _pageController.jumpToPage(tabIndex);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        color: Colors.transparent, // increases tap hit bounds
        child: Icon(
          isSelected ? filledIcon : outlineIcon,
          color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
          size: 26,
        ),
      ),
    );
  }
}
