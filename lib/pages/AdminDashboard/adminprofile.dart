import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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

  int _calculateCompletion(AdminUser user) {
    final fields = <String?>[
      user.name,
      user.email,
      user.phoneNumber,
      user.address,
      user.nid,
      user.bloodGroup,
      user.presentAddress,
      user.village,
      user.upazila,
      user.district,
    ];
    final filled = fields.where((f) => f != null && f.trim().isNotEmpty).length;
    return ((filled / fields.length) * 100).round();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'নেই';
    return DateFormat('dd MMM yyyy').format(date.toLocal());
  }

  Future<void> _openEditProfile(AdminUser user) async {
    final result = await showDialog<Object?>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _EditAdminProfileDialog(user: user),
    );

    if (!mounted) return;
    if (result == true) {
      showAdminSnackBar(context, 'প্রোফাইল সফলভাবে হালনাগাদ হয়েছে');
      await _fetchProfile();
    } else if (result is AdminApiException) {
      await handleAdminError(context, result);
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
          if (_profile != null)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _openEditProfile(_profile!),
              tooltip: 'সম্পাদনা করুন',
            ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/#'),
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

    final completion = _calculateCompletion(user);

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
                // Header + Completion Card
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                                    user.name.isNotEmpty
                                        ? user.name
                                        : 'নাম নেই',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user.email,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 6),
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
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'প্রোফাইল সম্পূর্ণতা',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '$completion%',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: completion / 100,
                            minHeight: 8,
                            backgroundColor: Colors.grey[200],
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.green,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _openEditProfile(user),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('সম্পাদনা করুন'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4CAF50),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 44),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Contact Information
                _buildSectionCard(
                  icon: Icons.contact_phone_outlined,
                  title: 'যোগাযোগের তথ্য',
                  children: [
                    AdminDetailRow(
                      label: 'পূর্ণ নাম',
                      value: user.name.isNotEmpty ? user.name : 'নেই',
                    ),
                    AdminDetailRow(label: 'ইমেইল', value: user.email),
                    AdminDetailRow(
                      label: 'ফোন নম্বর',
                      value: user.phoneNumber ?? 'নেই',
                    ),
                    AdminDetailRow(
                      label: 'ঠিকানা',
                      value: user.address ?? 'নেই',
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Personal Information
                _buildSectionCard(
                  icon: Icons.badge_outlined,
                  title: 'ব্যক্তিগত তথ্য',
                  children: [
                    AdminDetailRow(
                      label: 'এনআইডি (NID)',
                      value: user.nid ?? 'নেই',
                    ),
                    AdminDetailRow(
                      label: 'রক্তের গ্রুপ',
                      value: user.bloodGroup ?? 'নেই',
                    ),
                    AdminDetailRow(
                      label: 'বিশেষজ্ঞতা',
                      value: user.specialization ?? 'নেই',
                    ),
                    AdminDetailRow(
                      label: 'অভিজ্ঞতা',
                      value: user.experience ?? 'নেই',
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Address Details
                _buildSectionCard(
                  icon: Icons.location_on_outlined,
                  title: 'ঠিকানার বিবরণ',
                  children: [
                    AdminDetailRow(
                      label: 'বর্তমান ঠিকানা',
                      value: user.presentAddress ?? 'নেই',
                    ),
                    AdminDetailRow(
                      label: 'গ্রাম',
                      value: user.village ?? 'নেই',
                    ),
                    AdminDetailRow(
                      label: 'উপজেলা',
                      value: user.upazila ?? 'নেই',
                    ),
                    AdminDetailRow(
                      label: 'জেলা',
                      value: user.district ?? 'নেই',
                    ),
                    AdminDetailRow(
                      label: 'বিভাগ',
                      value: user.division ?? 'নেই',
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Account Information
                _buildSectionCard(
                  icon: Icons.security_outlined,
                  title: 'অ্যাকাউন্ট তথ্য',
                  children: [
                    AdminDetailRow(label: 'ভূমিকা', value: user.role),
                    AdminDetailRow(
                      label: 'অনুমোদন অবস্থা',
                      value: user.approved ? 'অনুমোদিত' : 'অপেক্ষমাণ',
                    ),
                    AdminDetailRow(
                      label: 'যোগদানের তারিখ',
                      value: _formatDate(user.createdAt),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.green),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _EditAdminProfileDialog extends StatefulWidget {
  final AdminUser user;

  const _EditAdminProfileDialog({required this.user});

  @override
  State<_EditAdminProfileDialog> createState() =>
      _EditAdminProfileDialogState();
}

class _EditAdminProfileDialogState extends State<_EditAdminProfileDialog> {
  static const List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _specCtrl;
  late final TextEditingController _expCtrl;
  late final TextEditingController _nidCtrl;
  late final TextEditingController _presentAddressCtrl;
  late final TextEditingController _villageCtrl;
  late final TextEditingController _upazilaCtrl;
  late final TextEditingController _districtCtrl;
  late final TextEditingController _divisionCtrl;
  String? _bloodGroup;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _nameCtrl = TextEditingController(text: u.name);
    _phoneCtrl = TextEditingController(text: u.phoneNumber ?? '');
    _addressCtrl = TextEditingController(text: u.address ?? '');
    _specCtrl = TextEditingController(text: u.specialization ?? '');
    _expCtrl = TextEditingController(text: u.experience ?? '');
    _nidCtrl = TextEditingController(text: u.nid ?? '');
    _presentAddressCtrl = TextEditingController(text: u.presentAddress ?? '');
    _villageCtrl = TextEditingController(text: u.village ?? '');
    _upazilaCtrl = TextEditingController(text: u.upazila ?? '');
    _districtCtrl = TextEditingController(text: u.district ?? '');
    _divisionCtrl = TextEditingController(text: u.division ?? '');
    final existingBg = u.bloodGroup?.trim().toUpperCase();
    _bloodGroup =
        (existingBg != null && _bloodGroups.contains(existingBg))
            ? existingBg
            : null;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _specCtrl.dispose();
    _expCtrl.dispose();
    _nidCtrl.dispose();
    _presentAddressCtrl.dispose();
    _villageCtrl.dispose();
    _upazilaCtrl.dispose();
    _districtCtrl.dispose();
    _divisionCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _submitting = true);

    try {
      await AdminApiService.updateMyProfile(
        UpdateProfileRequest(
          name: _nameCtrl.text.trim(),
          phoneNumber: _phoneCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
          specialization: _specCtrl.text.trim(),
          experience: _expCtrl.text.trim(),
        ),
      );
      await AdminApiService.updateMyProfileDetails(
        UpdateProfileDetailsRequest(
          nid: _nidCtrl.text.trim(),
          bloodGroup: _bloodGroup,
          presentAddress: _presentAddressCtrl.text.trim(),
          village: _villageCtrl.text.trim(),
          upazila: _upazilaCtrl.text.trim(),
          district: _districtCtrl.text.trim(),
          division: _divisionCtrl.text.trim(),
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      if (e is AdminApiException && e.isUnauthorized) {
        Navigator.of(context).pop(e);
        return;
      }
      setState(() => _submitting = false);
      showAdminSnackBar(
        context,
        e is AdminApiException ? e.message : 'ত্রুটি: $e',
        backgroundColor: Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('প্রোফাইল সম্পাদনা করুন'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'পূর্ণ নাম *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final s = v?.trim() ?? '';
                      if (s.isEmpty) return 'নাম প্রয়োজন';
                      if (s.length > 100) return 'সর্বোচ্চ ১০০ অক্ষর';
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'ফোন নম্বর',
                      hintText: '017XXXXXXXX',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final s = v?.trim() ?? '';
                      if (s.isNotEmpty &&
                          !RegExp(r'^[+]?[0-9]{7,15}$').hasMatch(s)) {
                        return 'সঠিক ফোন নম্বর লিখুন';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _addressCtrl,
                    decoration: const InputDecoration(
                      labelText: 'ঠিকানা',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _specCtrl,
                    decoration: const InputDecoration(
                      labelText: 'বিশেষজ্ঞতা',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _expCtrl,
                    decoration: const InputDecoration(
                      labelText: 'অভিজ্ঞতা',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _nidCtrl,
                    decoration: const InputDecoration(
                      labelText: 'এনআইডি (NID)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _bloodGroup,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'রক্তের গ্রুপ',
                      border: OutlineInputBorder(),
                    ),
                    items: _bloodGroups
                        .map(
                          (bg) => DropdownMenuItem(value: bg, child: Text(bg)),
                        )
                        .toList(),
                    onChanged: _submitting
                        ? null
                        : (v) => setState(() => _bloodGroup = v),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _presentAddressCtrl,
                    decoration: const InputDecoration(
                      labelText: 'বর্তমান ঠিকানা',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _villageCtrl,
                    decoration: const InputDecoration(
                      labelText: 'গ্রাম',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _upazilaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'উপজেলা',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _districtCtrl,
                    decoration: const InputDecoration(
                      labelText: 'জেলা',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _divisionCtrl,
                    decoration: const InputDecoration(
                      labelText: 'বিভাগ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
          onPressed:
              _submitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('বাতিল'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
            minimumSize: const Size(96, 44),
          ),
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('সংরক্ষণ করুন'),
        ),
      ],
    );
  }
}
