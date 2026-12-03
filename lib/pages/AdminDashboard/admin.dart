import 'package:flutter/material.dart';
import 'package:krishimanage/models/admin_models.dart';
import 'package:krishimanage/pages/AdminDashboard/admin_ui_helpers.dart';
import 'package:krishimanage/services/admin_api_service.dart';
import 'package:url_launcher/url_launcher.dart';

class AppColors {
  static const primary = Color(0xFF4CAF50);
  static const primaryDark = Color(0xFF45a049);
  static const secondary = Color(0xFF2196F3);
  static const background = Color(0xFFF8F9FA);
  static const gradient1 = Color(0xFF667eea);
  static const gradient2 = Color(0xFF764ba2);
}

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    Agricultureofficer(),
    AdminDashboardPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'হোম'),
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard), label: 'ড্যাশবোর্ড'),
        ],
      ),
    );
  }
}

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  AdminStats? _stats;
  int _unreadMessages = 0;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final results = await Future.wait([
        AdminApiService.fetchStats(),
        AdminApiService.getUnreadContactCount().catchError((_) => 0),
      ]);
      if (!mounted) return;
      setState(() {
        _stats = results[0] as AdminStats;
        _unreadMessages = results[1] as int;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (e is AdminApiException && e.isUnauthorized) {
        await handleAdminError(context, e);
        return;
      }
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAdminAppBar(
        context: context,
        leadingLogo: 'assets/rdalogo.webp',
        leadingHeight: 22,
        title: 'ড্যাশবোর্ড',
        unreadMessages: _unreadMessages,
        onMessagesTap: () async {
          await Navigator.pushNamed(context, '/adminmessages');
          _loadDashboard();
        },
        trailingAction: IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: _loadDashboard,
          tooltip: 'রিফ্রেশ',
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDashboard,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'পরিসংখ্যান',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                        ),
                        const Icon(Icons.analytics, color: Colors.blue),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_errorMessage != null && _stats == null)
                      AdminErrorState(
                        message: _errorMessage!,
                        onRetry: _loadDashboard,
                      )
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;
                          final crossAxisCount = width >= 900
                              ? 4
                              : width >= 580
                                  ? 3
                                  : width < 310
                                      ? 1
                                      : 2;
                          final stats = _stats;
                          String val(int Function(AdminStats s) pick) {
                            if (_isLoading && stats == null) return '...';
                            if (stats == null) return '0';
                            return pick(stats).toString();
                          }

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: 6,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              mainAxisExtent: 148,
                            ),
                            itemBuilder: (context, index) {
                              final cards = [
                                _StatCardData(
                                  title: 'মোট কৃষক',
                                  count: val((s) => s.totalFarmers),
                                  icon: Icons.people,
                                  color: Colors.green,
                                  onTap: () => Navigator.pushNamed(
                                      context, '/allfarmers'),
                                ),
                                _StatCardData(
                                  title: 'মোট কৃষি পরামর্শক',
                                  count: val((s) => s.totalAdvisers),
                                  icon: Icons.agriculture,
                                  color: Colors.blue,
                                  onTap: () => Navigator.pushNamed(
                                      context, '/alladvisers'),
                                ),
                                _StatCardData(
                                  title: 'অনুমোদন প্রাপ্ত কৃষক',
                                  count: val((s) => s.approvedFarmers),
                                  icon: Icons.verified_user,
                                  color: Colors.orange,
                                  onTap: () => Navigator.pushNamed(
                                      context, '/allfarmers'),
                                ),
                                _StatCardData(
                                  title: 'অনুমোদন প্রাপ্ত পরামর্শক',
                                  count: val((s) => s.approvedAdvisers),
                                  icon: Icons.verified,
                                  color: Colors.purple,
                                  onTap: () => Navigator.pushNamed(
                                      context, '/alladvisers'),
                                ),
                                _StatCardData(
                                  title: 'অনুমোদন অপেক্ষমাণ (কৃষক)',
                                  count: val((s) => s.pendingFarmers),
                                  icon: Icons.pending_actions,
                                  color: Colors.red,
                                  onTap: () async {
                                    await Navigator.pushNamed(
                                        context, '/adminapproval');
                                    _loadDashboard();
                                  },
                                ),
                                _StatCardData(
                                  title: 'অনুমোদন অপেক্ষমাণ (পরামর্শক)',
                                  count: val((s) => s.pendingAdvisers),
                                  icon: Icons.pending,
                                  color: Colors.amber[800]!,
                                  onTap: () async {
                                    await Navigator.pushNamed(
                                        context, '/agriofficerapprove');
                                    _loadDashboard();
                                  },
                                ),
                              ];
                              final c = cards[index];
                              return _buildDashboardCard(
                                title: c.title,
                                count: c.count,
                                icon: c.icon,
                                color: c.color,
                                isLoading: _isLoading,
                                onTap: c.onTap,
                              );
                            },
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardCard({
    required String title,
    required String count,
    required IconData icon,
    required Color color,
    bool isLoading = false,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      elevation: 1,
      shadowColor: Colors.black12,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 22, color: color),
                  ),
                  if (isLoading)
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                ],
              ),
              Text(
                count,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCardData {
  final String title;
  final String count;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _StatCardData({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

class Agricultureofficer extends StatefulWidget {
  const Agricultureofficer({super.key});

  @override
  State<Agricultureofficer> createState() => _AgricultureofficerState();
}

class _AgricultureofficerState extends State<Agricultureofficer> {
  int _unreadMessages = 0;

  @override
  void initState() {
    super.initState();
    _loadUnreadCount();
  }

  Future<void> _loadUnreadCount() async {
    try {
      final count = await AdminApiService.getUnreadContactCount();
      if (!mounted) return;
      setState(() => _unreadMessages = count);
    } catch (_) {
      // Non-blocking badge fetch
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAdminAppBar(
        context: context,
        leadingLogo: 'assets/logo.png',
        leadingHeight: 22,
        title: 'অ্যাডমিন ড্যাশবোর্ড',
        unreadMessages: _unreadMessages,
        onMessagesTap: () async {
          await Navigator.pushNamed(context, '/adminmessages');
          _loadUnreadCount();
        },
        trailingAction: IconButton(
          icon: const Icon(Icons.logout, color: Colors.white),
          onPressed: () => showAdminLogoutDialog(context),
          tooltip: 'লগআউট',
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadUnreadCount,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'দ্রুত কার্যক্রম',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final crossAxisCount = width >= 900
                            ? 4
                            : width >= 580
                                ? 3
                                : width < 310
                                    ? 1
                                    : 2;
                        final actions = [
                          _QuickActionData(
                            icon: Icons.check_circle,
                            title: 'কৃষক অনুমোদন',
                            subtitle: 'অপেক্ষমাণ কৃষক অনুরোধ',
                            color: Colors.green[900]!,
                            onTap: () =>
                                Navigator.pushNamed(context, '/adminapproval'),
                          ),
                          _QuickActionData(
                            icon: Icons.verified_user,
                            title: 'কৃষি পরামর্শক',
                            subtitle: 'পরামর্শক অনুমোদন তালিকা',
                            color: Colors.green[800]!,
                            onTap: () => Navigator.pushNamed(
                                context, '/agriofficerapprove'),
                          ),
                          _QuickActionData(
                            icon: Icons.people,
                            title: 'সকল কৃষক',
                            subtitle: 'অনুমোদিত কৃষক ব্যবস্থাপনা',
                            color: Colors.blue[700]!,
                            onTap: () =>
                                Navigator.pushNamed(context, '/allfarmers'),
                          ),
                          _QuickActionData(
                            icon: Icons.agriculture,
                            title: 'সকল কৃষি পরামর্শক',
                            subtitle: 'পরামর্শক ও পরামর্শ তালিকা',
                            color: Colors.orange[700]!,
                            onTap: () =>
                                Navigator.pushNamed(context, '/alladvisers'),
                          ),
                          _QuickActionData(
                            icon: Icons.sensors,
                            title: 'IoT সয়েল নোড',
                            subtitle: 'ডিভাইস ও জমির সংযোগ',
                            color: Colors.teal[700]!,
                            onTap: () =>
                                Navigator.pushNamed(context, '/adminsoilnodes'),
                          ),
                          _QuickActionData(
                            icon: Icons.mail_outline,
                            title: 'যোগাযোগ বার্তা',
                            subtitle: _unreadMessages > 0
                                ? '$_unreadMessages টি অপঠিত বার্তা'
                                : 'ব্যবহারকারীদের বার্তা দেখুন',
                            color: Colors.indigo[700]!,
                            onTap: () async {
                              await Navigator.pushNamed(
                                  context, '/adminmessages');
                              _loadUnreadCount();
                            },
                          ),
                          _QuickActionData(
                            icon: Icons.newspaper,
                            title: 'সংবাদ ও নোটিশ',
                            subtitle: 'অ্যাপ নিউজ টিকার পরিচালনা',
                            color: Colors.deepPurple[700]!,
                            onTap: () =>
                                Navigator.pushNamed(context, '/adminnews'),
                          ),
                          _QuickActionData(
                            icon: Icons.person_add,
                            title: 'নতুন ব্যবহারকারী',
                            subtitle: 'কৃষক/পরামর্শক/অ্যাডমিন তৈরি',
                            color: Colors.brown[700]!,
                            onTap: () async {
                              final user =
                                  await showAdminCreateUserDialog(context);
                              if (user != null && context.mounted) {
                                showAdminSnackBar(
                                  context,
                                  '${user.name} সফলভাবে তৈরি হয়েছে',
                                );
                              }
                            },
                          ),
                          _QuickActionData(
                            icon: Icons.account_circle,
                            title: 'প্রোফাইল',
                            subtitle: 'অ্যাডমিন অ্যাকাউন্ট তথ্য',
                            color: Colors.cyan[800]!,
                            onTap: () =>
                                Navigator.pushNamed(context, '/adminprofile'),
                          ),
                        ];

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: actions.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            mainAxisExtent: 156,
                          ),
                          itemBuilder: (context, index) {
                            final item = actions[index];
                            return _buildQuickActionCard(
                              icon: item.icon,
                              title: item.title,
                              subtitle: item.subtitle,
                              color: item.color,
                              onTap: item.onTap,
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      elevation: 1,
      shadowColor: Colors.black12,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 28, color: color),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11.5,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionData {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}

PreferredSizeWidget _buildAdminAppBar({
  required BuildContext context,
  required String leadingLogo,
  required double leadingHeight,
  required String title,
  required int unreadMessages,
  required VoidCallback onMessagesTap,
  required Widget trailingAction,
}) {
  return AppBar(
    automaticallyImplyLeading: false,
    backgroundColor: AppColors.primary,
    elevation: 0,
    title: Row(
      children: [
        GestureDetector(
          onTap: () async {
            final url = Uri.parse('https://rda.gov.bd/');
            await launchUrl(url, mode: LaunchMode.externalApplication);
          },
          child: Image.asset(
            leadingLogo,
            height: leadingHeight,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () async {
            final url = Uri.parse('https://www.websoftbd.net/');
            await launchUrl(url, mode: LaunchMode.externalApplication);
          },
          child: Image.asset(
            'assets/images/wsbd.png',
            height: 18,
            fit: BoxFit.contain,
          ),
        ),
      ],
    ),
    actions: [
      _MessageBellButton(
        unreadCount: unreadMessages,
        onPressed: onMessagesTap,
      ),
      trailingAction,
    ],
  );
}

class _MessageBellButton extends StatelessWidget {
  final int unreadCount;
  final VoidCallback onPressed;

  const _MessageBellButton({
    required this.unreadCount,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.notifications, color: Colors.white),
          onPressed: onPressed,
          tooltip: 'যোগাযোগ বার্তা',
        ),
        if (unreadCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                unreadCount > 99 ? '99+' : '$unreadCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
