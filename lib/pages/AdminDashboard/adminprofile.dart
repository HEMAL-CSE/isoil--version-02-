import 'package:flutter/material.dart';
import 'package:krishimanage/services/admin_api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AgriOfficerProfilePage extends StatefulWidget {
  const AgriOfficerProfilePage({super.key});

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
      setState(() {
        isLoading = true;
        errorMessage = '';
      });
      Map<String, dynamic> data = {};
      try {
        data = await AdminApiService.getMyProfile();
      } catch (_) {
        final prefs = await SharedPreferences.getInstance();
        final userIdStr = prefs.getString('user_id');
        final userId = userIdStr != null ? int.tryParse(userIdStr) : null;
        if (userId != null) {
          data = await AdminApiService.getUserById(userId);
        } else {
          rethrow;
        }
      }

      if (!mounted) return;
      setState(() {
        farmerData = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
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
            _buildInfoRow(
              'ব্যবহারকারীর নাম',
              farmerData!['name']?.toString() ??
                  farmerData!['username']?.toString() ??
                  'নেই',
            ),
            _buildInfoRow('ইমেইল', farmerData!['email']?.toString() ?? 'নেই'),
            _buildInfoRow('ফোন নম্বর', farmerData!['phoneNumber']?.toString() ?? 'নেই'),
            _buildInfoRow('ভূমিকা', farmerData!['role']?.toString() ?? 'নেই'),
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
            _buildInfoRow('বিশেষজ্ঞতা ক্ষেত্র', farmerData!['specialization']?.toString() ?? 'নেই'),
            _buildInfoRow('অভিজ্ঞতা', '${farmerData!['experience']?.toString() ?? 'নেই'} বছর'),
            _buildInfoRow('ঠিকানা', farmerData!['address']?.toString() ?? 'নেই'),
            _buildInfoRow('জেলা', farmerData!['district']?.toString() ?? 'নেই'),
            _buildInfoRow('উপজেলা', farmerData!['upazila']?.toString() ?? 'নেই'),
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
}