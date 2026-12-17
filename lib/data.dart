import 'package:flutter/material.dart';

class UserInfo {
  final String qqNumber;
  final String nickname;
  final String signature;
  final String bio;
  final String avatarUrl;

  const UserInfo({
    required this.qqNumber,
    required this.nickname,
    required this.signature,
    required this.bio,
    required this.avatarUrl,
  });

  factory UserInfo.defaultData() {
    return const UserInfo(
      qqNumber: '3199169587',
      nickname: '殷灵涵 Luminous',
      signature: '小小世界 开心至上',
      bio: '社畜大学生一只，爱音乐，爱二次元',
      avatarUrl: '',
    );
  }

  String get avatarUrlWithFallback =>
      avatarUrl.isNotEmpty
          ? avatarUrl
          : 'http://q.qlogo.cn/headimg_dl?dst_uin=$qqNumber&spec=640&img_type=jpg';
}

class StatsData {
  final String runDays;
  final String activityCount;

  const StatsData({
    required this.runDays,
    required this.activityCount,
  });

  factory StatsData.defaultData() {
    final startDate = DateTime(2026, 4, 10);
    final days = DateTime.now().difference(startDate).inDays;
    const activityCount = 2; // 神都回响进省赛啦 + 回声匣子企划
    return StatsData(
      runDays: days.toString(),
      activityCount: activityCount.toString(),
    );
  }
}

class LinkItem {
  final String name;
  final String url;
  final ImageProvider iconImage;

  const LinkItem({
    required this.name,
    required this.url,
    required this.iconImage,
  });

  static final List<LinkItem> defaultLinks = [
    LinkItem(
      name: 'B站',
      url: 'https://space.bilibili.com/452556592?spm_id_from=333.1007.0.0',
      iconImage: const AssetImage('assets/icons/bilibili_icon.png'),
    ),
    LinkItem(
      name: 'GitHub',
      url: 'https://github.com/MusicLuminous',
      iconImage: const AssetImage('assets/icons/github_icon.webp'),
    ),
    LinkItem(
      name: '网易云音乐',
      url: 'https://music.163.com/#/artist?id=35233383',
      iconImage: const AssetImage('assets/icons/netease_music.png'),
    ),
    LinkItem(
      name: '邮箱',
      url: 'mailto:music-luminous@outlook.com',
      iconImage: const AssetImage('assets/icons/outlook_icon.png'),
    ),
  ];
}

class ActivityItem {
  final String text;
  final String time;

  const ActivityItem({
    required this.text,
    required this.time,
  });

  static const List<ActivityItem> defaultActivities = [
    ActivityItem(text: '神都回响进省赛啦！', time: '2026 年 4 月 8 日'),
    ActivityItem(text: '「回声匣子」录音棚企划准备中。。。。', time: '2026 年 4 月 1 日'),
  ];
}
