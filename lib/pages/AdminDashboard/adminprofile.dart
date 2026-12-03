import 'package:flutter/material.dart';
import 'package:krishimanage/models/admin_models.dart';
import 'package:krishimanage/pages/AdminDashboard/admin_ui_helpers.dart';
import 'package:krishimanage/services/admin_api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AgriOfficerProfilePage extends StatefulWidget {
  const AgriOfficerProfilePage({super.key});

  @override
  State<AgriOfficerProfilePage> createState() => _AgriOfficerProfilePageState();
}

class _AgriOfficerProfilePageState extends State<AgriOfficerProfilePage> {
  AdminUser? _profile;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      AdminUser data;
      try {
        data = await AdminApiService.fetchMyProfile();
      } catch (e) {
        if (e is AdminApiException && e.isUnauthorized) rethrow;
        final prefs = await SharedPreferences.getInstance();
        final userIdStr = prefs.getString('user_id');
        final userId = userIdStr != null ? int.tryParse(userIdStr) : null;
        if (userId != null) {
          data = await AdminApiService.fetchUserById(userId);
        } else {
          rethrow;
        }
      }

      if (!mounted) return;
      setState(() {
        _profile = data;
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
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('অ্যাডমিন প্রোফাইল'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
            tooltip: 'সেটিংস',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => showAdminLogoutDialog(context),
            tooltip: 'লগআউট',
          ),
        ],
      ),
      body: SafeArea(child: _buildBody()),
      floatingActionButton: FloatingActionButton(
        onPressed: _fetchProfile,
        backgroundColor: Colors.green,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('লোড হচ্ছে...', style: TextStyle(fontSize: 16)),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return AdminErrorState(
        message: _errorMessage!,
        onRetry: _fetchProfile,
      );
    }

    final user = _profile;
    if (user == null) {
      return const AdminEmptyState(
        icon: Icons.person_off,
        title: 'প্রোফাইল ডেটা পাওয়া যায়নি',
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchProfile,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor:
                              Colors.green.withValues(alpha: 0.14),
                          child: Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : 'A',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name.isNotEmpty ? user.name : 'নাম নেই',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  Chip(
                                    label: Text(user.role),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  Chip(
                                    label: Text(
                                      user.approved
                                          ? 'অনুমোদিত'
                                          : 'অপেক্ষমাণ',
                                      style: TextStyle(
                                        color: user.approved
                                            ? Colors.green[800]
                                            : Colors.orange[800],
                                      ),
                                    ),
                                    backgroundColor: user.approved
                                        ? Colors.green[50]
                                        : Colors.orange[50],
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 2,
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
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        AdminDetailRow(
                          label: 'ব্যবহারকারীর নাম',
                          value: user.name.isNotEmpty ? user.name : 'নেই',
                        ),
                        AdminDetailRow(label: 'ইমেইল', value: user.email),
                        AdminDetailRow(
                          label: 'ফোন নম্বর',
                          value: user.phoneNumber ?? 'নেই',
                        ),
                        AdminDetailRow(label: 'ভূমিকা', value: user.role),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 2,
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
                            Icon(Icons.location_city, color: Colors.green),
                            SizedBox(width: 8),
                            Text(
                              'অতিরিক্ত তথ্য',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        AdminDetailRow(
                          label: 'বিশেষজ্ঞতা',
                          value: user.specialization ?? 'নেই',
                        ),
                        AdminDetailRow(
                          label: 'অভিজ্ঞতা',
                          value: user.experience ?? 'নেই',
                        ),
                        AdminDetailRow(
                          label: 'ঠিকানা',
                          value: user.address ?? 'নেই',
                        ),
                        AdminDetailRow(
                          label: 'জেলা',
                          value: user.district ?? 'নেই',
                        ),
                        AdminDetailRow(
                          label: 'উপজেলা',
                          value: user.upazila ?? 'নেই',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
