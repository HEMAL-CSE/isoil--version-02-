import 'package:flutter/material.dart';
import 'package:krishimanage/models/admin_models.dart';
import 'package:krishimanage/pages/AdminDashboard/admin_ui_helpers.dart';
import 'package:krishimanage/services/admin_api_service.dart';

class AgriOfficerApprove extends StatefulWidget {
  const AgriOfficerApprove({super.key});

  @override
  State<AgriOfficerApprove> createState() => _AgriOfficerApproveState();
}

class _AgriOfficerApproveState extends State<AgriOfficerApprove> {
  final TextEditingController _searchController = TextEditingController();
  List<AdminUser> _allAdvisers = [];
  List<AdminUser> _filteredAdvisers = [];
  bool _isLoading = true;
  String? _errorMessage;
  final Set<int> _processingIds = {};

  @override
  void initState() {
    super.initState();
    _fetchNotApprovedAdvisers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchNotApprovedAdvisers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final users = await AdminApiService.fetchUsers(
        role: 'ADVISER',
        approved: false,
      );
      if (!mounted) return;
      setState(() {
        _allAdvisers = users;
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

  Future<void> _handleApproval(AdminUser adviser, bool approve) async {
    if (!approve) {
      final confirmed = await showAdminConfirmDialog(
        context,
        title: 'অনুরোধ বাতিল করুন',
        message: 'আপনি কি ${adviser.name} এর অনুরোধ বাতিল করতে চান?',
        confirmLabel: 'বাতিল করুন',
      );
      if (!confirmed) return;
    }

    setState(() => _processingIds.add(adviser.id));
    try {
      if (approve) {
        await AdminApiService.approveUserTyped(adviser.id);
      } else {
        await AdminApiService.revokeUserTyped(adviser.id);
      }
      if (!mounted) return;
      setState(() {
        _processingIds.remove(adviser.id);
        _allAdvisers.removeWhere((u) => u.id == adviser.id);
        _applyFilter();
      });
      showAdminSnackBar(
        context,
        approve
            ? '${adviser.name} অনুমোদিত হয়েছেন'
            : '${adviser.name} এর অনুরোধ বাতিল হয়েছে',
        backgroundColor: approve ? Colors.green : Colors.orange,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _processingIds.remove(adviser.id));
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
          'কৃষি পরামর্শক অনুরোধ তালিকা',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchNotApprovedAdvisers,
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
                  hintText: 'নাম, ইমেইল বা বিশেষজ্ঞতা দিয়ে খুঁজুন...',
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
                              onRetry: _fetchNotApprovedAdvisers,
                            )
                          : _filteredAdvisers.isEmpty
                              ? const AdminEmptyState(
                                  icon: Icons.verified_outlined,
                                  title: 'কোনো অপেক্ষমাণ কৃষি পরামর্শক নেই',
                                )
                              : RefreshIndicator(
                                  onRefresh: _fetchNotApprovedAdvisers,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.fromLTRB(
                                        16, 8, 16, 20),
                                    itemCount: _filteredAdvisers.length,
                                    itemBuilder: (context, index) {
                                      final adviser = _filteredAdvisers[index];
                                      final isBusy =
                                          _processingIds.contains(adviser.id);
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
                                                      adviser.name.isNotEmpty
                                                          ? adviser.name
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
                                                      adviser.id,
                                                    ),
                                                    tooltip: 'বিস্তারিত',
                                                  ),
                                                ],
                                              ),
                                              const Divider(height: 14),
                                              AdminDetailRow(
                                                  label: 'ইমেইল',
                                                  value: adviser.email),
                                              AdminDetailRow(
                                                  label: 'ফোন',
                                                  value: adviser.phoneNumber ??
                                                      'নেই'),
                                              AdminDetailRow(
                                                  label: 'বিশেষজ্ঞতা',
                                                  value:
                                                      adviser.specialization ??
                                                          'নেই'),
                                              AdminDetailRow(
                                                  label: 'অভিজ্ঞতা',
                                                  value: adviser.experience ??
                                                      'নেই'),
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
                                                                adviser,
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
                                                                adviser,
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
