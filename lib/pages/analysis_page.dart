import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AnalysisPage extends StatefulWidget {
  @override
  _AnalysisPageState createState() => _AnalysisPageState();
}

class _AnalysisPageState extends State<AnalysisPage> {
  // Sample data
  final List<Map<String, dynamic>> cropAnalyses = [

  ];

  final List<Map<String, dynamic>> recommendations = [
    {
      'icon': Icons.water_drop,
      'title': 'সেচ ব্যবস্থাপনা',
      'description': 'জমি ৩-এ আজ সেচ দেওয়া প্রয়োজন। পানির স্তর নিম্ন।',
      'color': Color(0xFF2196F3),
      'priority': 'জরুরি',
    },
    {
      'icon': Icons.eco,
      'title': 'সার প্রয়োগ',
      'description': 'জমি ১-এ নাইট্রোজেন সার প্রয়োগ করুন।',
      'color': Color(0xFF8BC34A),
      'priority': 'গুরুত্বপূর্ণ',
    },
    {
      'icon': Icons.bug_report,
      'title': 'রোগ প্রতিরোধ',
      'description': 'জমি ৩-এ ছত্রাকনাশক স্প্রে করুন।',
      'color': Color(0xFFFF5722),
      'priority': 'জরুরি',
    },
    {
      'icon': Icons.grass,
      'title': 'আগাছা নিয়ন্ত্রণ',
      'description': 'জমি ২-এ আগাছা দমন প্রয়োজন',
      'color': Color(0xFF795548),
      'priority': 'গুরুত্বপূর্ণ',
    },
  ];

  final List<Map<String, dynamic>> nextCropPreparations = [
    {
      'currentCrop': 'ধান',
      'nextCrop': 'গম',
      'preparations': [
        'জমি চাষ: ধান কাটার পর জমি ভালোভাবে চাষ দিন',
        'সার প্রয়োগ: ইউরিয়া ১৫ কেজি/একর, টিএসপি ২০ কেজি/একর',
        'জৈব সার: ২ টন গোবর সার প্রয়োগ করুন',
        'মাটি পরীক্ষা: pH level ৬.৫-৭.৫ এর মধ্যে রাখুন'
      ],
      'timeGap': '১৫-২০ দিন',
      'color': Color(0xFF4CAF50),
      'icon': Icons.autorenew,
    },
    {
      'currentCrop': 'গম',
      'nextCrop': 'আলু',
      'preparations': [
        'জমি প্রস্তুতি: গম কাটার পর জমি গভীরভাবে চাষ দিন',
        'সার ব্যবস্থাপনা: এমওপি ১৫ কেজি/একর, জিপসাম ৫০ কেজি/একর',
        'পানি নিষ্কাশন: ভালো ড্রেনেজ সিস্টেম নিশ্চিত করুন',
        'মাটির স্বাস্থ্য: জৈব পদার্থ ৩% এর বেশি রাখুন'
      ],
      'timeGap': '২০-২৫ দিন',
      'color': Color(0xFFFF9800),
      'icon': Icons.rotate_right,
    },
    {
      'currentCrop': 'আলু',
      'nextCrop': 'ধান',
      'preparations': [
        'জমি চাষ: আলু তুলে নেওয়ার পর জমি সমতল করুন',
        'সার প্রয়োগ: ডিএপি ৩০ কেজি/একর, জিংক সালফেট ৫ কেজি/একর',
        'পানি ব্যবস্থাপনা: জমিতে ২-৩ ইঞ্চি পানি রাখুন',
        'রোগ প্রতিরোধ: ফাঙ্গিসাইড প্রয়োগ করুন'
      ],
      'timeGap': '১০-১৫ দিন',
      'color': Color(0xFF2196F3),
      'icon': Icons.loop,
    },
  ];

  // AI/ML Analysis Data
  final List<Map<String, dynamic>> aiAnalyses = [
    {
      'cropName': 'ধান',
      'soilQuality': 85,
      'lightEfficiency': 78,
      'chemicalBalance': 82,
      'growthPrediction': 88,
      'riskLevel': 'নিম্ন',
      'recommendations': [
        'সার প্রয়োগ: ইউরিয়া ২৫ কেজি/একর',
        'সেচ: সপ্তাহে ২ বার',
        'রোগ প্রতিরোধ: নিম তৈল স্প্রে'
      ],
    },
    {
      'cropName': 'গম',
      'soilQuality': 72,
      'lightEfficiency': 85,
      'chemicalBalance': 68,
      'growthPrediction': 75,
      'riskLevel': 'মাঝারি',
      'recommendations': [
        'ফসফরাস সার প্রয়োগ করুন',
        'পানি নিষ্কাশন উন্নত করুন',
        'সময়মতো ফসল সংগ্রহ'
      ],
    },
  ];

  // Soil Analysis Data
  final Map<String, dynamic> soilAnalysis = {
    'phLevel': 6.8,
    'nitrogen': 45,
    'phosphorus': 32,
    'potassium': 58,
    'organicMatter': 3.2,
    'moisture': 65,
  };

  // Function to launch website
  void _launchFRSWebsite() async {
    final Uri url = Uri.parse('http://www.frs-bd.com/');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  Future<void> openGuide() async {
    final Uri url = Uri.parse(
        "https://www.bfa-fertilizer.org/fertilizer-recommendation-guide/");
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception("Could not launch website");
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Color(0xFFF8F9FA),
        appBar: AppBar(
          title: Text(
            'ফসল বিশ্লেষণ',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: Color(0xFF4CAF50),
          bottom: TabBar(
            tabs: [
              Tab(text: 'মূল বিশ্লেষণ'),
              Tab(text: 'এআই বিশ্লেষণ'),
            ],
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.notifications),
              onPressed: () {},
            ),
          ],
        ),
        body: TabBarView(
          children: [
            // Tab 1: Main Analysis
            _buildMainAnalysisTab(),

            // Tab 2: AI Analysis
            _buildAIAnalysisTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildMainAnalysisTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Analysis Cards
          ...cropAnalyses.map((analysis) => _buildAnalysisCard(analysis)).toList(),

          SizedBox(height: 25),

          // Quick Stats with navigation buttons
          _buildQuickStatsWithNavigation(context),

          SizedBox(height: 25),

          // Recommendations Section with Website Link
          _buildRecommendationsSection(),

          SizedBox(height: 25),

          // Next Crop Preparation Section
          _buildNextCropPreparationSection(),

          SizedBox(height: 25),

          // Weather Impact Section
          _buildWeatherSection(),

          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildAIAnalysisTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI/ML Analysis Section
          _buildAIAnalysisSection(),

          SizedBox(height: 25),

          // Soil Analysis Section
          _buildSoilAnalysisSection(),

          SizedBox(height: 25),

          // Multi-year Trends
          _buildTrendAnalysisSection(),

          SizedBox(height: 25),

          // Educational Content
          _buildEducationalSection(),

          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildQuickStatsWithNavigation(BuildContext context) {
    return Column(
      children: [
        // Top Buttons with background and navigation
        Column(
          children: [
            // First Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // ফসলের অবস্থা Button
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/crophealthstaus');
                  },
                  child: Container(
                    width: 140,
                    padding: EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF81C784), Color(0xFF4CAF50)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.agriculture, color: Colors.white, size: 30),
                        SizedBox(height: 8),
                        Text(
                          'ফসলের অবস্থা',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),

                // সার সুপারিশ Button
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/cropanalysis');
                  },
                  child: Container(
                    width: 140,
                    padding: EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF64B5F6), Color(0xFF2196F3)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.eco, color: Colors.white, size: 30),
                        SizedBox(height: 8),
                        Text(
                          'সার সুপারিশ',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 16),

            // Second Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // মাটির বিশ্লেষণ Button
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/soil_data');
                  },
                  child: Container(
                    width: 140,
                    padding: EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFFFB74D), Color(0xFFFF9800)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.landscape, color: Colors.white, size: 30),
                        SizedBox(height: 8),
                        Text(
                          'মাটির বিশ্লেষণ',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),

                // পূর্বাভাস পরামর্শ Button
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/predctionmodel');
                  },
                  child: Container(
                    width: 140,
                    padding: EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFBA68C8), Color(0xFF8E24AA)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.purple.withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.lightbulb, color: Colors.white, size: 30),
                        SizedBox(height: 8),
                        Text(
                          'পূর্বাভাস পরামর্শ',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        SizedBox(height: 15),

        // Quick Stats Card
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                blurRadius: 3,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('মোট ফসল', '৩টি', Icons.agriculture, Color(0xFF4CAF50)),
              _buildStatItem('সক্রিয় জমি', '৫.২ একর', Icons.landscape, Color(0xFF2196F3)),
              _buildStatItem('গড় স্বাস্থ্য', 'ভাল', Icons.health_and_safety, Color(0xFFFF9800)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnalysisCard(Map<String, dynamic> analysis) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: analysis['color'].withValues(alpha: 0.1),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: analysis['color'].withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(analysis['icon'], color: analysis['color']),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        analysis['name'],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      Text(
                        analysis['field'],
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: analysis['color'].withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    analysis['status'],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: analysis['color'],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Details
          Container(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('ফসলের স্বাস্থ্য', analysis['health']),
                _buildDetailRow('পানির প্রয়োজন', analysis['waterNeeded']),
                _buildDetailRow('সারের প্রয়োজন', analysis['fertilizerNeeded']),
                _buildDetailRow('রোগের ঝুঁকি', analysis['diseaseRisk']),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    Color valueColor = Colors.grey[800]!;

    // Set color based on value for better visualization
    if (value.contains('অত্যন্ত ভাল') ||
        value.contains('খুবই কম') ||
        value.contains('পর্যাপ্ত')) {
      valueColor = Color(0xFF4CAF50);
    } else if (value.contains('সতর্কতা') ||
        value.contains('উচ্চ') ||
        value.contains('জরুরি')) {
      valueColor = Color(0xFFFF5722);
    } else if (value.contains('ভাল') ||
        value.contains('মাঝারি') ||
        value.contains('অতিরিক্ত')) {
      valueColor = Color(0xFFFF9800);
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String title, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[800]),
        ),
        Text(
          title,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildRecommendationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'সার-সুপারিশ',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(width: 10),
            Icon(Icons.eco, color: Color(0xFF4CAF50)),
          ],
        ),
        SizedBox(height: 10),

        // Website Link Button
        Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 15),
          child: ElevatedButton.icon(
            onPressed: _launchFRSWebsite,
            icon: Icon(Icons.open_in_new, size: 20),
            label: Text(
              'বিস্তারিত সার সুপারিশের জন্য এখানে ক্লিক করুন',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 2,
            ),
          ),
        ),

        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 15),
          child: ElevatedButton(
            onPressed: openGuide,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 2,
            ),
            child: const Text(
              "ফার্টিলাইজার গাইড দেখুন",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        SizedBox(height: 5),
        ...recommendations
            .map((recommendation) => _buildRecommendationCard(recommendation))
            .toList(),
      ],
    );
  }

  Widget _buildRecommendationCard(Map<String, dynamic> recommendation) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Image placeholder
          Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: recommendation['color'].withValues(alpha: 0.1),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Icon(
              recommendation['icon'],
              size: 50,
              color: recommendation['color'],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            recommendation['title'],
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                          Spacer(),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: recommendation['priority'] == 'জরুরি'
                                  ? Colors.red.withValues(alpha: 0.1)
                                  : Color(0xFFFF9800).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              recommendation['priority'],
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: recommendation['priority'] == 'জরুরি'
                                    ? Colors.red
                                    : Color(0xFFFF9800),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        recommendation['description'],
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextCropPreparationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'পরবর্তী ফসল প্রস্তুতি',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(width: 10),
            Icon(Icons.agriculture, color: Color(0xFF795548)),
          ],
        ),
        SizedBox(height: 15),
        ...nextCropPreparations
            .map((preparation) => _buildNextCropCard(preparation))
            .toList(),
      ],
    );
  }

  Widget _buildNextCropCard(Map<String, dynamic> preparation) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: preparation['color'].withValues(alpha: 0.1),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: preparation['color'].withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(preparation['icon'],
                      color: preparation['color'], size: 20),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${preparation['currentCrop']} → ${preparation['nextCrop']}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      Text(
                        'সময় ব্যবধান: ${preparation['timeGap']}',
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
          ),

          // Preparation Steps
          Container(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'প্রস্তুতিমূলক কাজসমূহ:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                    decoration: TextDecoration.underline,
                  ),
                ),
                SizedBox(height: 10),
                ...(preparation['preparations'] as List<String>).map((step) =>
                    Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.play_arrow,
                              size: 16, color: preparation['color']),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              step,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'আবহাওয়ার প্রভাব',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        SizedBox(height: 15),
        Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.wb_sunny, size: 30, color: Colors.white),
                  SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'আজকের আবহাওয়া',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'তাপমাত্রা: ২৮°C, আর্দ্রতা: ৭৫%',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15),
              Text(
                'ফসলের উপর প্রভাব:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '• উচ্চ তাপমাত্রায় পানির প্রয়োজন বাড়বে\n• আর্দ্রতা ফসলের জন্য উপকারী\n• সকালে সেচ দেওয়া ভাল',
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAIAnalysisSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'এআই/এমএল বিশ্লেষণ',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(width: 10),
            Icon(Icons.psychology, color: Colors.purple),
          ],
        ),
        SizedBox(height: 15),
        ...aiAnalyses.map((analysis) => _buildAIAnalysisCard(analysis)).toList(),
      ],
    );
  }

  Widget _buildAIAnalysisCard(Map<String, dynamic> analysis) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                analysis['cropName'],
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: analysis['riskLevel'] == 'নিম্ন'
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'ঝুঁকি: ${analysis['riskLevel']}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: analysis['riskLevel'] == 'নিম্ন'
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 15),

          // Progress Indicators for AI Analysis
          _buildAIMetric('মাটির গুণাগুণ', analysis['soilQuality'], Colors.green),
          _buildAIMetric('আলোক দক্ষতা', analysis['lightEfficiency'], Colors.amber),
          _buildAIMetric('রাসায়নিক ভারসাম্য', analysis['chemicalBalance'], Colors.blue),
          _buildAIMetric('বৃদ্ধি পূর্বাভাস', analysis['growthPrediction'], Colors.purple),

          SizedBox(height: 15),

          Text(
            'এআই সুপারিশ:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 8),
          ...(analysis['recommendations'] as List<String>).map((rec) =>
              Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, size: 16, color: Colors.green),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        rec,
                        style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                      ),
                    ),
                  ],
                ),
              )).toList(),
        ],
      ),
    );
  }

  Widget _buildAIMetric(String label, int value, Color color) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              Text(
                '$value%',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color),
              ),
            ],
          ),
          SizedBox(height: 4),
          Container(
            height: 6,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value / 100,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSoilAnalysisSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'মাটির রাসায়নিক বিশ্লেষণ',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        SizedBox(height: 15),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              // Soil Metrics Grid
              Row(
                children: [
                  _buildSoilMetric('pH মাত্রা', '${soilAnalysis['phLevel']}', Icons.water_drop, Colors.blue),
                  _buildSoilMetric('নাইট্রোজেন', '${soilAnalysis['nitrogen']}%', Icons.eco, Colors.green),
                  _buildSoilMetric('ফসফরাস', '${soilAnalysis['phosphorus']}%', Icons.science, Colors.orange),
                ],
              ),
              SizedBox(height: 15),
              Row(
                children: [
                  _buildSoilMetric('পটাশিয়াম', '${soilAnalysis['potassium']}%', Icons.landscape, Colors.purple),
                  _buildSoilMetric('জৈব পদার্থ', '${soilAnalysis['organicMatter']}%', Icons.grass, Colors.brown),
                  _buildSoilMetric('আর্দ্রতা', '${soilAnalysis['moisture']}%', Icons.opacity, Colors.lightBlue),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSoilMetric(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.all(4),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, size: 24, color: color),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendAnalysisSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '৩-বছরের প্রবণতা বিশ্লেষণ',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        SizedBox(height: 15),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.trending_up, color: Colors.green),
                title: Text('ফসলের উৎপাদন বৃদ্ধি'),
                subtitle: Text('গড় বার্ষিক বৃদ্ধি: ১২%'),
              ),
              ListTile(
                leading: Icon(Icons.eco, color: Colors.orange),
                title: Text('মাটির গুণাগুণ উন্নতি'),
                subtitle: Text('জৈব পদার্থ বৃদ্ধি: ০.৫% বার্ষিক'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEducationalSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'কৃষি পরামর্শ',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        SizedBox(height: 15),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.school, color: Colors.purple),
                title: Text('উন্নত চাষ পদ্ধতি'),
                subtitle: Text('আধুনিক কৃষি প্রযুক্তি শিখুন'),
              ),
              ListTile(
                leading: Icon(Icons.health_and_safety, color: Colors.green),
                title: Text('ফসলের রোগ ব্যবস্থাপনা'),
                subtitle: Text('রোগ চেনা ও প্রতিরোধ'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}