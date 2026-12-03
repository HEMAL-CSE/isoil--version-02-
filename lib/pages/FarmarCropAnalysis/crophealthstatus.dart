import 'package:flutter/material.dart';

class CropStatusPage extends StatefulWidget {
  @override
  _CropStatusPageState createState() => _CropStatusPageState();
}

class _CropStatusPageState extends State<CropStatusPage> {
  // Sample crop data with detailed health specifications
  final List<Map<String, dynamic>> cropStatusData = [
    {
      'cropName': 'ধান',
      'cropType': 'বোরো ধান',
      'fieldNumber': 'জমি ১',
      'area': '২.৫ একর',
      'plantingDate': '১৫ জানুয়ারি ২০২৪',
      'currentStage': 'ফুল আসা পর্যায়',
      'overallHealth': 85,
      'healthStatus': 'ভালো',
      'color': Color(0xFF4CAF50),
      'icon': Icons.agriculture,
      'specifications': [
        {
          'title': 'বৃদ্ধির হার',
          'value': '৮৫%',
          'status': 'অত্যন্ত ভালো',
          'icon': Icons.trending_up,
          'color': Colors.green,
        },
        {
          'title': 'পাতার রং',
          'value': 'সবুজ',
          'status': 'সুস্থ',
          'icon': Icons.grass,
          'color': Colors.lightGreen,
        },
        {
          'title': 'কাণ্ডের শক্তি',
          'value': 'শক্ত',
          'status': 'ভালো',
          'icon': Icons.nature,
          'color': Colors.brown,
        },
        {
          'title': 'ফুল/মঞ্জরি',
          'value': 'সক্রিয়',
          'status': 'সুস্থ',
          'icon': Icons.local_florist,
          'color': Colors.pink,
        },
      ],
      'issues': [
        'হালকা পোকামাকড়ের আক্রমণ',
        'পানির মাত্রা মনিটরিং প্রয়োজন'
      ],
      'recommendations': [
        'সপ্তাহে ২ বার সেচ দিন',
        'জৈব কীটনাশক স্প্রে করুন'
      ]
    },
    {
      'cropName': 'গম',
      'cropType': 'শীতকালীন গম',
      'fieldNumber': 'জমি ২',
      'area': '১.৮ একর',
      'plantingDate': '২০ নভেম্বর ২০২৩',
      'currentStage': 'দানা গঠন পর্যায়',
      'overallHealth': 72,
      'healthStatus': 'মধ্যম',
      'color': Color(0xFFFF9800),
      'icon': Icons.grain,
      'specifications': [
        {
          'title': 'বৃদ্ধির হার',
          'value': '৭২%',
          'status': 'মধ্যম',
          'icon': Icons.trending_flat,
          'color': Colors.orange,
        },
        {
          'title': 'পাতার রং',
          'value': 'হলদেটে সবুজ',
          'status': 'সতর্কতা',
          'icon': Icons.grass,
          'color': Colors.amber,
        },
        {
          'title': 'কাণ্ডের শক্তি',
          'value': 'মধ্যম',
          'status': 'সাধারণ',
          'icon': Icons.nature,
          'color': Colors.brown,
        },
        {
          'title': 'দানা গঠন',
          'value': 'চলমান',
          'status': 'ভালো',
          'icon': Icons.eco,
          'color': Colors.green,
        },
      ],
      'issues': [
        'নাইট্রোজেনের অভাব',
        'হলদেপনা রোগের লক্ষণ'
      ],
      'recommendations': [
        'ইউরিয়া সার প্রয়োগ করুন',
        'মাটির pH পরীক্ষা করুন'
      ]
    },
    {
      'cropName': 'আলু',
      'cropType': 'রবি আলু',
      'fieldNumber': 'জমি ৩',
      'area': '০.৯ একর',
      'plantingDate': '১০ ডিসেম্বর ২০২৩',
      'currentStage': 'কন্দ গঠন পর্যায়',
      'overallHealth': 90,
      'healthStatus': 'অত্যন্ত ভালো',
      'color': Color(0xFF2196F3),
      'icon': Icons.agriculture,
      'specifications': [
        {
          'title': 'বৃদ্ধির হার',
          'value': '৯০%',
          'status': 'অত্যন্ত ভালো',
          'icon': Icons.trending_up,
          'color': Colors.green,
        },
        {
          'title': 'পাতার রং',
          'value': 'গাঢ় সবুজ',
          'status': 'সুস্থ',
          'icon': Icons.grass,
          'color': Colors.lightGreen,
        },
        {
          'title': 'গাছের উচ্চতা',
          'value': 'সঠিক',
          'status': 'ভালো',
          'icon': Icons.height,
          'color': Colors.blue,
        },
        {
          'title': 'কন্দ উন্নয়ন',
          'value': 'দ্রুত',
          'status': 'অত্যন্ত ভালো',
          'icon': Icons.spa,
          'color': Colors.purple,
        },
      ],
      'issues': [
        'কোনো বড় সমস্যা নেই'
      ],
      'recommendations': [
        'নিয়মিত পানি দিতে থাকুন',
        'ফসফরাস সার বজায় রাখুন'
      ]
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          'ফসলের অবস্থা',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Color(0xFF4CAF50),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Card
            _buildSummaryCard(),

            SizedBox(height: 20),

            // Health Status Title
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'বিস্তারিত ফসলের স্বাস্থ্য',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ),

            SizedBox(height: 15),

            // Crop Status Cards
            ...cropStatusData.map((crop) => _buildCropStatusCard(crop)).toList(),

            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    int totalCrops = cropStatusData.length;
    double averageHealth = cropStatusData
        .map((crop) => crop['overallHealth'])
        .reduce((a, b) => a + b) / totalCrops;

    int healthyCrops = cropStatusData
        .where((crop) => crop['overallHealth'] >= 80)
        .length;

    int warningCrops = cropStatusData
        .where((crop) => crop['overallHealth'] >= 60 && crop['overallHealth'] < 80)
        .length;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4CAF50), Color(0xFF45a049)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryItem('মোট ফসল', '$totalCropsটি', Icons.agriculture),
              _buildSummaryItem('স্বাস্থ্যকর', '$healthyCropsটি', Icons.health_and_safety),
              _buildSummaryItem('সতর্কতা', '$warningCropsটি', Icons.warning),
            ],
          ),
          SizedBox(height: 15),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'গড় স্বাস্থ্য: ${averageHealth.toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: Colors.white),
        ),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildCropStatusCard(Map<String, dynamic> crop) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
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
          // Header Section
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: crop['color'].withValues(alpha: 0.1),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: crop['color'].withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(crop['icon'], color: crop['color'], size: 30),
                ),
                SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        crop['cropName'],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      Text(
                        '${crop['cropType']} • ${crop['fieldNumber']} • ${crop['area']}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        'রোপণ: ${crop['plantingDate']}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getHealthColor(crop['overallHealth']).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    crop['healthStatus'],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _getHealthColor(crop['overallHealth']),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Health Progress Bar
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'সামগ্রিক স্বাস্থ্য',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    Text(
                      '${crop['overallHealth']}%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _getHealthColor(crop['overallHealth']),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Container(
                  height: 8,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: crop['overallHealth'] / 100,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _getHealthColor(crop['overallHealth']),
                            _getHealthColor(crop['overallHealth']).withValues(alpha: 0.7),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'বর্তমান পর্যায়: ${crop['currentStage']}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),

          // Specifications Grid
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'স্বাস্থ্য স্পেসিফিকেশন:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
          ),
          SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.5,
              ),
              itemCount: crop['specifications'].length,
              itemBuilder: (context, index) {
                var spec = crop['specifications'][index];
                return _buildSpecificationCard(spec);
              },
            ),
          ),

          // Issues and Recommendations
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                // Issues
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.withValues(alpha: 0.1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.warning, size: 16, color: Colors.red),
                            SizedBox(width: 5),
                            Text(
                              'সমস্যা',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        ...(crop['issues'] as List<String>).map((issue) =>
                            Padding(
                              padding: EdgeInsets.only(bottom: 4),
                              child: Text(
                                '• $issue',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[700],
                                ),
                              ),
                            )
                        ).toList(),
                      ],
                    ),
                  ),
                ),

                SizedBox(width: 10),

                // Recommendations
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.green.withValues(alpha: 0.1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.lightbulb, size: 16, color: Colors.green),
                            SizedBox(width: 5),
                            Text(
                              'সুপারিশ',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        ...(crop['recommendations'] as List<String>).map((rec) =>
                            Padding(
                              padding: EdgeInsets.only(bottom: 4),
                              child: Text(
                                '• $rec',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[700],
                                ),
                              ),
                            )
                        ).toList(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecificationCard(Map<String, dynamic> spec) {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: spec['color'].withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: spec['color'].withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: spec['color'].withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(spec['icon'], size: 16, color: spec['color']),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  spec['title'],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  spec['value'],
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: spec['color'],
                  ),
                ),
                Text(
                  spec['status'],
                  style: TextStyle(
                    fontSize: 10,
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

  Color _getHealthColor(int health) {
    if (health >= 80) return Colors.green;
    if (health >= 60) return Colors.orange;
    return Colors.red;
  }
}