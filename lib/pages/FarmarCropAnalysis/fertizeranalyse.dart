import 'package:flutter/material.dart';

class CropAnalysisPage extends StatefulWidget {
  @override
  _CropAnalysisPageState createState() => _CropAnalysisPageState();
}

class _CropAnalysisPageState extends State<CropAnalysisPage> {
  String? _expandedCard;

  final Map<String, Map<String, dynamic>> _analysisData = {
    'growth': {
      'title': 'বৃদ্ধির হার',
      'before': 35.0,
      'after': 78.0,
      'unit': '%',
      'icon': Icons.trending_up,
      'color': Colors.blue,
      'description': 'ফসলের বৃদ্ধির হার দেখায় কত দ্রুত ফসল বাড়ছে। বেশি শতকরা মান',
      'details': {
        'সার পূর্ব': 'ধীর গতির বৃদ্ধি, পর্যাপ্ত পুষ্টির অভাব',
        'সার পরে': 'দ্রুত বৃদ্ধি, পর্যাপ্ত পুষ্টি সরবরাহ',
      }
    },
    'health': {
      'title': 'স্বাস্থ্য অবস্থা',
      'before': 4.2,
      'after': 8.7,
      'unit': '/১০',
      'icon': Icons.health_and_safety,
      'color': Colors.green,
      'description': 'ফসলের সামগ্রিক স্বাস্থ্য অবস্থা। ১০ এর মধ্যে রেটিং, যেখানে ১০ সর্বোচ্চ স্বাস্থ্যকর অবস্থা।',
      'details': {
        'সার পূর্ব': 'গাছ দুর্বল, পাতায় রং ফ্যাকাশে',
        'সার পরে': 'গাছ সবল, পাতায় গাঢ় সবুজ রং',
      }
    },
    'yield': {
      'title': 'উৎপাদন পূর্বাভাস',
      'before': 1200.0,
      'after': 3200.0,
      'unit': 'কেজি/হেক্টর',
      'icon': Icons.agriculture,
      'color': Colors.orange,
      'description': 'প্রতি হেক্টরে কত কেজি ফসল উৎপাদন হতে পারে তার পূর্বাভাস।',
      'details': {
        'সার পূর্ব': 'স্বল্প উৎপাদন, অর্থনৈতিকভাবে লাভজনক নয়',
        'সার পরে': 'উচ্চ উৎপাদন, ভালো লাভের সম্ভাবনা',
      }
    },
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Crop Info Card
            _buildCropInfo(),
            SizedBox(height: 20),

            // Analysis Cards
            ..._analysisData.entries.map((entry) =>
                Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: _buildAnalysisCard(entry.key, entry.value),
                )
            ),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Row(
        children: [
          // Icon(Icons.analytics, size: 24),
          SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ফসল বিশ্লেষণ',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'সার প্রয়োগের প্রভাব',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
      backgroundColor: Colors.green,
      elevation: 0,
    );
  }

  Widget _buildCropInfo() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.green[50]!, Colors.blue[50]!],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(Icons.agriculture, color: Colors.green, size: 32),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ধান (ব্রি ধান-২৯)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[800],
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'জমি: ১ হেক্টর | সার: ইউরিয়া, টিএসপি, এমওপি',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnalysisCard(String key, Map<String, dynamic> data) {
    bool isExpanded = _expandedCard == key;

    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: Card(
        elevation: isExpanded ? 6 : 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                data['color'].withValues(alpha: 0.05),
                data['color'].withValues(alpha: 0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                setState(() {
                  _expandedCard = _expandedCard == key ? null : key;
                });
              },
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: data['color'].withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(data['icon'], color: data['color'], size: 20),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            data['title'],
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                        ),
                        Icon(
                          isExpanded ? Icons.expand_less : Icons.expand_more,
                          color: Colors.grey[600],
                        ),
                      ],
                    ),
                    SizedBox(height: 16),

                    // Chart
                    _buildMiniChart(data['before'], data['after'], data['color']),
                    SizedBox(height: 16),

                    // Values
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildValueBox(
                          'সার পূর্ব',
                          data['before'],
                          data['unit'],
                          Colors.red[400]!,
                        ),
                        _buildValueBox(
                          'সার পরে',
                          data['after'],
                          data['unit'],
                          Colors.green[400]!,
                        ),
                      ],
                    ),

                    // Expanded Details
                    if (isExpanded) ...[
                      SizedBox(height: 20),
                      Divider(color: Colors.grey[300]),
                      SizedBox(height: 16),

                      // Description
                      Text(
                        'ব্যাখ্যা:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        data['description'],
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 16),

                      // Details
                      _buildDetailItem('সার পূর্বের অবস্থা:', data['details']['সার পূর্ব']!),
                      SizedBox(height: 8),
                      _buildDetailItem('সার পরের অবস্থা:', data['details']['সার পরে']!),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniChart(double before, double after, Color color) {
    double maxValue = [before, after].reduce((a, b) => a > b ? a : b);

    return Container(
      height: 60,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  before.toInt().toString(),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                SizedBox(height: 4),
                Expanded(
                  child: Container(
                    width: 30,
                    decoration: BoxDecoration(
                      color: Colors.red[400],
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                    height: (before / maxValue) * 40,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  after.toInt().toString(),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                SizedBox(height: 4),
                Expanded(
                  child: Container(
                    width: 30,
                    decoration: BoxDecoration(
                      color: Colors.green[400],
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                    height: (after / maxValue) * 40,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValueBox(String label, double value, String unit, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: 4),
              Text(
                '${value.toInt()} $unit',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailItem(String title, String description) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, size: 8, color: Colors.green),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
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