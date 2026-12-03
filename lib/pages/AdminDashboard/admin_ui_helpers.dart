import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:krishimanage/models/admin_models.dart';
import 'package:krishimanage/services/admin_api_service.dart';
import 'package:krishimanage/services/auth_api_service.dart';

Future<void> handleAdminError(BuildContext context, Object error) async {
  if (!context.mounted) return;

  if (error is AdminApiException && error.isUnauthorized) {
    await AuthApiService.clearSession();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error.message),
        backgroundColor: Colors.red,
      ),
    );
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    return;
  }

  final msg = error is AdminApiException ? error.message : 'ত্রুটি: $error';
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg),
      backgroundColor: Colors.red,
    ),
  );
}

void showAdminSnackBar(
  BuildContext context,
  String message, {
  Color backgroundColor = Colors.green,
}) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: backgroundColor,
    ),
  );
}

Future<bool> showAdminConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'নিশ্চিত করুন',
  Color confirmColor = Colors.red,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Text(message),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('বাতিল'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: confirmColor,
            foregroundColor: Colors.white,
            minimumSize: const Size(88, 44),
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result == true;
}

Future<void> showAdminLogoutDialog(BuildContext context) async {
  final confirmed = await showAdminConfirmDialog(
    context,
    title: 'লগআউট',
    message: 'আপনি কি সত্যিই লগআউট করতে চান?',
    confirmLabel: 'লগআউট',
  );
  if (!confirmed) return;
  await AuthApiService.clearSession();
  if (!context.mounted) return;
  Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
}

Future<void> showPasswordResetDialog(
  BuildContext context,
  PasswordResetResult result,
) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('পাসওয়ার্ড রিসেট সফল'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ইমেইল: ${result.email}'),
            const SizedBox(height: 12),
            const Text(
              'অস্থায়ী পাসওয়ার্ড:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: SelectableText(
                result.temporaryPassword,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      actions: [
        TextButton.icon(
          style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
          icon: const Icon(Icons.copy, size: 18),
          label: const Text('কপি করুন'),
          onPressed: () async {
            await Clipboard.setData(
              ClipboardData(text: result.temporaryPassword),
            );
            if (ctx.mounted) {
              Navigator.pop(ctx);
            }
            if (context.mounted) {
              showAdminSnackBar(context, 'অস্থায়ী পাসওয়ার্ড কপি করা হয়েছে');
            }
          },
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(minimumSize: const Size(84, 44)),
          onPressed: () => Navigator.pop(ctx),
          child: const Text('ঠিক আছে'),
        ),
      ],
    ),
  );
}

Future<AdminUser?> showAdminCreateUserDialog(
  BuildContext context, {
  String defaultRole = 'FARMER',
}) async {
  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final extraCtrl = TextEditingController();
  String role = defaultRole;
  bool submitting = false;

  final created = await showDialog<AdminUser?>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('নতুন ব্যবহারকারী তৈরি করুন'),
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
                    DropdownButtonFormField<String>(
                      initialValue: role,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'ভূমিকা',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'FARMER', child: Text('কৃষক (FARMER)')),
                        DropdownMenuItem(
                            value: 'ADVISER',
                            child: Text('কৃষি পরামর্শক (ADVISER)')),
                        DropdownMenuItem(
                            value: 'ADMIN', child: Text('অ্যাডমিন (ADMIN)')),
                      ],
                      onChanged: submitting
                          ? null
                          : (v) {
                              if (v != null) setDialogState(() => role = v);
                            },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'পূর্ণ নাম *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'নাম প্রয়োজন'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'ইমেইল *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final s = v?.trim() ?? '';
                        if (s.isEmpty) return 'ইমেইল প্রয়োজন';
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,}$')
                            .hasMatch(s)) {
                          return 'সঠিক ইমেইল লিখুন';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneCtrl,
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
                          return 'সঠিক মোবাইল নম্বর লিখুন';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: passwordCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'পাসওয়ার্ড *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'পাসওয়ার্ড প্রয়োজন';
                        if (v.length < 6) {
                          return 'কমপক্ষে ৬ অক্ষরের পাসওয়ার্ড দিন';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: addressCtrl,
                      decoration: const InputDecoration(
                        labelText: 'ঠিকানা',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: extraCtrl,
                      decoration: InputDecoration(
                        labelText: role == 'FARMER'
                            ? 'গ্রুপের নাম (ঐচ্ছিক)'
                            : 'বিশেষজ্ঞতা (ঐচ্ছিক)',
                        border: const OutlineInputBorder(),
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
            onPressed: submitting ? null : () => Navigator.pop(ctx, null),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              minimumSize: const Size(96, 44),
            ),
            onPressed: submitting
                ? null
                : () async {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    setDialogState(() => submitting = true);
                    try {
                      final user = await AdminApiService.createUser(
                        AdminCreateUserRequest(
                          name: nameCtrl.text.trim(),
                          email: emailCtrl.text.trim(),
                          password: passwordCtrl.text,
                          phoneNumber: phoneCtrl.text.trim(),
                          address: addressCtrl.text.trim(),
                          role: role,
                          groupName:
                              role == 'FARMER' ? extraCtrl.text.trim() : null,
                          specialization:
                              role != 'FARMER' ? extraCtrl.text.trim() : null,
                        ),
                      );
                      if (ctx.mounted) Navigator.pop(ctx, user);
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
                : const Text('তৈরি করুন'),
          ),
        ],
      ),
    ),
  );

  nameCtrl.dispose();
  emailCtrl.dispose();
  phoneCtrl.dispose();
  passwordCtrl.dispose();
  addressCtrl.dispose();
  extraCtrl.dispose();
  return created;
}

Future<void> showAdminUserDetailSheet(
  BuildContext context,
  int userId,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      top: false,
      child: FutureBuilder<AdminUser>(
        future: AdminApiService.fetchUserById(userId),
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
                  Text('ব্যবহারকারীর তথ্য লোড হচ্ছে...'),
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
                  const Icon(Icons.error_outline, color: Colors.red, size: 42),
                  const SizedBox(height: 12),
                  Text(
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
              ),
            );
          }

          final user = snapshot.data!;
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.65,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            builder: (_, controller) => ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                const AdminSheetHandle(),
                const SizedBox(height: 14),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor:
                          const Color(0xFF4CAF50).withValues(alpha: 0.12),
                      child: Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4CAF50),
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
                          const SizedBox(height: 2),
                          Text(
                            '${user.role} • ${user.approved ? "অনুমোদিত" : "অপেক্ষমাণ"}',
                            style: TextStyle(
                              color:
                                  user.approved ? Colors.green : Colors.orange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                AdminDetailRow(label: 'ইমেইল', value: user.email),
                AdminDetailRow(
                    label: 'ফোন', value: user.phoneNumber ?? 'নেই'),
                AdminDetailRow(
                    label: 'ঠিকানা', value: user.address ?? 'নেই'),
                if (user.division != null)
                  AdminDetailRow(label: 'বিভাগ', value: user.division!),
                if (user.district != null)
                  AdminDetailRow(label: 'জেলা', value: user.district!),
                if (user.upazila != null)
                  AdminDetailRow(label: 'উপজেলা', value: user.upazila!),
                if (user.village != null)
                  AdminDetailRow(label: 'গ্রাম', value: user.village!),
                if (user.groupName != null)
                  AdminDetailRow(label: 'গ্রুপ', value: user.groupName!),
                if (user.landArea != null)
                  AdminDetailRow(
                      label: 'জমির পরিমাণ', value: '${user.landArea}'),
                if (user.experience != null)
                  AdminDetailRow(label: 'অভিজ্ঞতা', value: user.experience!),
                if (user.specialization != null)
                  AdminDetailRow(
                      label: 'বিশেষজ্ঞতা', value: user.specialization!),
                if (user.nid != null)
                  AdminDetailRow(label: 'এনআইডি', value: user.nid!),
              ],
            ),
          );
        },
      ),
    ),
  );
}

class AdminSheetHandle extends StatelessWidget {
  const AdminSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey[350],
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class AdminDetailRow extends StatelessWidget {
  final String label;
  final String value;

  const AdminDetailRow({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            flex: 2,
            fit: FlexFit.tight,
            child: Text(
              '$label:',
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 3,
            fit: FlexFit.tight,
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const AdminSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: onClear,
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}

class AdminErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const AdminErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 54),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: Colors.red),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('আবার চেষ্টা করুন'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                minimumSize: const Size(140, 46),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;

  const AdminEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
