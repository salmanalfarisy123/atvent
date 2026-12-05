import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_colors.dart';
import '../models/event_data.dart';
import '../services/app_repository.dart';
import '../widgets/event_card.dart';
import '../widgets/event_poster_image.dart';
import '../widgets/navbar.dart';
import 'auth_page.dart';
import 'event_detail_page.dart';
import 'profile_page.dart';
import 'user_dashboard_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey _eventsSectionKey = GlobalKey();
  final PageController _highlightController = PageController();

  Timer? _autoSlideTimer;
  int _highlightIndex = 0;
  int _highlightCount = 0;

  String selectedCategory = 'Semua';
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted ||
          !_highlightController.hasClients ||
          _highlightCount <= 1) {
        return;
      }
      final next = (_highlightIndex + 1) % _highlightCount;
      _highlightController.animateToPage(
        next,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _highlightController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _scrollToEvents() {
    final targetContext = _eventsSectionKey.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _openAuth() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AuthPage(),
      ),
    );
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: borderColor),
        ),
        title: const Text(
          'Keluar dari akun?',
          style: TextStyle(color: ivoryColor, fontWeight: FontWeight.w600),
        ),
        content: const Text(
          'Kamu tetap bisa menjelajahi event, dan masuk kembali kapan saja untuk melihat tiketmu.',
          style: TextStyle(color: mutedTextColor, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      if (Supabase.instance.client.auth.currentSession != null) {
        await Supabase.instance.client.auth.signOut();
      }
      AppRepository.instance.resetSession();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Berhasil keluar dari akun.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout gagal: $e')),
      );
    }
  }

  List<EventData> _filterEvents(List<EventData> source) {
    final query = searchQuery.trim().toLowerCase();
    return source.where((event) {
      final matchesCategory =
          selectedCategory == 'Semua' || event.category == selectedCategory;

      final matchesSearch =
          query.isEmpty ||
          event.title.toLowerCase().contains(query) ||
          event.category.toLowerCase().contains(query) ||
          event.location.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _openEventDetail(EventData event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EventDetailPage(event: event),
      ),
    );
  }

  void _goToHighlightSlide(int index) {
    if (!_highlightController.hasClients) return;
    _startAutoSlide();
    _highlightController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isCompact = width < 760;
    final repo = AppRepository.instance;

    return AnimatedBuilder(
      animation: repo,
      builder: (context, _) {
        final isAuthenticated =
            Supabase.instance.client.auth.currentSession != null ||
            repo.demoRoleOverride != null;
        final availableEvents = repo.publishedEvents;
        final highlightEvents = availableEvents.take(3).toList();
        _highlightCount = highlightEvents.length;
        if (_highlightIndex >= _highlightCount && _highlightCount > 0) {
          _highlightIndex = 0;
        }
        final filtered = _filterEvents(availableEvents);

        return Scaffold(
          backgroundColor: backgroundColor,
          body: Column(
            children: [
              AtventNavbar(
                isCompact: isCompact,
                isAuthenticated: isAuthenticated,
                onExploreTap: _scrollToEvents,
                onDashboardTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const UserDashboardPage(),
                    ),
                  );
                },
                onProfileTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfilePage(),
                    ),
                  );
                },
                onAuthTap: _openAuth,
                onLogoutTap: _logout,
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      if (highlightEvents.isNotEmpty)
                        _buildHighlightCarousel(isCompact, highlightEvents),
                      _buildCatalogSection(width, isCompact, filtered),
                      _buildFooter(isCompact),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHighlightCarousel(
    bool isCompact,
    List<EventData> highlightEvents,
  ) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isCompact ? 16 : 32,
            isCompact ? 18 : 28,
            isCompact ? 16 : 32,
            8,
          ),
          child: Column(
            children: [
              Container(
                height: isCompact ? 275 : 320,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    ScrollConfiguration(
                      behavior: const MaterialScrollBehavior().copyWith(
                        dragDevices: {
                          PointerDeviceKind.touch,
                          PointerDeviceKind.mouse,
                          PointerDeviceKind.trackpad,
                        },
                      ),
                      child: PageView.builder(
                        controller: _highlightController,
                        itemCount: highlightEvents.length,
                        onPageChanged: (index) {
                          setState(() => _highlightIndex = index);
                          _startAutoSlide();
                        },
                        itemBuilder: (context, index) {
                          final item = highlightEvents[index];
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              EventPosterImage(event: item),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      backgroundColor.withValues(alpha: 0.94),
                                      backgroundColor.withValues(alpha: 0.74),
                                      backgroundColor.withValues(alpha: 0.35),
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isCompact ? 20 : 56,
                                  vertical: isCompact ? 20 : 34,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            goldColor.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color:
                                              goldColor.withValues(alpha: 0.45),
                                        ),
                                      ),
                                      child: Text(
                                        'HIGHLIGHT • ${item.category.toUpperCase()} • ${item.date.toUpperCase()}',
                                        style: const TextStyle(
                                          color: goldColor,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    ConstrainedBox(
                                      constraints:
                                          const BoxConstraints(maxWidth: 540),
                                      child: Text(
                                        item.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: ivoryColor,
                                          fontSize: isCompact ? 25 : 36,
                                          fontWeight: FontWeight.w700,
                                          height: 1.15,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${item.location} • Mulai ${item.displayPrice}',
                                      style: const TextStyle(
                                        color: mutedTextColor,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    Wrap(
                                      spacing: 12,
                                      runSpacing: 10,
                                      children: [
                                        ElevatedButton(
                                          onPressed: () =>
                                              _openEventDetail(item),
                                          child: const Text('Beli Tiket'),
                                        ),
                                        OutlinedButton(
                                          onPressed: _scrollToEvents,
                                          style: OutlinedButton.styleFrom(
                                            backgroundColor: backgroundColor
                                                .withValues(alpha: 0.55),
                                            side: const BorderSide(
                                              color: borderColor,
                                            ),
                                          ),
                                          child: const Text('Lihat Semua Event'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    if (!isCompact && highlightEvents.length > 1) ...[
                      Positioned(
                        left: 12,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: _carouselArrowButton(
                            icon: Icons.chevron_left,
                            onTap: () {
                              final prev =
                                  (_highlightIndex - 1 + highlightEvents.length) %
                                  highlightEvents.length;
                              _goToHighlightSlide(prev);
                            },
                          ),
                        ),
                      ),
                      Positioned(
                        right: 12,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: _carouselArrowButton(
                            icon: Icons.chevron_right,
                            onTap: () {
                              final next =
                                  (_highlightIndex + 1) % highlightEvents.length;
                              _goToHighlightSlide(next);
                            },
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (highlightEvents.length > 1) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(highlightEvents.length, (index) {
                    final active = index == _highlightIndex;
                    return GestureDetector(
                      onTap: () => _goToHighlightSlide(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? goldColor : borderColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _carouselArrowButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: backgroundColor.withValues(alpha: 0.65),
      shape: const CircleBorder(side: BorderSide(color: borderColor)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, color: ivoryColor, size: 22),
        ),
      ),
    );
  }

  Widget _buildCatalogSection(
    double width,
    bool isCompact,
    List<EventData> list,
  ) {
    final columns = width >= 1060
        ? 3
        : width >= 680
            ? 2
            : 1;

    return Container(
      key: _eventsSectionKey,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              isCompact ? 16 : 32,
              20,
              isCompact ? 16 : 32,
              56,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Jadwal Event',
                            style: TextStyle(
                              color: ivoryColor,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Pilih acara sesuai minat dan pesan tiket langsung.',
                            style: TextStyle(
                              color: mutedTextColor,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${list.length} acara',
                      style: const TextStyle(
                        color: goldColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() => searchQuery = value);
                  },
                  style: const TextStyle(color: ivoryColor),
                  decoration: InputDecoration(
                    hintText: 'Cari nama acara, kategori, atau lokasi...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: goldColor,
                      size: 20,
                    ),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => searchQuery = '');
                            },
                            icon: const Icon(
                              Icons.close,
                              color: mutedTextColor,
                              size: 18,
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((category) {
                      final selected = selectedCategory == category;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: selected,
                          showCheckmark: false,
                          onSelected: (_) {
                            setState(() => selectedCategory = category);
                          },
                          selectedColor: goldColor,
                          backgroundColor: surfaceColor,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                              color: selected ? goldColor : borderColor,
                            ),
                          ),
                          labelStyle: TextStyle(
                            color: selected ? backgroundColor : mutedTextColor,
                            fontSize: 13,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 22),
                if (list.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 48,
                    ),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.search_off_outlined,
                          color: mutedTextColor,
                          size: 36,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Tidak ada event yang cocok',
                          style: TextStyle(
                            color: ivoryColor,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Coba ubah kata kunci atau pilih kategori lain.',
                          style: TextStyle(
                            color: mutedTextColor,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              selectedCategory = 'Semua';
                              searchQuery = '';
                            });
                          },
                          child: const Text('Reset Filter'),
                        ),
                      ],
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: list.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      mainAxisExtent: 325,
                    ),
                    itemBuilder: (context, index) {
                      final event = list[index];
                      return EventCard(
                        event: event,
                        onTap: () => _openEventDetail(event),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(bool isCompact) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: surfaceColor,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 16 : 32,
              vertical: 28,
            ),
            child: isCompact
                ? const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ATVENT',
                        style: TextStyle(
                          color: goldColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2.5,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Platform pemesanan tiket event.',
                        style: TextStyle(color: mutedTextColor, fontSize: 13),
                      ),
                      SizedBox(height: 14),
                      Text(
                        '© 2026 ATVENT',
                        style: TextStyle(color: subtleTextColor, fontSize: 12),
                      ),
                    ],
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            'ATVENT',
                            style: TextStyle(
                              color: goldColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.5,
                            ),
                          ),
                          SizedBox(width: 14),
                          Text(
                            'Platform pemesanan tiket event.',
                            style: TextStyle(
                              color: mutedTextColor,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '© 2026 ATVENT',
                        style: TextStyle(color: subtleTextColor, fontSize: 12),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
