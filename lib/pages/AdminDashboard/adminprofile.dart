import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AgriOfficerProfilePage extends StatefulWidget {
  const AgriOfficerProfilePage({Key? key}) : super(key: key);

  @override
  State<AgriOfficerProfilePage> createState() => _AgriOfficerProfilePageState();
}

class _AgriOfficerProfilePageState extends State<AgriOfficerProfilePage> {
  Map<String, dynamic>? farmerData;
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchFarmerProfile();
  }

  Future<void> _fetchFarmerProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');
      print(userId);
      if (userId == null) {
        setState(() {
          isLoading = false;
          errorMessage = 'শেয়ার্ড প্রেফারেন্সে ইউজার আইডি পাওয়া যায়নি';
        });
        return;
      }

      final response = await http.get(
        Uri.parse('http://68.178.163.174:8080/adviser/user/$userId'),
      );

      print(response.statusCode);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data);
        setState(() {
          farmerData = data;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          errorMessage = 'প্রোফাইল লোড করতে ব্যর্থ: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'ত্রুটি: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('কৃষি পরামর্শক প্রোফাইল'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: (){
              Navigator.pushNamed(context, '/settings');
            },
            tooltip: 'সেটিংস',
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _fetchFarmerProfile,
        backgroundColor: Colors.green,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'লোড হচ্ছে...',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      );
    }

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              errorMessage,
              style: const TextStyle(color: Colors.red, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _fetchFarmerProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('আবার চেষ্টা করুন'),
            ),
          ],
        ),
      );
    }

    if (farmerData == null) {
      return const Center(
        child: Text('প্রোফাইল ডেটা পাওয়া যায়নি'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProfileCard(),
          const SizedBox(height: 20),
          const SizedBox(height: 20),
          _buildFarmInfoCard(),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.person, color: Colors.green),
                SizedBox(width: 8),
                Text(
                  'ব্যক্তিগত তথ্য',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow('ব্যবহারকারীর নাম', farmerData!['username']?.toString() ?? 'নেই'),
            _buildInfoRow('ইমেইল', farmerData!['email']?.toString() ?? 'নেই'),
            _buildInfoRow('ফোন নম্বর', farmerData!['phoneNumber']?.toString() ?? 'নেই'),
          ],
        ),
      ),
    );
  }

  Widget _buildFarmInfoCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.agriculture, color: Colors.green),
                SizedBox(width: 8),
                Text(
                  'কৃষি তথ্য',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow('শিক্ষাগত যোগ্যতা', '${farmerData!['degree']?.toString() ?? 'নেই'}'),
            _buildInfoRow('অভিজ্ঞতা', '${farmerData!['experience']?.toString() ?? 'নেই'} বছর'),
            _buildInfoRow('সংস্থা/কর্মস্থল', farmerData!['orgName']?.toString() ?? 'নেই'),
            _buildInfoRow('বিশেষজ্ঞতা ক্ষেত্র', farmerData!['expertize']?.toString() ?? 'নেই'),
            _buildInfoRow('বসর্বোচ্চ কৃষক সংখ্যা', farmerData!['farmerNumber']?.toString() ?? 'নেই'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
                fontSize: 15,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openMap() {
    // You can implement map opening functionality here
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('মানচিত্র খোলা হচ্ছে...'),
        backgroundColor: Colors.green,
      ),
    );
  }
}