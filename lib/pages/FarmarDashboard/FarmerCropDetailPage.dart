import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class FarmerCropDetailPage extends StatefulWidget {
  final Map<String, dynamic> item;
  final int reportId;

  const FarmerCropDetailPage({
    Key? key,
    required this.item,
    required this.reportId,
  }) : super(key: key);

  @override
  State<FarmerCropDetailPage> createState() => _FarmerCropDetailPageState();
}

class _FarmerCropDetailPageState extends State<FarmerCropDetailPage> {
  final Set<int> visibleImages = {};
  final TextEditingController replyController = TextEditingController();
  List<dynamic> treatmentReplies = [];
  bool isLoadingReplies = false;
  List<File> selectedReplyImages = [];

  @override
  void initState() {
    super.initState();
    _fetchTreatmentReplies();
  }

  Future<void> _fetchTreatmentReplies() async {
    setState(() {
      isLoadingReplies = true;
    });

    try {
      final response = await http.get(
        Uri.parse('http://68.178.163.174:8080/disease_report/${widget.reportId}/replies'),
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

  Future<void> submitFarmerReply() async {
    if (replyController.text.trim().isEmpty && selectedReplyImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("মেসেজ বা ছবি যুক্ত করুন"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final farmerId = await _getFarmerId();
    if (farmerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("কৃষক আইডি পাওয়া যায়নি"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('http://68.178.163.174:8080/disease_report/${widget.reportId}/replies'),
      );

      request.fields['message'] = replyController.text.trim();
      request.fields['repliedBy'] = 'FARMER';
      request.fields['repliedById'] = farmerId.toString();
      request.fields['diseaseReportId'] = widget.reportId.toString();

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
    }
  }

  Future<String?> _getFarmerId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('farmer_id');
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
            ],
          ),
        );
      },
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
    final currentTreatment = item['treatment'] ?? '';
    final adviserName = item['adviserName'] ?? 'কৃষি পরামর্শক';

    return Scaffold(
      appBar: AppBar(
        title: Text("রিপোর্ট বিস্তারিত",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF4CAF50),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Original Report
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
                          Text(
                            'কৃষকের নাম: $farmerName',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade900,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'পরামর্শক: $adviserName',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'শিরোনাম: $title',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.green.shade800,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'রিপোর্ট তারিখ: $reportDate',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'বিস্তারিত:',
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

                    const SizedBox(height: 16),

                    // Original Images
                    if (images.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'আপনার পাঠানো ছবি:',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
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
                                  _showZoomableImage(context, imgUrl, 'ছবি ${index + 1}');
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    'http://68.178.163.174:8080$imgUrl',
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: Colors.grey.shade300,
                                        child: const Icon(Icons.error),
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),

                    // Adviser's Treatment
                    if (currentTreatment.isNotEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.medical_services, color: Colors.blue.shade700),
                                const SizedBox(width: 8),
                                const Text(
                                  'পরামর্শকের চিকিৎসা:',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              currentTreatment,
                              style: const TextStyle(
                                fontSize: 14.5,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 16),

                    // Treatment Replies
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
                            ? const Text(
                          'কোন কথোপকথন নেই',
                          style: TextStyle(color: Colors.grey),
                        )
                            : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: treatmentReplies.length,
                          itemBuilder: (context, index) {
                            final reply = treatmentReplies[index];
                            final isFarmer = reply['repliedBy'] == 'FARMER';
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isFarmer ? Colors.green.shade50 : Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isFarmer ? Colors.green.shade300 : Colors.blue.shade300,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        isFarmer ? 'আপনি' : 'পরামর্শক',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isFarmer ? Colors.green.shade800 : Colors.blue.shade800,
                                        ),
                                      ),
                                      Text(
                                        _formatDate(reply['replyDate']),
                                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(reply['message']),
                                  if (reply['imageUrls'] != null && reply['imageUrls'].isNotEmpty)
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
                                              _showZoomableImage(context, imageUrl, 'রিপ্লাই ছবি');
                                            },
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(8),
                                              child: Image.network(
                                                'http://68.178.163.174:8080$imageUrl',
                                                width: 80,
                                                height: 80,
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
                            );
                          },
                        ),
                      ],
                    ),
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
                      Expanded(
                        child: TextField(
                          controller: replyController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            hintText: 'আপনার উত্তর লিখুন...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.photo),
                            onPressed: pickReplyImages,
                            tooltip: 'ছবি যুক্ত করুন',
                          ),
                          ElevatedButton(
                            onPressed: submitFarmerReply,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            child: const Text('পাঠান'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }
}