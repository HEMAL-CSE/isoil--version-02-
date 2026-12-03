import 'package:flutter/material.dart';
import 'package:krishimanage/models/admin_models.dart';
import 'package:krishimanage/pages/AdminDashboard/admin_ui_helpers.dart';
import 'package:krishimanage/services/admin_api_service.dart';

class AllFarmersPage extends StatefulWidget {
  const AllFarmersPage({super.key});

  @override
  State<AllFarmersPage> createState() => _AllFarmersPageState();
}

class _AllFarmersPageState extends State<AllFarmersPage> {
  final TextEditingController _searchController = TextEditingController();
  List<AdminUser> _allFarmers = [];
  List<AdminUser> _filteredFarmers = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    fetchFarmers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> fetchFarmers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await AdminApiService.fetchUsers(
        role: 'FARMER',
        approved: true,
      );
      if (!mounted) return;
      setState(() {
        _allFarmers = data;
        _applyFilter();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (e is AdminApiException && e.isUnauthorized) {
        await handleAdminError(context, e);
        return;
      }
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _applyFilter() {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) {
      _filteredFarmers = List.from(_allFarmers);
      return;
    }
    _filteredFarmers = _allFarmers.where((u) {
      return u.name.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          (u.phoneNumber?.toLowerCase().contains(q) ?? false) ||
          (u.groupName?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  Future<void> _handleAction(AdminUser farmer, String action) async {
    if (action == 'detail') {
      await showAdminUserDetailSheet(context, farmer.id);
      return;
    }

    if (action == 'revoke') {
      final confirmed = await showAdminConfirmDialog(
        context,
        title: 'অনুমোদন বাতিল',
        message: 'আপনি কি ${farmer.name} এর অনুমোদন বাতিল করতে চান?',
        confirmLabel: 'বাতিল করুন',
        confirmColor: Colors.orange,
      );
      if (!confirmed) return;
      try {
        await AdminApiService.revokeUserTyped(farmer.id);
        if (!mounted) return;
        setState(() {
          _allFarmers.removeWhere((u) => u.id == farmer.id);
          _applyFilter();
        });
        showAdminSnackBar(context, '${farmer.name} এর অনুমোদন বাতিল হয়েছে',
            backgroundColor: Colors.orange);
      } catch (e) {
        if (mounted) await handleAdminError(context, e);
      }
      return;
    }

    if (action == 'reset') {
      final confirmed = await showAdminConfirmDialog(
        context,
        title: 'পাসওয়ার্ড রিসেট',
        message: '${farmer.name} এর জন্য নতুন অস্থায়ী পাসওয়ার্ড তৈরি করতে চান?',
        confirmLabel: 'রিসেট করুন',
        confirmColor: Colors.blue,
      );
      if (!confirmed) return;
      try {
        final res = await AdminApiService.resetUserPasswordTyped(farmer.id);
        if (mounted) await showPasswordResetDialog(context, res);
      } catch (e) {
        if (mounted) await handleAdminError(context, e);
      }
      return;
    }

    if (action == 'delete') {
      final confirmed = await showAdminConfirmDialog(
        context,
        title: 'কৃষক মুছুন',
        message: 'আপনি কি ${farmer.name} কে স্থায়ীভাবে মুছে ফেলতে চান?',
        confirmLabel: 'মুছুন',
      );
      if (!confirmed) return;
      try {
        await AdminApiService.deleteUser(farmer.id);
        if (!mounted) return;
        setState(() {
          _allFarmers.removeWhere((u) => u.id == farmer.id);
          _applyFilter();
        });
        showAdminSnackBar(context, '${farmer.name} মুছে ফেলা হয়েছে');
      } catch (e) {
        if (mounted) await handleAdminError(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        title: const Text('সকল কৃষক'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchFarmers,
            tooltip: 'রিফ্রেশ',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        onPressed: () async {
          final created = await showAdminCreateUserDialog(
            context,
            defaultRole: 'FARMER',
          );
          if (created != null && mounted) {
            showAdminSnackBar(context, '${created.name} তৈরি হয়েছে');
            await fetchFarmers();
          }
        },
        icon: const Icon(Icons.person_add),
        label: const Text('নতুন কৃষক'),
      ),
      body: SafeArea(
        child: Container(
          color: const Color(0xFFF8F9FA),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                children: [
                  AdminSearchField(
                    controller: _searchController,
                    hintText: 'নাম, ইমেইল, ফোন বা গ্রুপ খুঁজুন...',
                    onChanged: (_) => setState(_applyFilter),
                    onClear: () {
                      _searchController.clear();
                      setState(_applyFilter);
                    },
                  ),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _errorMessage != null
                            ? AdminErrorState(
                                message: _errorMessage!,
                                onRetry: fetchFarmers,
                              )
                            : _filteredFarmers.isEmpty
                                ? const AdminEmptyState(
                                    icon: Icons.people_outline,
                                    title: 'কোনো কৃষক পাওয়া যায়নি',
                                  )
                                : RefreshIndicator(
                                    onRefresh: fetchFarmers,
                                    child: ListView.builder(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      padding: const EdgeInsets.fromLTRB(
                                          16, 4, 16, 88),
                                      itemCount: _filteredFarmers.length + 1,
                                      itemBuilder: (context, index) {
                                        if (index == 0) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 8, top: 4),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    'কৃষকদের তালিকা',
                                                    style: TextStyle(
                                                      fontSize: 17,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.green[900],
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                Chip(
                                                  avatar: const Icon(
                                                    Icons.people,
                                                    size: 16,
                                                    color: Colors.green,
                                                  ),
                                                  label: Text(
                                                    '${_filteredFarmers.length}',
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.green,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }
                                        return _buildFarmerCard(
                                            _filteredFarmers[index - 1]);
                                      },
                                    ),
                                  ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFarmerCard(AdminUser farmer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => showAdminUserDetailSheet(context, farmer.id),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      farmer.name.isNotEmpty ? farmer.name : 'নাম নেই',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (val) => _handleAction(farmer, val),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'detail',
                        child: Text('বিস্তারিত দেখুন'),
                      ),
                      PopupMenuItem(
                        value: 'reset',
                        child: Text('পাসওয়ার্ড রিসেট'),
                      ),
                      PopupMenuItem(
                        value: 'revoke',
                        child: Text('অনুমোদন বাতিল'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child:
                            Text('মুছুন', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 12),
              _buildInfoRow(Icons.email, 'ইমেইল:', farmer.email),
              _buildInfoRow(
                  Icons.phone, 'মোবাইল:', farmer.phoneNumber ?? 'নেই'),
              _buildInfoRow(
                  Icons.group, 'গ্রুপ:', farmer.groupName ?? 'নেই'),
              _buildInfoRow(
                  Icons.location_on, 'ঠিকানা:', farmer.address ?? 'নেই'),
              _buildInfoRow(Icons.landscape, 'জমির পরিমাণ:',
                  farmer.landArea?.toString() ?? '0'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Flexible(
            flex: 2,
            fit: FlexFit.tight,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            flex: 3,
            fit: FlexFit.tight,
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }
}
