import 'package:flutter/material.dart';
import 'package:krishimanage/pages/NotificationsScreen.dart';
import 'package:krishimanage/services/notification_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic>? userData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  String _getProfilePictureUrl(String? profilePicture) {
    if (profilePicture != null && profilePicture.isNotEmpty) {
      return 'http://68.178.163.174:8080/api/uploads/$profilePicture';
    }
    return '';
  }

  Future<void> _fetchUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');

      if (userId == null) {
        setState(() {
          isLoading = false;
        });
        return;
      }

      final response = await http.get(
        Uri.parse('http://68.178.163.174:8080/farmer/user/$userId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          userData = data;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // void _showNotificationSettings() {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: Text('নোটিফিকেশন সেটিংস'),
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           ListTile(
  //             leading: Icon(Icons.notifications_active),
  //             title: Text('কৃষি টিপস'),
  //             trailing: Switch(
  //               value: true,
  //               onChanged: (value) {
  //                 if (value) {
  //                   NotificationService.subscribeToTopic('farming_tips');
  //                 } else {
  //                   NotificationService.unsubscribeFromTopic('farming_tips');
  //                 }
  //               },
  //             ),
  //           ),
  //           ListTile(
  //             leading: Icon(Icons.water_drop),
  //             title: Text('সেচ রিমাইন্ডার'),
  //             trailing: Switch(
  //               value: true,
  //               onChanged: (value) {
  //                 if (value) {
  //                   NotificationService.subscribeToTopic('irrigation_reminder');
  //                 } else {
  //                   NotificationService.unsubscribeFromTopic('irrigation_reminder');
  //                 }
  //               },
  //             ),
  //           ),
  //           ListTile(
  //             leading: Icon(Icons.health_and_safety),
  //             title: Text('ফসল সুরক্ষা'),
  //             trailing: Switch(
  //               value: true,
  //               onChanged: (value) {
  //                 if (value) {
  //                   NotificationService.subscribeToTopic('crop_protection');
  //                 } else {
  //                   NotificationService.unsubscribeFromTopic('crop_protection');
  //                 }
  //               },
  //             ),
  //           ),
  //         ],
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: Text('ঠিক আছে'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final profilePictureUrl = _getProfilePictureUrl(userData?['profilePicture']);
    final userName = userData?['username'] ?? userData?['name'] ?? 'কৃষক';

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
                'assets/logo.png',
                height: 20,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'কৃষি ব্যবস্থাপনা',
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
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.notifications, color: Colors.white),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NotificationsScreen(),
                    ),
                  );
                },
              ),
              if (NotificationService.unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '${NotificationService.unreadCount}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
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
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF4CAF50), Color(0xFF45a049)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                      backgroundImage: profilePictureUrl.isNotEmpty
                          ? NetworkImage(profilePictureUrl) as ImageProvider
                          : null,
                      child: profilePictureUrl.isEmpty
                          ? Icon(
                        Icons.person,
                        size: 35,
                        color: Color(0xFF4CAF50),
                      )
                          : null,
                    ),
                    SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'স্বাগতম, $userName!',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'আপনার কৃষি ব্যবস্থাপনা',
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Farmer Profile Section


              SizedBox(height: 25),

              // Quick Actions Section
              Text(
                'দ্রুত কার্যক্রম',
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
                    icon: Icons.agriculture,
                    title: 'জমি তথ্য',
                    subtitle: 'জমির বিবরণ দেখুন',
                    color: Color(0xFF4CAF50),
                    onTap: () {
                      Navigator.pushNamed(context, '/land_data');
                    },
                  ),
                  _buildQuickActionCard(
                    icon: Icons.add_location,
                    title: 'জমি যোগ করুন',
                    subtitle: 'জমির অবস্থান যোগ করুন',
                    color: Color(0xFF9C27B0),
                    onTap: () {
                      Navigator.pushNamed(context, '/add_land');
                    },
                  ),
                  _buildQuickActionCard(
                    icon: Icons.grass,
                    title: 'ফসল',
                    subtitle: 'ফসলের তথ্য',
                    color: Color(0xFF8BC34A),
                    onTap: () {
                      Navigator.pushNamed(context, '/cropping');
                    },
                  ),
                  _buildQuickActionCard(
                    icon: Icons.add_circle,
                    title: 'নতুন ফসল',
                    subtitle: 'ফসল যোগ করুন',
                    color: Color(0xFFFF9800),
                    onTap: () {
                      Navigator.pushNamed(context, '/add_crop');
                    },
                  ),
                  _buildQuickActionCard(
                    icon: Icons.health_and_safety,
                    title: 'ফসলের সেবা',
                    subtitle: 'ফসলের সঠিক যত্নে সহায়তা',
                    color: Color(0xFF03A9F4),
                    onTap: () {
                      Navigator.pushNamed(context, '/crop_service');
                    },
                  ),
                  _buildQuickActionCard(
                    icon: Icons.water_drop,
                    title: 'মাটি ও পানি',
                    subtitle: 'মাটি ও পানির তথ্য',
                    color: Color(0xFF2196F3),
                    onTap: () {
                      Navigator.pushNamed(context, '/soil_data');
                    },
                  ),
                  _buildQuickActionCard(
                    icon: Icons.analytics,
                    title: 'বিশ্লেষণ',
                    subtitle: 'ফসল বিশ্লেষণ',
                    color: Color(0xFFFF9800),
                    onTap: () {
                      Navigator.pushNamed(context, '/analysis');
                    },
                  ),
                  _buildQuickActionCard(
                    icon: Icons.analytics,
                    title: 'জমি বিশ্লেষণ',
                    subtitle: 'সার দেওয়ার পূর্বে এবং পরের অবস্থা বিশ্লেষণ',
                    color: Color(0xFF2196F3),
                    onTap: () {
                      Navigator.pushNamed(context, '/fertilizerananalysis');
                    },
                  ),
                ],
              ),

              SizedBox(height: 25),

              // Recent Activities Section
              Text(
                'সাম্প্রতিক কার্যক্রম',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              SizedBox(height: 15),

              _buildActivityCard(
                icon: Icons.update,
                title: 'জমি তথ্য আপডেট',
                subtitle: 'আজ সকাল ৯:৩০',
                color: Color(0xFF4CAF50),
              ),
              _buildActivityCard(
                icon: Icons.water_drop,
                title: 'সেচ দেওয়া হয়েছে',
                subtitle: 'গতকাল বিকাল ৪:১৫',
                color: Color(0xFF2196F3),
              ),
              _buildActivityCard(
                icon: Icons.grass,
                title: 'নতুন ফসল রোপণ',
                subtitle: '২ দিন আগে',
                color: Color(0xFF8BC34A),
              ),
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
              color: Colors.grey.withOpacity(0.1),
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
                  color: color.withOpacity(0.1),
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

  Widget _buildActivityCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 20,
              color: color,
            ),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileItem({required IconData icon, required String title, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: Color(0xFF4CAF50),
              size: 20,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}