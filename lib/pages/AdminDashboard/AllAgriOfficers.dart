import 'package:flutter/material.dart';
import 'package:krishimanage/models/admin_models.dart';
import 'package:krishimanage/pages/AdminDashboard/admin_ui_helpers.dart';
import 'package:krishimanage/services/admin_api_service.dart';

class AllAdvisersPage extends StatefulWidget {
  const AllAdvisersPage({super.key});

  @override
  State<AllAdvisersPage> createState() => _AllAdvisersPageState();
}

class _AllAdvisersPageState extends State<AllAdvisersPage> {
  final TextEditingController _searchController = TextEditingController();
  List<AdminUser> _allAdvisers = [];
  List<AdminUser> _filteredAdvisers = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    fetchAdvisers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> fetchAdvisers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await AdminApiService.fetchUsers(
        role: 'ADVISER',
        approved: true,
      );
      if (!mounted) return;
      setState(() {
        _allAdvisers = data;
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
      _filteredAdvisers = List.from(_allAdvisers);
      return;
    }
    _filteredAdvisers = _allAdvisers.where((u) {
      return u.name.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          (u.phoneNumber?.toLowerCase().contains(q) ?? false) ||
          (u.specialization?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  Future<void> _showAdviserDetail(AdminUser adviser) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: FutureBuilder<AdviserDetail>(
          future: AdminApiService.fetchAdviserDetail(adviser.id),
          builder: (ctx, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AdminSheetHandle(),
                    SizedBox(height: 16),
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('পরামর্শকের তথ্য লোড হচ্ছে...'),
                  ],
                ),
              );
            }
            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AdminSheetHandle(),
                    const SizedBox(height: 12),
                    Text(
                      snapshot.error.toString(),
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            final detail = snapshot.data!;
            final info = detail.adviser;
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.7,
              minChildSize: 0.45,
              maxChildSize: 0.92,
              builder: (_, controller) => ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  const AdminSheetHandle(),
                  const SizedBox(height: 14),
                  Text(
                    info.name.isNotEmpty ? info.name : adviser.name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${info.email} • ${info.phoneNumber ?? "নেই"}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  if (info.specialization != null) ...[
                    const SizedBox(height: 6),
                    Text('বিশেষজ্ঞতা: ${info.specialization}'),
                  ],
                  const Divider(height: 24),
                  Text(
                    'পরামর্শসমূহ (${detail.consultations.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (detail.consultations.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text('কোনো পরামর্শ পাওয়া যায়নি'),
                    )
                  else
                    ...detail.consultations.map(
                      (c) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(c.subject ?? 'বিষয় নেই'),
                          subtitle: Text(
                            'কৃষক: ${c.farmerName ?? "অজানা"}\n'
                            'অবস্থা: ${c.status ?? "N/A"}',
                          ),
                          isThreeLine: true,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleAction(AdminUser adviser, String action) async {
    if (action == 'detail') {
      await _showAdviserDetail(adviser);
      return;
    }

    if (action == 'revoke') {
      final confirmed = await showAdminConfirmDialog(
        context,
        title: 'অনুমোদন বাতিল',
        message: 'আপনি কি ${adviser.name} এর অনুমোদন বাতিল করতে চান?',
        confirmLabel: 'বাতিল করুন',
        confirmColor: Colors.orange,
      );
      if (!confirmed) return;
      try {
        await AdminApiService.revokeUserTyped(adviser.id);
        if (!mounted) return;
        setState(() {
          _allAdvisers.removeWhere((u) => u.id == adviser.id);
          _applyFilter();
        });
        showAdminSnackBar(context, '${adviser.name} এর অনুমোদন বাতিল হয়েছে',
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
        message: '${adviser.name} এর জন্য নতুন অস্থায়ী পাসওয়ার্ড তৈরি করতে চান?',
        confirmLabel: 'রিসেট করুন',
        confirmColor: Colors.blue,
      );
      if (!confirmed) return;
      try {
        final res = await AdminApiService.resetUserPasswordTyped(adviser.id);
        if (mounted) await showPasswordResetDialog(context, res);
      } catch (e) {
        if (mounted) await handleAdminError(context, e);
      }
      return;
    }

    if (action == 'delete') {
      final confirmed = await showAdminConfirmDialog(
        context,
        title: 'পরামর্শক মুছুন',
        message: 'আপনি কি ${adviser.name} কে স্থায়ীভাবে মুছে ফেলতে চান?',
        confirmLabel: 'মুছুন',
      );
      if (!confirmed) return;
      try {
        await AdminApiService.deleteUser(adviser.id);
        if (!mounted) return;
        setState(() {
          _allAdvisers.removeWhere((u) => u.id == adviser.id);
          _applyFilter();
        });
        showAdminSnackBar(context, '${adviser.name} মুছে ফেলা হয়েছে');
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
        title: const Text('সকল কৃষি পরামর্শক'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchAdvisers,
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
            defaultRole: 'ADVISER',
          );
          if (created != null && mounted) {
            showAdminSnackBar(context, '${created.name} তৈরি হয়েছে');
            await fetchAdvisers();
          }
        },
        icon: const Icon(Icons.person_add),
        label: const Text('নতুন পরামর্শক'),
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
                    hintText: 'নাম, ইমেইল বা বিশেষজ্ঞতা খুঁজুন...',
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
                                onRetry: fetchAdvisers,
                              )
                            : _filteredAdvisers.isEmpty
                                ? const AdminEmptyState(
                                    icon: Icons.agriculture_outlined,
                                    title: 'কোনো কৃষি পরামর্শক পাওয়া যায়নি',
                                  )
                                : RefreshIndicator(
                                    onRefresh: fetchAdvisers,
                                    child: ListView.builder(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      padding: const EdgeInsets.fromLTRB(
                                          16, 4, 16, 88),
                                      itemCount: _filteredAdvisers.length + 1,
                                      itemBuilder: (context, index) {
                                        if (index == 0) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 8, top: 4),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    'কৃষি পরামর্শকদের তালিকা',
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
                                                    Icons.agriculture,
                                                    size: 16,
                                                    color: Colors.orange,
                                                  ),
                                                  label: Text(
                                                    '${_filteredAdvisers.length}',
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.orange[700],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }
                                        return _buildAdviserCard(
                                            _filteredAdvisers[index - 1]);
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

  Widget _buildAdviserCard(AdminUser adviser) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showAdviserDetail(adviser),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      adviser.name.isNotEmpty ? adviser.name : 'নাম নেই',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (val) => _handleAction(adviser, val),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'detail',
                        child: Text('বিস্তারিত ও পরামর্শ'),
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
              _buildInfoRow(Icons.email, 'ইমেইল:', adviser.email),
              _buildInfoRow(
                  Icons.phone, 'মোবাইল:', adviser.phoneNumber ?? 'নেই'),
              _buildInfoRow(Icons.timelapse, 'অভিজ্ঞতা:',
                  adviser.experience ?? '0'),
              _buildInfoRow(Icons.explore, 'বিশেষজ্ঞতা:',
                  adviser.specialization ?? 'নেই'),
              _buildInfoRow(
                  Icons.location_on, 'ঠিকানা:', adviser.address ?? 'নেই'),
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
