import 'dart:html' as html;

import 'package:flutter/material.dart';

import 'data.dart';
import 'services.dart';
import 'widgets/activity_card.dart';
import 'widgets/footer.dart';
import 'widgets/guestbook_card.dart';
import 'widgets/hero_section.dart';
import 'widgets/image_card.dart';
import 'widgets/links_card.dart';
import 'widgets/profile_card.dart';
import 'widgets/sakana_widget.dart';
import 'widgets/stats_card.dart';
import 'widgets/top_info_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TimeService _time = TimeService()..start();
  final WeatherService _weather = WeatherService();
  final ImageService _image = ImageService();
  final HitokotoService _hitokoto = HitokotoService();

  final UserInfo _userInfo = UserInfo.defaultData();
  final StatsData _stats = StatsData.defaultData();
  final List<LinkItem> _links = LinkItem.defaultLinks;
  final List<ActivityItem> _activities = ActivityItem.defaultActivities;

  @override
  void initState() {
    super.initState();
    for (final service in [_time, _weather, _image, _hitokoto]) {
      service.addListener(_onServiceChanged);
    }
    _image.loadImage();
    _weather.loadWeather();
    _hitokoto.load();
    html.document.body?.classes.add('flutter-loaded');
  }

  void _onServiceChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _time.dispose();
    _weather.dispose();
    _image.dispose();
    _hitokoto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF2F6),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 60),
                  child: Column(
                    children: [
                      TopInfoBar(
                        greeting: _time.getGreeting(),
                        time: _time.formatTime(),
                        date: _time.formatDate(),
                        weatherText: _weather.displayText,
                        weatherIcon: _weather.weatherIcon,
                      ),
                      const SizedBox(height: 32),
                      HeroSection(hitokoto: _hitokoto.text),
                      const SizedBox(height: 48),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth > 1024) {
                            return _buildDesktopLayout();
                          }
                          return _buildMobileLayout();
                        },
                      ),
                      const SizedBox(height: 40),
                      ActivityCard(activities: _activities),
                      const SizedBox(height: 24),
                      const GuestbookCard(),
                      const Footer(),
                      const SizedBox(height: 60),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SakanaWidgetContainer(),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Column(
              children: [
                Expanded(
                  flex: 3,
                  child: ImageCard(
                    imageUrl: _image.imageUrl,
                    onRefresh: _image.loadImage,
                  ),
                ),
                const SizedBox(height: 24),
                LinksCard(links: _links),
              ],
            ),
          ),
          const SizedBox(width: 30),
          SizedBox(
            width: 380,
            child: Column(
              children: [
                Expanded(
                  flex: 3,
                  child: ProfileCard(userInfo: _userInfo),
                ),
                const SizedBox(height: 24),
                StatsCard(stats: _stats),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        ImageCard(imageUrl: _image.imageUrl, onRefresh: _image.loadImage),
        const SizedBox(height: 24),
        ProfileCard(userInfo: _userInfo),
        const SizedBox(height: 24),
        LinksCard(links: _links),
        const SizedBox(height: 24),
        StatsCard(stats: _stats),
      ],
    );
  }
}
