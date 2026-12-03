import 'package:flutter/material.dart';
import 'package:krishimanage/models/admin_models.dart';
import 'package:krishimanage/pages/AdminDashboard/admin_ui_helpers.dart';
import 'package:krishimanage/services/admin_api_service.dart';

class AdminSoilNodesPage extends StatefulWidget {
  const AdminSoilNodesPage({super.key});

  @override
  State<AdminSoilNodesPage> createState() => _AdminSoilNodesPageState();
}

class _AdminSoilNodesPageState extends State<AdminSoilNodesPage> {
  final TextEditingController _searchController = TextEditingController();
  List<AdminSoilNode> _allNodes = [];
  List<AdminSoilNode> _filteredNodes = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadNodes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNodes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final nodes = await AdminApiService.fetchSoilNodes();
      if (!mounted) return;
      setState(() {
        _allNodes = nodes;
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
      _filteredNodes = List.from(_allNodes);
      return;
    }
    _filteredNodes = _allNodes.where((n) {
      return n.deviceId.toLowerCase().contains(q) ||
          (n.label?.toLowerCase().contains(q) ?? false) ||
          (n.landName?.toLowerCase().contains(q) ?? false) ||
          (n.ownerName?.toLowerCase().contains(q) ?? false) ||
          (n.ownerPhone?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  Future<void> _showNodeDetail(int nodeId) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: FutureBuilder<AdminSoilNode>(
          future: AdminApiService.fetchSoilNodeById(nodeId),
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
                    Text('ডিভাইসের তথ্য লোড হচ্ছে...'),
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
            final node = snapshot.data!;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AdminSheetHandle(),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.sensors,
                          color: Color(0xFF4CAF50), size: 28),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          node.label ?? node.deviceId,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  AdminDetailRow(label: 'ডিভাইস আইডি', value: node.deviceId),
                  AdminDetailRow(label: 'লেবেল', value: node.label ?? 'নেই'),
                  AdminDetailRow(
                      label: 'জমির নাম', value: node.landName ?? 'নেই'),
                  AdminDetailRow(
                      label: 'মালিকের নাম', value: node.ownerName ?? 'নেই'),
                  AdminDetailRow(
                      label: 'মালিকের ফোন', value: node.ownerPhone ?? 'নেই'),
                  AdminDetailRow(
                      label: 'মালিকের ভূমিকা', value: node.ownerRole ?? 'নেই'),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        title: const Text('সকল IoT সয়েল নোড'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNodes,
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
                  hintText: 'ডিভাইস আইডি, জমি বা মালিকের নাম খুঁজুন...',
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
                              onRetry: _loadNodes,
                            )
                          : _filteredNodes.isEmpty
                              ? const AdminEmptyState(
                                  icon: Icons.sensors_off,
                                  title: 'কোনো সয়েল নোড পাওয়া যায়নি',
                                )
                              : RefreshIndicator(
                                  onRefresh: _loadNodes,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.all(16),
                                    itemCount: _filteredNodes.length,
                                    itemBuilder: (context, index) {
                                      final node = _filteredNodes[index];
                                      return Card(
                                        margin:
                                            const EdgeInsets.only(bottom: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: ListTile(
                                          onTap: () => _showNodeDetail(node.id),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 8,
                                          ),
                                          leading: CircleAvatar(
                                            backgroundColor:
                                                const Color(0xFF4CAF50)
                                                    .withValues(alpha: 0.12),
                                            child: const Icon(
                                              Icons.sensors,
                                              color: Color(0xFF4CAF50),
                                            ),
                                          ),
                                          title: Text(
                                            node.label ?? node.deviceId,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          subtitle: Text(
                                            'ID: ${node.deviceId}\n'
                                            'মালিক: ${node.ownerName ?? "নেই"} (${node.ownerPhone ?? "নেই"})\n'
                                            'জমি: ${node.landName ?? "নেই"}',
                                          ),
                                          isThreeLine: true,
                                          trailing: const Icon(
                                            Icons.chevron_right,
                                            color: Colors.grey,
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
