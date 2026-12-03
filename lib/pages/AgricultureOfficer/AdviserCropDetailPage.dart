import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AdviserCropDetailPage extends StatefulWidget {
  final Map<String, dynamic> item;
  final Function(String) onTreatmentUpdate;
  final String currentTreatment;

  const AdviserCropDetailPage({
    Key? key,
    required this.item,
    required this.onTreatmentUpdate,
    required this.currentTreatment,
  }) : super(key: key);

  @override
  State<AdviserCropDetailPage> createState() => _AdviserCropDetailPageState();
}

class _AdviserCropDetailPageState extends State<AdviserCropDetailPage> {
  final Set<int> visibleImages = {};
  final TextEditingController treatmentController = TextEditingController();
  final TextEditingController replyController = TextEditingController();
  List<dynamic> treatmentReplies = [];
  bool isLoadingReplies = false;
  bool isSubmitting = false;
  List<File> selectedReplyImages = [];

  @override
  void initState() {
    super.initState();
    treatmentController.text = widget.currentTreatment;
    _fetchTreatmentReplies();
  }

  Future<void> _fetchTreatmentReplies() async {
    setState(() {
      isLoadingReplies = true;
    });

    try {
      final response = await http.get(
        Uri.parse('http://68.178.163.174:8080/disease_report/${widget.item['id']}/replies'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseData = jsonDecode(response.body);
        setState(() {
          treatmentReplies = responseData;
        });
      }
    } catch (e) {
      print("Error fetching replies: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('রিপ্লাই লোড করতে সমস্যা: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        isLoadingReplies = false;
      });
    }
  }

  Future<void> pickReplyImages() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        selectedReplyImages = result.paths
            .where((path) => path != null)
            .map((path) => File(path!))
            .toList();
      });
    }
  }

  Future<void> submitTreatment() async {
    if (treatmentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("পরামর্শ লিখুন"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      widget.onTreatmentUpdate(treatmentController.text.trim());
      Navigator.pop(context);
    } finally {
      setState(() {
        isSubmitting = false;
      });
    }
  }

  Future<void> submitAdviserReply() async {
    if (replyController.text.trim().isEmpty && selectedReplyImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("মেসেজ বা ছবি যুক্ত করুন"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final adviserId = await _getAdviserId();
    if (adviserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("পরামর্শক আইডি পাওয়া যায়নি"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('http://68.178.163.174:8080/disease_report/${widget.item['id']}/replies'),
      );

      request.fields['message'] = replyController.text.trim();
      request.fields['repliedBy'] = 'ADVISER';
      request.fields['repliedById'] = adviserId.toString();
      request.fields['diseaseReportId'] = widget.item['id'].toString();

      // Add images
      for (var image in selectedReplyImages) {
        var fileStream = http.ByteStream(image.openRead());
        var length = await image.length();
        var multipartFile = http.MultipartFile(
          'images',
          fileStream,
          length,
          filename: image.path.split('/').last,
        );
        request.files.add(multipartFile);
      }

      var response = await request.send();

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ আপনার উত্তর জমা হয়েছে!"),
            backgroundColor: Colors.green,
          ),
        );

        // Clear form and refresh replies
        setState(() {
          replyController.clear();
          selectedReplyImages.clear();
        });
        _fetchTreatmentReplies();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("উত্তর জমা দিতে সমস্যা"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("নেটওয়ার্ক ত্রুটি: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        isSubmitting = false;
      });
    }
  }

  Future<String?> _getAdviserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('adviser_id');
  }

  void _showZoomableImage(BuildContext context, String imageUrl, String imageName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Stack(
            children: [
              InteractiveViewer(
                panEnabled: true,
                boundaryMargin: const EdgeInsets.all(100),
                minScale: 0.1,
                maxScale: 5,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    'http://68.178.163.174:8080$imageUrl',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: double.infinity,
                        height: 300,
                        color: Colors.grey.shade300,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error, color: Colors.grey, size: 50),
                            const SizedBox(height: 10),
                            Text(
                              'ছবি লোড করতে সমস্যা',
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        width: double.infinity,
                        height: 300,
                        color: Colors.grey.shade200,
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
              Positioned(
                bottom: 10,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    imageName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildImageGrid(List<dynamic> images, String sectionTitle) {
    if (images.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          sectionTitle,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemCount: images.length,
          itemBuilder: (context, index) {
            final imgUrl = images[index];
            return GestureDetector(
              onTap: () {
                _showZoomableImage(context, imgUrl, '$sectionTitle ${index + 1}');
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  'http://68.178.163.174:8080$imgUrl',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade300,
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error, color: Colors.grey),
                          SizedBox(height: 4),
                          Text(
                            'লোড হতে\nসমস্যা',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final images = (item['imageUrls'] ?? []) as List<dynamic>;
    final farmerName = item['farmerName'] ?? 'অজানা কৃষক';
    final title = item['title'] ?? 'রোগের রিপোর্ট';
    final description = item['description'] ?? 'কোন বিবরণ নেই';
    final reportDate = item['reportDate'] != null
        ? _formatDate(item['reportDate'])
        : 'তারিখ নেই';
    final status = item['status'] ?? 'PENDING';

    return Scaffold(
      appBar: AppBar(
        title: Text("রিপোর্ট বিস্তারিত",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF4CAF50),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchTreatmentReplies,
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Badge
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _getStatusColor(status),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _getStatusBorderColor(status)),
                        ),
                        child: Row(
                          children: [
                            Icon(_getStatusIcon(status), color: _getStatusBadgeColor(status)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _getStatusText(status),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: _getStatusBadgeColor(status),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Farmer's Report
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.person, color: Colors.green),
                                const SizedBox(width: 8),
                                Text(
                                  'কৃষকের রিপোর্ট',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade900,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _buildInfoRow('কৃষকের নাম:', farmerName),
                            _buildInfoRow('শিরোনাম:', title),
                            _buildInfoRow('রিপোর্ট তারিখ:', reportDate),
                            const SizedBox(height: 12),
                            const Text(
                              'বিস্তারিত বিবরণ:',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              description,
                              style: const TextStyle(
                                fontSize: 14.5,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Farmer's Images
                      _buildImageGrid(images, 'কৃষকের পাঠানো ছবি:'),

                      // Treatment Section
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.medical_services, color: Colors.blue),
                                const SizedBox(width: 8),
                                const Text(
                                  'আপনার পরামর্শ',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: treatmentController,
                              maxLines: 4,
                              decoration: const InputDecoration(
                                hintText: 'রোগের চিকিৎসা ও পরামর্শ লিখুন...',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.all(12),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: isSubmitting ? null : submitTreatment,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: isSubmitting
                                    ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                                    : const Text(
                                  'পরামর্শ জমা দিন',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Conversation Thread
                      const SizedBox(height: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'কথোপকথন:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          isLoadingReplies
                              ? const Center(child: CircularProgressIndicator())
                              : treatmentReplies.isEmpty
                              ? Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'কোন কথোপকথন নেই। প্রথম বার্তা পাঠানোর মাধ্যমে শুরু করুন।',
                              style: TextStyle(color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                          )
                              : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: treatmentReplies.length,
                            itemBuilder: (context, index) {
                              final reply = treatmentReplies[index];
                              final isAdviser = reply['repliedBy'] == 'ADVISER';
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: isAdviser
                                      ? MainAxisAlignment.end
                                      : MainAxisAlignment.start,
                                  children: [
                                    if (!isAdviser) ...[
                                      CircleAvatar(
                                        backgroundColor: Colors.green,
                                        radius: 16,
                                        child: Text(
                                          'ক',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: isAdviser
                                            ? CrossAxisAlignment.end
                                            : CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: isAdviser
                                                  ? Colors.blue.shade100
                                                  : Colors.green.shade100,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  reply['message'],
                                                  style: const TextStyle(fontSize: 14),
                                                ),
                                                if (reply['imageUrls'] != null &&
                                                    reply['imageUrls'].isNotEmpty)
                                                  Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      const SizedBox(height: 8),
                                                      Wrap(
                                                        spacing: 8,
                                                        runSpacing: 8,
                                                        children: (reply['imageUrls'] as List<dynamic>)
                                                            .map((imageUrl) => GestureDetector(
                                                          onTap: () {
                                                            _showZoomableImage(
                                                                context, imageUrl, 'রিপ্লাই ছবি');
                                                          },
                                                          child: ClipRRect(
                                                            borderRadius: BorderRadius.circular(8),
                                                            child: Image.network(
                                                              'http://68.178.163.174:8080$imageUrl',
                                                              width: 60,
                                                              height: 60,
                                                              fit: BoxFit.cover,
                                                            ),
                                                          ),
                                                        ))
                                                            .toList(),
                                                      ),
                                                    ],
                                                  ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${_formatDateTime(reply['replyDate'])} • ${isAdviser ? 'আপনি' : 'কৃষক'}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isAdviser) ...[
                                      const SizedBox(width: 8),
                                      CircleAvatar(
                                        backgroundColor: Colors.blue,
                                        radius: 16,
                                        child: Text(
                                          'প',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 100), // Space for input section
                    ],
                  ),
                ),
              ),

              // Reply Input Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    if (selectedReplyImages.isNotEmpty)
                      SizedBox(
                        height: 80,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: selectedReplyImages.length,
                          itemBuilder: (context, index) {
                            return Stack(
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      selectedReplyImages[index],
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        selectedReplyImages.removeAt(index);
                                      });
                                    },
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.photo_camera),
                          onPressed: pickReplyImages,
                          tooltip: 'ছবি যুক্ত করুন',
                        ),
                        Expanded(
                          child: TextField(
                            controller: replyController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              hintText: 'কৃষককে উত্তর দিন...',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        isSubmitting
                            ? const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(),
                        )
                            : IconButton(
                          icon: const Icon(Icons.send, color: Colors.blue),
                          onPressed: submitAdviserReply,
                          tooltip: 'পাঠান',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return Colors.green.shade50;
      case 'ADVISER_RESPONDED':
        return Colors.blue.shade50;
      case 'FARMER_FOLLOWED_UP':
        return Colors.orange.shade50;
      case 'PENDING':
      default:
        return Colors.grey.shade50;
    }
  }

  Color _getStatusBorderColor(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return Colors.green.shade300;
      case 'ADVISER_RESPONDED':
        return Colors.blue.shade300;
      case 'FARMER_FOLLOWED_UP':
        return Colors.orange.shade300;
      case 'PENDING':
      default:
        return Colors.grey.shade300;
    }
  }

  Color _getStatusBadgeColor(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return Colors.green;
      case 'ADVISER_RESPONDED':
        return Colors.blue;
      case 'FARMER_FOLLOWED_UP':
        return Colors.orange;
      case 'PENDING':
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return Icons.check_circle;
      case 'ADVISER_RESPONDED':
        return Icons.message;
      case 'FARMER_FOLLOWED_UP':
        return Icons.notifications;
      case 'PENDING':
      default:
        return Icons.pending;
    }
  }

  String _getStatusText(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return 'সম্পন্ন';
      case 'ADVISER_RESPONDED':
        return 'আপনি উত্তর দিয়েছেন';
      case 'FARMER_FOLLOWED_UP':
        return 'কৃষক উত্তর দিয়েছেন - আপনার পালা';
      case 'PENDING':
      default:
        return 'বিচারাধীন - আপনার পরামর্শ প্রয়োজন';
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  String _formatDateTime(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }
}