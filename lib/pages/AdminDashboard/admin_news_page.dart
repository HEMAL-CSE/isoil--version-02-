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
  static const List<String> _colorPalette = [
    '#ffffff',
    '#ffd54f',
    '#ffcc80',
    '#ffcdd2',
    '#bbf7d0',
    '#a5f3fc',
    '#bfdbfe',
    '#e9d5ff',
  ];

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
    final result = await showDialog<Object?>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _NewsEditorDialog(
        existing: existing,
        colorPalette: _colorPalette,
      ),
    );

    if (!mounted) return;
    if (result == true) {
      showAdminSnackBar(
        context,
        existing == null ? 'সংবাদ যোগ করা হয়েছে' : 'সংবাদ হালনাগাদ হয়েছে',
      );
      await _loadNews();
    } else if (result is AdminApiException) {
      await handleAdminError(context, result);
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


class _NewsEditorDialog extends StatefulWidget {
  final AdminNewsItem? existing;
  final List<String> colorPalette;

  const _NewsEditorDialog({
    required this.existing,
    required this.colorPalette,
  });

  @override
  State<_NewsEditorDialog> createState() => _NewsEditorDialogState();
}

class _NewsEditorDialogState extends State<_NewsEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _catBnCtrl;
  late final TextEditingController _catEnCtrl;
  late final TextEditingController _textBnCtrl;
  late final TextEditingController _textEnCtrl;
  late final TextEditingController _sortCtrl;
  late String _selectedColor;
  late bool _active;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _catBnCtrl = TextEditingController(text: existing?.categoryBn ?? '');
    _catEnCtrl = TextEditingController(text: existing?.categoryEn ?? '');
    _textBnCtrl = TextEditingController(text: existing?.textBn ?? '');
    _textEnCtrl = TextEditingController(text: existing?.textEn ?? '');
    _sortCtrl = TextEditingController(
      text: (existing?.sortOrder ?? 0).toString(),
    );
    final existingColor = existing?.color?.trim().toLowerCase();
    _selectedColor =
        (existingColor != null && widget.colorPalette.contains(existingColor))
            ? existingColor
            : '#bbf7d0';
    _active = existing?.active ?? true;
  }

  @override
  void dispose() {
    _catBnCtrl.dispose();
    _catEnCtrl.dispose();
    _textBnCtrl.dispose();
    _textEnCtrl.dispose();
    _sortCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _submitting = true);

    final req = AdminNewsRequest(
      categoryBn: _catBnCtrl.text.trim(),
      categoryEn: _catEnCtrl.text.trim(),
      textBn: _textBnCtrl.text.trim(),
      textEn: _textEnCtrl.text.trim(),
      color: _selectedColor,
      sortOrder: int.tryParse(_sortCtrl.text.trim()) ?? 0,
      active: _active,
    );

    try {
      if (widget.existing == null) {
        await AdminApiService.createNewsItem(req);
      } else {
        await AdminApiService.updateNewsItem(widget.existing!.id, req);
      }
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
    final isEdit = widget.existing != null;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(isEdit ? 'সংবাদ সম্পাদনা' : 'নতুন সংবাদ যোগ করুন'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _catBnCtrl,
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
                    controller: _catEnCtrl,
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
                    controller: _textBnCtrl,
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
                    controller: _textEnCtrl,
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
                  TextFormField(
                    controller: _sortCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'ক্রম',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'রং নির্বাচন করুন ($_selectedColor)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.colorPalette.map((hex) {
                        final isSelected = _selectedColor == hex;
                        final colorValue = Color(
                          int.parse('FF${hex.substring(1)}', radix: 16),
                        );
                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: _submitting
                              ? null
                              : () => setState(() => _selectedColor = hex),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: colorValue,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF1E8449)
                                    : Colors.grey[400]!,
                                width: isSelected ? 2.5 : 1,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xFF1E8449)
                                            .withValues(alpha: 0.25),
                                        blurRadius: 6,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check,
                                    size: 20,
                                    color: Color(0xFF145A32),
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('সক্রিয়'),
                    value: _active,
                    onChanged: _submitting
                        ? null
                        : (val) => setState(() => _active = val),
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
            minimumSize: const Size(90, 44),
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
              : Text(isEdit ? 'সংরক্ষণ' : 'যোগ করুন'),
        ),
      ],
    );
  }
}
