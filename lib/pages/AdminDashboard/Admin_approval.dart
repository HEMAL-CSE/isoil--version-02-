import 'package:flutter/material.dart';
import 'package:krishimanage/models/admin_models.dart';
import 'package:krishimanage/pages/AdminDashboard/admin_ui_helpers.dart';
import 'package:krishimanage/services/admin_api_service.dart';

class AdminApproval extends StatefulWidget {
  const AdminApproval({super.key});

  @override
  State<AdminApproval> createState() => _AdminApprovalState();
}

class _AdminApprovalState extends State<AdminApproval> {
  final TextEditingController _searchController = TextEditingController();
  List<AdminUser> _allFarmers = [];
  List<AdminUser> _filteredFarmers = [];
  bool _isLoading = true;
  String? _errorMessage;
  final Set<int> _processingIds = {};

  @override
  void initState() {
    super.initState();
    _fetchNotApprovedFarmers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchNotApprovedFarmers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final users = await AdminApiService.fetchUsers(
        role: 'FARMER',
        approved: false,
      );
      if (!mounted) return;
      setState(() {
        _allFarmers = users;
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
        _isLoading = false;
        _errorMessage = e.toString();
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
          (u.address?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  Future<void> _handleApproval(AdminUser farmer, bool approve) async {
    if (!approve) {
      final confirmed = await showAdminConfirmDialog(
        context,
        title: 'অনুরোধ বাতিল করুন',
        message: 'আপনি কি ${farmer.name} এর অনুরোধ বাতিল করতে চান?',
        confirmLabel: 'বাতিল করুন',
      );
      if (!confirmed) return;
    }

    setState(() => _processingIds.add(farmer.id));
    try {
      if (approve) {
        await AdminApiService.approveUserTyped(farmer.id);
      } else {
        await AdminApiService.revokeUserTyped(farmer.id);
      }
      if (!mounted) return;
      setState(() {
        _processingIds.remove(farmer.id);
        _allFarmers.removeWhere((u) => u.id == farmer.id);
        _applyFilter();
      });
      showAdminSnackBar(
        context,
        approve
            ? '${farmer.name} অনুমোদিত হয়েছেন'
            : '${farmer.name} এর অনুরোধ বাতিল হয়েছে',
        backgroundColor: approve ? Colors.green : Colors.orange,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _processingIds.remove(farmer.id));
      await handleAdminError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: const Text(
          'কৃষক অনুরোধ তালিকা',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchNotApprovedFarmers,
            tooltip: 'রিফ্রেশ',
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              children: [
                AdminSearchField(
                  controller: _searchController,
                  hintText: 'নাম, ইমেইল বা ফোন দিয়ে খুঁজুন...',
                  onChanged: (_) => setState(_applyFilter),
                  onClear: () {
                    _searchController.clear();
                    setState(_applyFilter);
                  },
                ),
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: Colors.green),
                        )
                      : _errorMessage != null
                          ? AdminErrorState(
                              message: _errorMessage!,
                              onRetry: _fetchNotApprovedFarmers,
                            )
                          : _filteredFarmers.isEmpty
                              ? const AdminEmptyState(
                                  icon: Icons.verified_user_outlined,
                                  title: 'কোনো অপেক্ষমাণ কৃষক অনুরোধ নেই',
                                )
                              : RefreshIndicator(
                                  onRefresh: _fetchNotApprovedFarmers,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.fromLTRB(
                                        16, 8, 16, 20),
                                    itemCount: _filteredFarmers.length,
                                    itemBuilder: (context, index) {
                                      final farmer = _filteredFarmers[index];
                                      final isBusy =
                                          _processingIds.contains(farmer.id);
                                      return Card(
                                        elevation: 2,
                                        margin:
                                            const EdgeInsets.only(bottom: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      farmer.name.isNotEmpty
                                                          ? farmer.name
                                                          : 'নাম নেই',
                                                      style: const TextStyle(
                                                        fontSize: 17,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.info_outline,
                                                      color: Colors.blueGrey,
                                                    ),
                                                    onPressed: () =>
                                                        showAdminUserDetailSheet(
                                                      context,
                                                      farmer.id,
                                                    ),
                                                    tooltip: 'বিস্তারিত',
                                                  ),
                                                ],
                                              ),
                                              const Divider(height: 14),
                                              AdminDetailRow(
                                                  label: 'ইমেইল',
                                                  value: farmer.email),
                                              AdminDetailRow(
                                                  label: 'ফোন',
                                                  value: farmer.phoneNumber ??
                                                      'নেই'),
                                              AdminDetailRow(
                                                  label: 'ঠিকানা',
                                                  value: farmer.address ??
                                                      farmer.district ??
                                                      'নেই'),
                                              if (farmer.landArea != null)
                                                AdminDetailRow(
                                                    label: 'জমি',
                                                    value:
                                                        '${farmer.landArea}'),
                                              const SizedBox(height: 14),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: OutlinedButton.icon(
                                                      style: OutlinedButton
                                                          .styleFrom(
                                                        minimumSize:
                                                            const Size(0, 46),
                                                      ),
                                                      onPressed: isBusy
                                                          ? null
                                                          : () =>
                                                              _handleApproval(
                                                                farmer,
                                                                false,
                                                              ),
                                                      icon: const Icon(
                                                          Icons.close,
                                                          color: Colors.red),
                                                      label: const Text(
                                                        'বাতিল',
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                            color: Colors.red),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: ElevatedButton.icon(
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        backgroundColor:
                                                            Colors.green,
                                                        foregroundColor:
                                                            Colors.white,
                                                        minimumSize:
                                                            const Size(0, 46),
                                                      ),
                                                      onPressed: isBusy
                                                          ? null
                                                          : () =>
                                                              _handleApproval(
                                                                farmer,
                                                                true,
                                                              ),
                                                      icon: isBusy
                                                          ? const SizedBox(
                                                              width: 16,
                                                              height: 16,
                                                              child:
                                                                  CircularProgressIndicator(
                                                                strokeWidth: 2,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                            )
                                                          : const Icon(
                                                              Icons.check),
                                                      label: const Text(
                                                        'অনুমোদন',
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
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
