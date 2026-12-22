import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiClient.instance.data('home');
  }

  void _reload() {
    setState(() {
      _future = ApiClient.instance.data('home');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ملحقة المدرسة العليا للأساتذة'),
        actions: <Widget>[
          IconButton(
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => _reload(),
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (BuildContext context, AsyncSnapshot<Map<String, dynamic>> snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const _HomeSkeleton();
            }
            if (snap.hasError) {
              return _ErrorBox(
                message: snap.error.toString(),
                onRetry: _reload,
              );
            }
            final Map<String, dynamic> data = snap.data ?? <String, dynamic>{};
            return _HomeBody(data: data);
          },
        ),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> settings =
        Map<String, dynamic>.from(data['settings'] as Map? ?? <String, dynamic>{});
    final Map<String, dynamic> site =
        Map<String, dynamic>.from(settings['site'] as Map? ?? <String, dynamic>{});
    final Map<String, dynamic> branding =
        Map<String, dynamic>.from(settings['branding'] as Map? ?? <String, dynamic>{});
    final List<dynamic> stats = (settings['stats'] as List?) ?? <dynamic>[];
    final Map<String, dynamic> newsBlock =
        Map<String, dynamic>.from(data['news'] as Map? ?? <String, dynamic>{});
    final List<dynamic> news = (newsBlock['items'] as List?) ?? <dynamic>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: <Widget>[
        _HeroCard(
          title: site['name']?.toString() ?? 'ENS Bouira',
          subtitle: branding['subtitle_fr']?.toString() ?? '',
          logo: branding['logo']?.toString() ?? '',
        ),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            for (int i = 0; i < stats.length; i++) ...<Widget>[
              Expanded(child: _StatCard(item: Map<String, dynamic>.from(stats[i] as Map))),
              if (i != stats.length - 1) const SizedBox(width: 10),
            ],
          ],
        ),
        const SizedBox(height: 24),
        const _SectionTitle(
          icon: Icons.campaign_rounded,
          title: 'المستجدات والإعلانات',
        ),
        const SizedBox(height: 12),
        if (news.isEmpty)
          const _EmptyBox(text: 'لا توجد مستجدات حالياً.')
        else
          for (int i = 0; i < news.length; i++)
            _NewsTile(item: Map<String, dynamic>.from(news[i] as Map))
                .animate(delay: Duration(milliseconds: 60 * i))
                .fadeIn(duration: 320.ms)
                .slideY(begin: 0.12, end: 0, curve: Curves.easeOutCubic),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.title, required this.subtitle, required this.logo});
  final String title;
  final String subtitle;
  final String logo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[AppColors.dark, AppColors.darkAlt],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.dark.withOpacity(0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          if (logo.isNotEmpty)
            Container(
              width: 58,
              height: 58,
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: CachedNetworkImage(imageUrl: logo, fit: BoxFit.contain),
              ),
            ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF38BDF8),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.97, 0.97));
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.item});
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    final int value = int.tryParse(item['value']?.toString() ?? '0') ?? 0;
    final String label = item['label']?.toString() ?? '';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: <Widget>[
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: value.toDouble()),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double v, Widget? child) {
              return Text(
                v.round().toString(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryDark,
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }
}

class _NewsTile extends StatelessWidget {
  const _NewsTile({required this.item});
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> date =
        Map<String, dynamic>.from(item['date'] as Map? ?? <String, dynamic>{});
    final Map<String, dynamic>? image =
        item['image'] == null ? null : Map<String, dynamic>.from(item['image'] as Map);
    String thumb = '';
    if (image != null) {
      final Map<String, dynamic> sizes =
          Map<String, dynamic>.from(image['sizes'] as Map? ?? <String, dynamic>{});
      thumb = (sizes['medium'] ?? sizes['large'] ?? sizes['full'] ?? '').toString();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 56,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                colors: <Color>[AppColors.primary, AppColors.primaryDark],
              ),
            ),
            child: Column(
              children: <Widget>[
                Text(
                  date['day']?.toString() ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  date['month_name']?.toString() ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item['title']?.toString() ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item['excerpt']?.toString() ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          if (thumb.isNotEmpty) ...<Widget>[
            const SizedBox(width: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: thumb,
                width: 62,
                height: 62,
                fit: BoxFit.cover,
                placeholder: (BuildContext c, String u) =>
                    Container(width: 62, height: 62, color: const Color(0xFFF1F5F9)),
                errorWidget: (BuildContext c, String u, Object e) =>
                    const SizedBox(width: 62, height: 62),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE2E8F0),
      highlightColor: const Color(0xFFF8FAFC),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Container(height: 110, decoration: _box(22)),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Expanded(child: Container(height: 84, decoration: _box(18))),
              const SizedBox(width: 10),
              Expanded(child: Container(height: 84, decoration: _box(18))),
              const SizedBox(width: 10),
              Expanded(child: Container(height: 84, decoration: _box(18))),
            ],
          ),
          const SizedBox(height: 24),
          for (int i = 0; i < 6; i++)
            Container(
              height: 88,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: _box(16),
            ),
        ],
      ),
    );
  }

  static BoxDecoration _box(double r) => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r),
      );
}

class _EmptyBox extends StatelessWidget {
  const _EmptyBox({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Center(
        child: Text(text, style: const TextStyle(color: AppColors.muted)),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        const SizedBox(height: 60),
        const Icon(Icons.wifi_off_rounded, size: 64, color: AppColors.muted),
        const SizedBox(height: 16),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 20),
        Center(
          child: FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('إعادة المحاولة'),
          ),
        ),
      ],
    );
  }
}
