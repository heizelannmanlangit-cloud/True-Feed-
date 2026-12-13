// The bottom bar and its screens.

import 'package:flutter/material.dart';

import '../viewmodels/feed_view_model.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'report_screen.dart';
import 'review_screen.dart';
import 'search_screen.dart';

class MainNavigation extends StatefulWidget {
  final String userId;
  final String userEmail;
  final String userName;
  final bool isReviewer; 
  final VoidCallback onLogout;

  const MainNavigation({
    super.key,
    required this.userId,
    required this.userEmail,
    required this.userName,
    required this.isReviewer,
    required this.onLogout,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;

  late final FeedViewModel feedViewModel;

  @override
  void initState() {
    super.initState();
    feedViewModel = FeedViewModel(
      userId: widget.userId,
      userEmail: widget.userEmail,
      isReviewer: widget.isReviewer,
    );
    feedViewModel.loadSavedData();
  }

  @override
  void dispose() {
    feedViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(viewModel: feedViewModel),
      SearchScreen(viewModel: feedViewModel),
      ReportScreen(feedViewModel: feedViewModel),
      if (widget.isReviewer) ReviewScreen(viewModel: feedViewModel),
      ProfileScreen(
        viewModel: feedViewModel,
        userName: widget.userName,
        userEmail: widget.userEmail,
        isReviewer: widget.isReviewer,
        onLogout: widget.onLogout,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: screens),
      // Black line above the bottom nav (wireframe style)
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: Color(0xFF1A1A1A), width: 1.5),
          ),
        ),
        child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home'),
          const NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          const NavigationDestination(
              icon: Icon(Icons.flag_outlined),
              selectedIcon: Icon(Icons.flag),
              label: 'Report'),
          if (widget.isReviewer)
            const NavigationDestination(
                icon: Icon(Icons.fact_check_outlined),
                selectedIcon: Icon(Icons.fact_check),
                label: 'Reviews'),
          const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile'),
        ],
        ),
      ),
      );
  }
}
