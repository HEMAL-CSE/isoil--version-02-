import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AllAdvisersPage extends StatefulWidget {
  const AllAdvisersPage({Key? key}) : super(key: key);

  @override
  _AllAdvisersPageState createState() => _AllAdvisersPageState();
}

class _AllAdvisersPageState extends State<AllAdvisersPage> {
  List<dynamic> advisers = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchAdvisers();
  }

  Future<void> fetchAdvisers() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = '';
      });

      final response = await http.get(
        Uri.parse('http://68.178.163.174:8080/adviser/approved'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          advisers = data is List ? data : [];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'ডেটা লোড করতে সমস্যা হয়েছে (স্ট্যাটাস: ${response.statusCode})';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'নেটওয়ার্ক ত্রুটি: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF4CAF50),
        title: Text('সকল কৃষি পরামর্শক'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: fetchAdvisers,
          ),
        ],
      ),
      body: Container(
        color: Color(0xFFF8F9FA),
        child: isLoading
            ? Center(child: CircularProgressIndicator())
            : errorMessage.isNotEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error, color: Colors.red, size: 50),
              SizedBox(height: 20),
              Text(
                errorMessage,
                style: TextStyle(fontSize: 16, color: Colors.red),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: fetchAdvisers,
                child: Text('আবার চেষ্টা করুন'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF4CAF50),
                ),
              ),
            ],
          ),
        )
            : advisers.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.agriculture_outlined, size: 60, color: Colors.grey),
              SizedBox(height: 20),
              Text(
                'কোনো পরামর্শক পাওয়া যায়নি',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ],
          ),
        )
            : Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'মোট পরামর্শক: ${advisers.length}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange[900],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.agriculture, size: 16, color: Colors.orange),
                        SizedBox(width: 5),
                        Text(
                          advisers.length.toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.only(bottom: 20),
                itemCount: advisers.length,
                itemBuilder: (context, index) {
                  final adviser = advisers[index];
                  return _buildAdviserCard(adviser, index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdviserCard(Map<String, dynamic> adviser, int index) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    adviser['username']?.toString() ?? 'নাম নেই',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange[700],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            _buildInfoRow(Icons.email, 'ইমেইল:', adviser['email']?.toString() ?? 'নেই'),
            _buildInfoRow(Icons.phone, 'মোবাইল:', adviser['phoneNumber']?.toString() ?? 'নেই'),
            _buildInfoRow(Icons.school, 'ডিগ্রী:', adviser['degree']?.toString() ?? 'নেই'),
            _buildInfoRow(Icons.timelapse, 'অভিজ্ঞতা:', adviser['experience']?.toString() ?? '0'),
            _buildInfoRow(Icons.explore, 'বিশেষজ্ঞতা:', adviser['expertize']?.toString() ?? 'নেই'),
            _buildInfoRow(Icons.people, 'কৃষক সংখ্যা:', adviser['farmerNumber']?.toString() ?? '0'),
            _buildInfoRow(Icons.business, 'সংস্থা:', adviser['orgName']?.toString() ?? 'নেই'),
            _buildInfoRow(Icons.code, 'ইউজার কোড:', adviser['userCode']?.toString() ?? 'নেই'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              '$label ',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              value,
              style: TextStyle(
                color: Colors.grey[800],
              ),
            ),
          ),
        ],
      ),
    );
  }
}