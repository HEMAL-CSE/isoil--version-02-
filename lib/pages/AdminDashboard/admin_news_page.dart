import 'package:flutter/material.dart';
import 'package:krishimanage/models/admin_models.dart';
import 'package:krishimanage/pages/AdminDashboard/admin_ui_helpers.dart';
import 'package:krishimanage/services/admin_api_service.dart';

class AdminNewsPage extends StatefulWidget {
  const AdminNewsPage({super.key});

  @override
  State<AdminNewsPage> createState() => _AdminNewsPageState();
}

class _AdminNewsPageState extends State<AdminNewsPage> {
  final TextEditingController _searchController = TextEditingController();
  List<AdminNewsItem> _allNews = [];
  List<AdminNewsItem> _filteredNews = [];
  bool? _activeFilter; // null = all, true = active, false = inactive
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadNews();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNews() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final items = await AdminApiService.fetchAdminNews();
      if (!mounted) return;
      setState(() {
        _allNews = items;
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
    _filteredNews = _allNews.where((item) {
      if (_activeFilter != null && item.active != _activeFilter) return false;
      if (q.isEmpty) return true;
      return item.categoryBn.toLowerCase().contains(q) ||
          item.categoryEn.toLowerCase().contains(q) ||
          item.textBn.toLowerCase().contains(q) ||
          item.textEn.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _openNewsEditor({AdminNewsItem? existing}) async {
    final formKey = GlobalKey<FormState>();
    final catBnCtrl = TextEditingController(text: existing?.categoryBn ?? '');
    final catEnCtrl = TextEditingController(text: existing?.categoryEn ?? '');
    final textBnCtrl = TextEditingController(text: existing?.textBn ?? '');
    final textEnCtrl = TextEditingController(text: existing?.textEn ?? '');
    final colorCtrl = TextEditingController(text: existing?.color ?? '#198754');
    final sortCtrl = TextEditingController(
      text: (existing?.sortOrder ?? 0).toString(),
    );
    bool active = existing?.active ?? true;
    bool submitting = false;

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
              existing == null ? 'নতুন সংবাদ যোগ করুন' : 'সংবাদ সম্পাদনা'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: catBnCtrl,
                        decoration: const InputDecoration(
                          labelText: 'ক্যাটাগরি (বাংলা) *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'বাংলা ক্যাটাগরি প্রয়োজন'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: catEnCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Category (English) *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'English category required'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: textBnCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'সংবাদের লেখা (বাংলা) *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'বাংলা লেখা প্রয়োজন'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: textEnCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'News Text (English) *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'English text required'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: colorCtrl,
                              decoration: const InputDecoration(
                                labelText: 'রং (#RRGGBB)',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) {
                                final s = v?.trim() ?? '';
                                if (s.isNotEmpty &&
                                    !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(s)) {
                                  return '#RRGGBB দিন';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: sortCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'ক্রম',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('সক্রিয়'),
                        value: active,
                        onChanged: submitting
                            ? null
                            : (val) => setDialogState(() => active = val),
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
              onPressed: submitting ? null : () => Navigator.pop(ctx, false),
              child: const Text('বাতিল'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                minimumSize: const Size(90, 44),
              ),
              onPressed: submitting
                  ? null
                  : () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      setDialogState(() => submitting = true);
                      final req = AdminNewsRequest(
                        categoryBn: catBnCtrl.text.trim(),
                        categoryEn: catEnCtrl.text.trim(),
                        textBn: textBnCtrl.text.trim(),
                        textEn: textEnCtrl.text.trim(),
                        color: colorCtrl.text.trim(),
                        sortOrder: int.tryParse(sortCtrl.text.trim()) ?? 0,
                        active: active,
                      );
                      try {
                        if (existing == null) {
                          await AdminApiService.createNewsItem(req);
                        } else {
                          await AdminApiService.updateNewsItem(
                              existing.id, req);
                        }
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } catch (e) {
                        setDialogState(() => submitting = false);
                        if (ctx.mounted) {
                          await handleAdminError(ctx, e);
                        }
                      }
                    },
              child: submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(existing == null ? 'যোগ করুন' : 'সংরক্ষণ'),
            ),
          ],
        ),
      ),
    );

    catBnCtrl.dispose();
    catEnCtrl.dispose();
    textBnCtrl.dispose();
    textEnCtrl.dispose();
    colorCtrl.dispose();
    sortCtrl.dispose();

    if (saved == true && mounted) {
      showAdminSnackBar(
        context,
        existing == null ? 'সংবাদ যোগ করা হয়েছে' : 'সংবাদ হালনাগাদ হয়েছে',
      );
      await _loadNews();
    }
  }

  Future<void> _deleteNews(AdminNewsItem item) async {
    final confirmed = await showAdminConfirmDialog(
      context,
      title: 'সংবাদ মুছুন',
      message: 'আপনি কি "${item.categoryBn}" সংবাদটি মুছে ফেলতে চান?',
      confirmLabel: 'মুছুন',
    );
    if (!confirmed) return;

    try {
      await AdminApiService.deleteNewsItem(item.id);
      if (!mounted) return;
      setState(() {
        _allNews.removeWhere((n) => n.id == item.id);
        _applyFilter();
      });
      showAdminSnackBar(context, 'সংবাদটি মুছে ফেলা হয়েছে');
    } catch (e) {
      if (!mounted) return;
      await handleAdminError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        title: const Text('সংবাদ ও নোটিশ ব্যবস্থাপনা'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNews,
            tooltip: 'রিফ্রেশ',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        onPressed: () => _openNewsEditor(),
        icon: const Icon(Icons.add),
        label: const Text('নতুন সংবাদ'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AdminSearchField(
                  controller: _searchController,
                  hintText: 'সংবাদ বা ক্যাটাগরি খুঁজুন...',
                  onChanged: (_) => setState(_applyFilter),
                  onClear: () {
                    _searchController.clear();
                    setState(_applyFilter);
                  },
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      FilterChip(
                        label: const Text('সকল'),
                        selected: _activeFilter == null,
                        onSelected: (_) => setState(() {
                          _activeFilter = null;
                          _applyFilter();
                        }),
                      ),
                      FilterChip(
                        label: const Text('সক্রিয়'),
                        selected: _activeFilter == true,
                        onSelected: (_) => setState(() {
                          _activeFilter = true;
                          _applyFilter();
                        }),
                      ),
                      FilterChip(
                        label: const Text('নিষ্ক্রিয়'),
                        selected: _activeFilter == false,
                        onSelected: (_) => setState(() {
                          _activeFilter = false;
                          _applyFilter();
                        }),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _errorMessage != null
                          ? AdminErrorState(
                              message: _errorMessage!,
                              onRetry: _loadNews,
                            )
                          : _filteredNews.isEmpty
                              ? const AdminEmptyState(
                                  icon: Icons.newspaper,
                                  title: 'কোনো সংবাদ পাওয়া যায়নি',
                                )
                              : RefreshIndicator(
                                  onRefresh: _loadNews,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.fromLTRB(
                                        16, 8, 16, 88),
                                    itemCount: _filteredNews.length,
                                    itemBuilder: (context, index) {
                                      final item = _filteredNews[index];
                                      return Card(
                                        margin:
                                            const EdgeInsets.only(bottom: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(14),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      '${item.categoryBn} (${item.categoryEn})',
                                                      style: const TextStyle(
                                                        fontSize: 15,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Chip(
                                                    label: Text(
                                                      item.active
                                                          ? 'সক্রিয়'
                                                          : 'নিষ্ক্রিয়',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: item.active
                                                            ? Colors.green[800]
                                                            : Colors.grey[700],
                                                      ),
                                                    ),
                                                    backgroundColor: item.active
                                                        ? Colors.green[50]
                                                        : Colors.grey[200],
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text(item.textBn),
                                              const SizedBox(height: 4),
                                              Text(
                                                item.textEn,
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: Wrap(
                                                  spacing: 8,
                                                  runSpacing: 4,
                                                  children: [
                                                    TextButton.icon(
                                                      style:
                                                          TextButton.styleFrom(
                                                        minimumSize:
                                                            const Size(0, 42),
                                                      ),
                                                      onPressed: () =>
                                                          _openNewsEditor(
                                                              existing: item),
                                                      icon: const Icon(
                                                          Icons.edit,
                                                          size: 18),
                                                      label: const Text(
                                                          'সম্পাদনা'),
                                                    ),
                                                    TextButton.icon(
                                                      style:
                                                          TextButton.styleFrom(
                                                        minimumSize:
                                                            const Size(0, 42),
                                                      ),
                                                      onPressed: () =>
                                                          _deleteNews(item),
                                                      icon: const Icon(
                                                        Icons.delete_outline,
                                                        color: Colors.red,
                                                        size: 18,
                                                      ),
                                                      label: const Text(
                                                        'মুছুন',
                                                        style: TextStyle(
                                                            color: Colors.red),
                                                      ),
                                                    ),
                                                  ],
                                                ),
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
