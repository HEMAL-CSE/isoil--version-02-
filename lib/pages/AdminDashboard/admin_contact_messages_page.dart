import 'package:flutter/material.dart';
import 'package:krishimanage/models/admin_models.dart';
import 'package:krishimanage/pages/AdminDashboard/admin_ui_helpers.dart';
import 'package:krishimanage/services/admin_api_service.dart';

class AdminContactMessagesPage extends StatefulWidget {
  const AdminContactMessagesPage({super.key});

  @override
  State<AdminContactMessagesPage> createState() =>
      _AdminContactMessagesPageState();
}

class _AdminContactMessagesPageState extends State<AdminContactMessagesPage> {
  final TextEditingController _searchController = TextEditingController();
  List<ContactMessage> _allMessages = [];
  List<ContactMessage> _filteredMessages = [];
  bool? _readFilter; // null = all, false = unread, true = read
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final messages = await AdminApiService.fetchContactMessages();
      if (!mounted) return;
      setState(() {
        _allMessages = messages;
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
    _filteredMessages = _allMessages.where((m) {
      if (_readFilter != null && m.read != _readFilter) return false;
      if (q.isEmpty) return true;
      return m.name.toLowerCase().contains(q) ||
          m.email.toLowerCase().contains(q) ||
          m.subject.toLowerCase().contains(q) ||
          m.message.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _toggleRead(ContactMessage msg) async {
    try {
      final updated = msg.read
          ? await AdminApiService.markContactMessageUnread(msg.id)
          : await AdminApiService.markContactMessageRead(msg.id);
      if (!mounted) return;
      setState(() {
        final idx = _allMessages.indexWhere((m) => m.id == msg.id);
        if (idx != -1) _allMessages[idx] = updated;
        _applyFilter();
      });
      showAdminSnackBar(
        context,
        updated.read
            ? 'বার্তাটি পঠিত হিসেবে চিহ্নিত হয়েছে'
            : 'বার্তাটি অপঠিত হিসেবে চিহ্নিত হয়েছে',
      );
    } catch (e) {
      if (!mounted) return;
      await handleAdminError(context, e);
    }
  }

  Future<void> _deleteMessage(ContactMessage msg) async {
    final confirmed = await showAdminConfirmDialog(
      context,
      title: 'বার্তা মুছুন',
      message: 'আপনি কি "${msg.subject}" বার্তাটি মুছে ফেলতে চান?',
      confirmLabel: 'মুছুন',
    );
    if (!confirmed) return;

    try {
      await AdminApiService.deleteContactMessage(msg.id);
      if (!mounted) return;
      setState(() {
        _allMessages.removeWhere((m) => m.id == msg.id);
        _applyFilter();
      });
      showAdminSnackBar(context, 'বার্তাটি মুছে ফেলা হয়েছে');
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
        title: const Text('যোগাযোগ বার্তা'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMessages,
            tooltip: 'রিফ্রেশ',
          ),
        ],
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
                  hintText: 'নাম, ইমেইল বা বিষয় দিয়ে খুঁজুন...',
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
                        selected: _readFilter == null,
                        onSelected: (_) => setState(() {
                          _readFilter = null;
                          _applyFilter();
                        }),
                      ),
                      FilterChip(
                        label: const Text('অপঠিত'),
                        selected: _readFilter == false,
                        onSelected: (_) => setState(() {
                          _readFilter = false;
                          _applyFilter();
                        }),
                      ),
                      FilterChip(
                        label: const Text('পঠিত'),
                        selected: _readFilter == true,
                        onSelected: (_) => setState(() {
                          _readFilter = true;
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
                              onRetry: _loadMessages,
                            )
                          : _filteredMessages.isEmpty
                              ? const AdminEmptyState(
                                  icon: Icons.mark_email_read_outlined,
                                  title: 'কোনো যোগাযোগ বার্তা পাওয়া যায়নি',
                                )
                              : RefreshIndicator(
                                  onRefresh: _loadMessages,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.all(16),
                                    itemCount: _filteredMessages.length,
                                    itemBuilder: (context, index) {
                                      final msg = _filteredMessages[index];
                                      return Card(
                                        margin:
                                            const EdgeInsets.only(bottom: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          side: msg.read
                                              ? BorderSide.none
                                              : const BorderSide(
                                                  color: Color(0xFF4CAF50),
                                                  width: 1.2,
                                                ),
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
                                                      msg.subject.isNotEmpty
                                                          ? msg.subject
                                                          : '(বিষয় নেই)',
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight: msg.read
                                                            ? FontWeight.w600
                                                            : FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: msg.read
                                                          ? Colors.grey[200]
                                                          : const Color(
                                                                  0xFF4CAF50)
                                                              .withValues(
                                                                  alpha: 0.14),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                    ),
                                                    child: Text(
                                                      msg.read
                                                          ? 'পঠিত'
                                                          : 'নতুন',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: msg.read
                                                            ? Colors.grey[700]
                                                            : const Color(
                                                                0xFF2E7D32),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                '${msg.name} • ${msg.email}',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                msg.message,
                                                style: const TextStyle(
                                                    fontSize: 14),
                                              ),
                                              const SizedBox(height: 10),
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
                                                          _toggleRead(msg),
                                                      icon: Icon(
                                                        msg.read
                                                            ? Icons
                                                                .mark_email_unread
                                                            : Icons
                                                                .mark_email_read,
                                                        size: 18,
                                                      ),
                                                      label: Text(
                                                        msg.read
                                                            ? 'অপঠিত করুন'
                                                            : 'পঠিত করুন',
                                                      ),
                                                    ),
                                                    TextButton.icon(
                                                      style:
                                                          TextButton.styleFrom(
                                                        minimumSize:
                                                            const Size(0, 42),
                                                      ),
                                                      onPressed: () =>
                                                          _deleteMessage(msg),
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
