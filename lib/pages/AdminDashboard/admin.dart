import 'package:flutter/material.dart';
import 'package:krishimanage/services/admin_api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  _AdminPageState createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    Agricultureofficer(),
    AdminDashboardPage(), // Changed from AgriOfficerProfilePage to DashboardPage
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
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'হোম'),
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'ড্যাশবোর্ড'), // Changed from profile to dashboard
        ],
      ),
    );
  }
}

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Color(0xFF4CAF50),
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            GestureDetector(
              onTap: () async {
                var _url = Uri.parse('https://rda.gov.bd/');
                if (!await launchUrl(_url)) {
                  throw Exception('Could not launch $_url');
                }
              },
              child: Image.asset(
                'assets/rdalogo.webp',
                height: 22,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'ড্যাশবোর্ড',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 10),
            GestureDetector(
              onTap: () async {
                var _url = Uri.parse('https://www.websoftbd.net/');
                if (!await launchUrl(_url)) {
                  throw Exception('Could not launch $_url');
                }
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
          IconButton(
            icon: Icon(Icons.notifications, color: Colors.white),
            onPressed: () {
              // Notification functionality to be implemented
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              SizedBox(height: 25),

              // Dashboard Statistics Section
              _buildDashboardSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'পরিসংখ্যান',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(width: 10),
            Icon(Icons.analytics, color: Colors.blue),
          ],
        ),
        SizedBox(height: 15),
        FutureBuilder<Map<String, dynamic>>(
          future: AdminApiService.getAdminStats(),
          builder: (context, snapshot) {
            final stats = snapshot.data ?? {};
            final isLoading =
                snapshot.connectionState == ConnectionState.waiting;
            final hasError = snapshot.hasError;

            String statValue(String key) {
              if (isLoading) return '...';
              if (hasError) return 'Error';
              return (stats[key] ?? 0).toString();
            }

            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.2,
              children: [
                _buildDashboardCard(
                  title: 'মোট কৃষক',
                  count: statValue('totalFarmers'),
                  icon: Icons.people,
                  color: Colors.green,
                  isLoading: isLoading,
                ),
                _buildDashboardCard(
                  title: 'মোট কৃষি পরামর্শক',
                  count: statValue('totalAdvisers'),
                  icon: Icons.agriculture,
                  color: Colors.blue,
                  isLoading: isLoading,
                ),
                _buildDashboardCard(
                  title: 'অনুমোদন প্রাপ্ত কৃষক',
                  count: statValue('approvedFarmers'),
                  icon: Icons.verified_user,
                  color: Colors.orange,
                  isLoading: isLoading,
                ),
                _buildDashboardCard(
                  title: 'অনুমোদন প্রাপ্ত পরামর্শক',
                  count: statValue('approvedAdvisers'),
                  icon: Icons.verified,
                  color: Colors.purple,
                  isLoading: isLoading,
                ),
                _buildDashboardCard(
                  title: 'অনুমোদন প্রাপ্তি নাই (কৃষক)',
                  count: statValue('pendingFarmers'),
                  icon: Icons.pending_actions,
                  color: Colors.red,
                  isLoading: isLoading,
                ),
                _buildDashboardCard(
                  title: 'অনুমোদন প্রাপ্তি নাই (পরামর্শক)',
                  count: statValue('pendingAdvisers'),
                  icon: Icons.pending,
                  color: Colors.amber,
                  isLoading: isLoading,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildDashboardCard({
    required String title,
    required String count,
    required IconData icon,
    required Color color,
    bool isLoading = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    size: 24,
                    color: color,
                  ),
                ),
                if (isLoading)
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              count,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class Agricultureofficer extends StatelessWidget {
  const Agricultureofficer({super.key});

  @override
  Widget build(BuildContext context) {
    void logout() async {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
            (route) => false, // This removes all routes
      );
    }

    void _showLogoutDialog(BuildContext context) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('লগআউট'),
          content: Text('আপনি কি নিশ্চিত যে আপনি লগআউট করতে চান?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('না'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                logout();
                // Logout logic here
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: Text('হ্যাঁ, লগআউট'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        automaticallyImplyLeading: false, // 🔑 prevents automatic back button
        backgroundColor: Color(0xFF4CAF50),
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            GestureDetector(
              onTap: () async {
                var _url = Uri.parse('https://rda.gov.bd/');
                if (!await launchUrl(_url)) {
                  throw Exception('Could not launch $_url');
                }
              },
              child: Image.asset(
                'assets/logo.png',
                height: 22,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'অ্যাডমিন ড্যাশবোর্ড',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 10),
            GestureDetector(
              onTap: () async {
                var _url = Uri.parse('https://www.websoftbd.net/');
                if (!await launchUrl(_url)) {
                  throw Exception('Could not launch $_url');
                }
              },
              child: Image.asset(
                'assets/images/wsbd.png',
                height: 20,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications, color: Colors.white),
            onPressed: () {
              // Notification functionality to be implemented
            },
          ),
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              _showLogoutDialog(context);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 25),

              // Quick Actions Section
              Text(
                'দ্রুত কার্যক্রম:',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              SizedBox(height: 15),

              GridView.count(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.1,
                children: [
                  _buildQuickActionCard(
                    icon: Icons.check_circle,
                    title: 'কৃষক অনুমোদন',
                    subtitle: 'কৃষক অনুমোদন সম্পর্কিত তথ্য',
                    color: Colors.green[900]!,
                    onTap: () {
                      Navigator.pushNamed(context, '/adminapproval');
                    },
                  ),
                  _buildQuickActionCard(
                    icon: Icons.check_circle,
                    title: 'কৃষি পরামর্শক',
                    subtitle: 'কৃষি পরামর্শক অনুমোদন তথ্য',
                    color: Colors.green[900]!,
                    onTap: () {
                      Navigator.pushNamed(context, '/agriofficerapprove');
                    },
                  ),
                  // Added new boxes
                  _buildQuickActionCard(
                    icon: Icons.people,
                    title: 'সকল কৃষক',
                    subtitle: 'সমস্ত কৃষকের তালিকা দেখুন',
                    color: Colors.blue[700]!,
                    onTap: () {
                      Navigator.pushNamed(context, '/allfarmers');
                    },
                  ),
                  _buildQuickActionCard(
                    icon: Icons.agriculture,
                    title: 'সকল কৃষি পরামর্শক',
                    subtitle: 'সমস্ত কৃষি পরামর্শকের তালিকা',
                    color: Colors.orange[700]!,
                    onTap: () {
                      Navigator.pushNamed(context, '/alladvisers');
                    },
                  ),
                ],
              ),

              SizedBox(height: 25),
            ],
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              spreadRadius: 1,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 30,
                  color: color,
                ),
              ),
              SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}