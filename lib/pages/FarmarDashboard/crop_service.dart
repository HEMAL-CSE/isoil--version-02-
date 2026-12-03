// // import 'dart:io';
// // import 'package:flutter/material.dart';
// // import 'package:file_picker/file_picker.dart';
// //
// // class CropService extends StatefulWidget {
// //   const CropService({super.key});
// //
// //   @override
// //   State<CropService> createState() => _CropServiceState();
// // }
// //
// // class _CropServiceState extends State<CropService> {
// //   // Controllers
// //   final TextEditingController _descriptionController = TextEditingController();
// //
// //   // Dropdown data
// //   String? selectedCropId;
// //   final List<Map<String, String>> cropOptions = [
// //     {'id': '1', 'name': 'ধান'},
// //     {'id': '2', 'name': 'গম'},
// //     {'id': '3', 'name': 'ভুট্টা'},
// //     {'id': '4', 'name': 'আলু'},
// //   ];
// //
// //   // Multiple image files
// //   List<File> selectedImages = [];
// //
// //   // Officer selection
// //   final List<Map<String, String>> officers = [
// //     {'id': '1', 'name': 'Officer Rahim', 'designation': 'Agriculture Officer'},
// //     {'id': '2', 'name': 'Officer Karim', 'designation': 'Field Officer'},
// //     {'id': '3', 'name': 'Officer Ayesha', 'designation': 'Senior Officer'},
// //     {'id': '4', 'name': 'Officer Jahan', 'designation': 'Extension Officer'},
// //   ];
// //
// //   List<String> selectedOfficerIds = [];
// //
// //   // Pick multiple images
// //   Future<void> pickImages() async {
// //     FilePickerResult? result = await FilePicker.platform.pickFiles(
// //       allowMultiple: true,
// //       type: FileType.custom,
// //       allowedExtensions: ['jpg', 'jpeg', 'png'],
// //     );
// //
// //     if (result != null && result.files.isNotEmpty) {
// //       setState(() {
// //         selectedImages = result.paths
// //             .where((path) => path != null)
// //             .map((path) => File(path!))
// //             .toList();
// //       });
// //     }
// //   }
// //
// //   // Submit data
// //   void submitData() {
// //     if (selectedCropId == null ||
// //         _descriptionController.text.trim().isEmpty ||
// //         selectedImages.isEmpty ||
// //         selectedOfficerIds.isEmpty) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(
// //           content: Text("সব ফিল্ড পূরণ করুন"),
// //           backgroundColor: Colors.red,
// //         ),
// //       );
// //       return;
// //     }
// //
// //     // Show success popup
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       const SnackBar(
// //         content: Text("✅ সফলভাবে জমা হয়েছে!"),
// //         backgroundColor: Colors.green,
// //       ),
// //     );
// //
// //     // Clear fields
// //     setState(() {
// //       selectedCropId = null;
// //       _descriptionController.clear();
// //       selectedImages.clear();
// //       selectedOfficerIds.clear();
// //     });
// //   }
// //
// //   // Input decoration helper
// //   InputDecoration _inputDecoration(String hint) {
// //     return InputDecoration(
// //       hintText: hint,
// //       filled: true,
// //       fillColor: Colors.white,
// //       border: OutlineInputBorder(
// //         borderRadius: BorderRadius.circular(12),
// //         borderSide: const BorderSide(color: Colors.white, width: 2),
// //       ),
// //       enabledBorder: OutlineInputBorder(
// //         borderRadius: BorderRadius.circular(12),
// //         borderSide: const BorderSide(color: Colors.white, width: 2),
// //       ),
// //       focusedBorder: OutlineInputBorder(
// //         borderRadius: BorderRadius.circular(12),
// //         borderSide: const BorderSide(color: Colors.green, width: 2),
// //       ),
// //       contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
// //     );
// //   }
// //
// //   // Officer selection widget
// //   Widget buildOfficerSelection() {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         const Text(
// //           "কৃষি অফিসার নির্বাচন করুন *",
// //           style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
// //         ),
// //         const SizedBox(height: 10),
// //         Wrap(
// //           spacing: 12,
// //           runSpacing: 12,
// //           children: officers.map((officer) {
// //             final officerId = officer['id'] ?? '';
// //             final officerName = officer['name'] ?? ' অফিসার';
// //             final officerDesig = officer['designation'] ?? ' পদবি';
// //             final isSelected = selectedOfficerIds.contains(officerId);
// //
// //             return GestureDetector(
// //               onTap: () {
// //                 setState(() {
// //                   if (isSelected) {
// //                     selectedOfficerIds.remove(officerId);
// //                   } else {
// //                     selectedOfficerIds.add(officerId);
// //                   }
// //                 });
// //               },
// //               child: AnimatedContainer(
// //                 duration: const Duration(milliseconds: 200),
// //                 width: 200,
// //                 padding: const EdgeInsets.all(12),
// //                 decoration: BoxDecoration(
// //                   color: Colors.white,
// //                   borderRadius: BorderRadius.circular(14),
// //                   border: Border.all(
// //                     color: isSelected ? Colors.green : Colors.grey.shade300,
// //                     width: isSelected ? 2 : 1,
// //                   ),
// //                   boxShadow: [
// //                     BoxShadow(
// //                       color: Colors.grey.shade200,
// //                       blurRadius: 6,
// //                       offset: const Offset(0, 2),
// //                     ),
// //                   ],
// //                 ),
// //                 child: Row(
// //                   children: [
// //                     CircleAvatar(
// //                       radius: 18,
// //                       backgroundColor:
// //                       isSelected ? Colors.green : Colors.grey.shade400,
// //                       child: Icon(
// //                         isSelected ? Icons.check : Icons.person,
// //                         color: Colors.white,
// //                       ),
// //                     ),
// //                     const SizedBox(width: 10),
// //                     Expanded(
// //                       child: Column(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           Text(
// //                             officerName,
// //                             style: const TextStyle(
// //                               fontWeight: FontWeight.w600,
// //                               fontSize: 13.5,
// //                             ),
// //                           ),
// //                           Text(
// //                             officerDesig,
// //                             style: TextStyle(
// //                               color: Colors.grey.shade600,
// //                               fontSize: 12,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             );
// //           }).toList(),
// //         ),
// //       ],
// //     );
// //   }
// //
// //   // Build UI
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: const Color(0xFFF8F9FA),
// //       appBar: AppBar(
// //         elevation: 0,
// //         backgroundColor: Colors.green,
// //         foregroundColor: Colors.white,
// //         title: const Text(
// //           "ফসলের সেবা সম্পর্কিত তথ্য",
// //           style: TextStyle(fontWeight: FontWeight.w600),
// //         ),
// //       ),
// //       body: SingleChildScrollView(
// //         padding: const EdgeInsets.all(18),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             const Text(
// //               "ফসলের আইডি *",
// //               style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
// //             ),
// //             const SizedBox(height: 6),
// //             Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 12),
// //               decoration: BoxDecoration(
// //                 color: Colors.white,
// //                 borderRadius: BorderRadius.circular(12),
// //                 border: Border.all(color: Colors.white, width: 2),
// //               ),
// //               child: DropdownButtonHideUnderline(
// //                 child: DropdownButton<String>(
// //                   value: selectedCropId,
// //                   hint: const Text("ফসল নির্বাচন করুন"),
// //                   isExpanded: true,
// //                   items: cropOptions.map((item) {
// //                     final cropId = item['id'] ?? '';
// //                     final cropName = item['name'] ?? 'অজানা ফসল';
// //                     return DropdownMenuItem<String>(
// //                       value: cropId,
// //                       child: Text(cropName),
// //                     );
// //                   }).toList(),
// //                   onChanged: (value) {
// //                     setState(() {
// //                       selectedCropId = value;
// //                     });
// //                   },
// //                 ),
// //               ),
// //             ),
// //             const SizedBox(height: 15),
// //
// //             const Text(
// //               "ফসলের বিস্তারিত *",
// //               style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
// //             ),
// //             const SizedBox(height: 6),
// //             TextField(
// //               controller: _descriptionController,
// //               maxLines: 4,
// //               decoration: _inputDecoration("ফসলের বিষয়ে বিস্তারিত লিখুন..."),
// //             ),
// //             const SizedBox(height: 16),
// //
// //             const Text(
// //               "ফসলের ছবি *",
// //               style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
// //             ),
// //             const SizedBox(height: 8),
// //             GestureDetector(
// //               onTap: pickImages,
// //               child: Container(
// //                 width: double.infinity,
// //                 decoration: BoxDecoration(
// //                   color: Colors.white,
// //                   border: Border.all(color: Colors.grey.shade300),
// //                   borderRadius: BorderRadius.circular(12),
// //                 ),
// //                 child: Column(
// //                   children: [
// //                     if (selectedImages.isNotEmpty)
// //                       Padding(
// //                         padding: const EdgeInsets.all(10),
// //                         child: Wrap(
// //                           spacing: 10,
// //                           runSpacing: 10,
// //                           children: selectedImages
// //                               .map((img) => ClipRRect(
// //                             borderRadius: BorderRadius.circular(8),
// //                             child: Image.file(
// //                               img,
// //                               width: 90,
// //                               height: 90,
// //                               fit: BoxFit.cover,
// //                             ),
// //                           ))
// //                               .toList(),
// //                         ),
// //                       )
// //                     else
// //                       Padding(
// //                         padding: const EdgeInsets.symmetric(
// //                             vertical: 30, horizontal: 16),
// //                         child: Column(
// //                           mainAxisAlignment: MainAxisAlignment.center,
// //                           children: [
// //                             const Icon(
// //                               Icons.cloud_upload_outlined,
// //                               size: 40,
// //                               color: Colors.grey,
// //                             ),
// //                             const SizedBox(height: 8),
// //                             Text(
// //                               "ছবি নির্বাচন করুন বা এখানে যুক্ত করুন",
// //                               style: TextStyle(color: Colors.grey.shade700),
// //                             ),
// //                             const SizedBox(height: 4),
// //                             const Text(
// //                               "JPEG, PNG (max 50 MB)",
// //                               style:
// //                               TextStyle(fontSize: 12, color: Colors.grey),
// //                             ),
// //                             const SizedBox(height: 10),
// //                             OutlinedButton(
// //                               onPressed: pickImages,
// //                               style: OutlinedButton.styleFrom(
// //                                 shape: RoundedRectangleBorder(
// //                                   borderRadius: BorderRadius.circular(8),
// //                                 ),
// //                               ),
// //                               child: const Text("ছবি যুক্ত করুন", style: TextStyle(fontWeight: FontWeight.w500, color: Colors.black87),),
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //
// //             const SizedBox(height: 25),
// //             buildOfficerSelection(),
// //             const SizedBox(height: 30),
// //
// //             SizedBox(
// //               width: double.infinity,
// //               child: ElevatedButton(
// //                 onPressed: submitData,
// //                 style: ElevatedButton.styleFrom(
// //                   padding: const EdgeInsets.symmetric(vertical: 16),
// //                   backgroundColor: Colors.green,
// //                   shape: RoundedRectangleBorder(
// //                     borderRadius: BorderRadius.circular(18),
// //                   ),
// //                 ),
// //                 child: const Text(
// //                   "জমা দিন",
// //                   style: TextStyle(
// //                     fontSize: 15,
// //                     fontWeight: FontWeight.bold,
// //                     color: Colors.white,
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// class CropService extends StatefulWidget {
//   const CropService({super.key});
//
//   @override
//   State<CropService> createState() => _CropServiceState();
// }
//
// class _CropServiceState extends State<CropService> {
//   // Controllers
//   final TextEditingController _titleController = TextEditingController();
//   final TextEditingController _descriptionController = TextEditingController();
//
//   // Advisers list from API
//   List<dynamic> advisers = [];
//   // String? selectedAdviserId;
//   bool isLoading = false;
//   bool isLoadingAdvisers = false;
//
//   // Multiple image files
//   List<File> selectedImages = [];
//
//   List<int> selectedAdviserIds = [];
//
//   // Get farmer ID from SharedPreferences
//   Future<String?> getFarmerId() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString('farmer_id');
//   }
//
//   // Fetch advisers from backend API
//   Future<void> fetchAdvisers() async {
//     setState(() {
//       isLoadingAdvisers = true;
//     });
//
//     try {
//       final response = await http.get(
//         Uri.parse('http://68.178.163.174:8080/adviser/'),
//         headers: {'Content-Type': 'application/json'},
//       );
//
//       if (response.statusCode == 200) {
//         final List<dynamic> responseData = jsonDecode(response.body);
//         setState(() {
//           advisers = responseData;
//         });
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text("অফিসার লোড করতে সমস্যা: ${response.statusCode}"),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("নেটওয়ার্ক ত্রুটি: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       setState(() {
//         isLoadingAdvisers = false;
//       });
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     fetchAdvisers();
//   }
//
//   // Pick multiple images
//   Future<void> pickImages() async {
//     FilePickerResult? result = await FilePicker.platform.pickFiles(
//       allowMultiple: true,
//       type: FileType.custom,
//       allowedExtensions: ['jpg', 'jpeg', 'png'],
//     );
//
//     if (result != null && result.files.isNotEmpty) {
//       setState(() {
//         selectedImages = result.paths
//             .where((path) => path != null)
//             .map((path) => File(path!))
//             .toList();
//       });
//     }
//   }
//
//   // Submit data to backend
//   Future<void> submitData() async {
//     // Validate fields
//     if (_titleController.text.trim().isEmpty ||
//         _descriptionController.text.trim().isEmpty ||
//         selectedImages.isEmpty ||
//         selectedAdviserIds.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("সব ফিল্ড পূরণ করুন"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     // Get farmer ID
//     final farmerId = await getFarmerId();
//     if (farmerId == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("কৃষক আইডি পাওয়া যায়নি। আবার লগইন করুন"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     setState(() {
//       isLoading = true;
//     });
//
//     try {
//       int successCount = 0;
//       int totalCount = selectedAdviserIds.length;
//
//       // Send request for each adviser
//       for (var adviserId in selectedAdviserIds) {
//         try {
//           // Create multipart request
//           var request = http.MultipartRequest(
//             'POST',
//             Uri.parse('http://68.178.163.174:8080/disease_report'),
//           );
//
//           // Add text fields
//           request.fields['title'] = _titleController.text.trim();
//           request.fields['description'] = _descriptionController.text.trim();
//           request.fields['farmerId'] = farmerId.toString();
//           request.fields['adviserId'] = adviserId.toString();
//
//           // Add images
//           for (var image in selectedImages) {
//             var fileStream = http.ByteStream(image.openRead());
//             var length = await image.length();
//             var multipartFile = http.MultipartFile(
//               'images',
//               fileStream,
//               length,
//               filename: image.path.split('/').last,
//             );
//             request.files.add(multipartFile);
//           }
//
//           // Send request
//           var response = await request.send();
//           var responseString = await response.stream.bytesToString();
//
//           if (response.statusCode == 200) {
//             successCount++;
//           } else {
//             print("Failed for adviser $adviserId: ${response.statusCode}");
//           }
//         } catch (e) {
//           print("Error for adviser $adviserId: $e");
//         }
//       }
//
//       // Show result
//       if (successCount == totalCount) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text("✅ রোগের রিপোর্ট $successCount জন কৃষি পরামর্শককে সফলভাবে জমা হয়েছে!"),
//             backgroundColor: Colors.green,
//           ),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text("⚠️ $successCount/$totalCount জন কৃষি পরামর্শককে রিপোর্ট জমা হয়েছে"),
//             backgroundColor: Colors.orange,
//           ),
//         );
//       }
//
//       // Clear fields only if at least one was successful
//       if (successCount > 0) {
//         setState(() {
//           _titleController.clear();
//           _descriptionController.clear();
//           selectedImages.clear();
//           selectedAdviserIds.clear();
//         });
//       }
//
//     } catch (e) {
//       // Network or other errors
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("নেটওয়ার্ক ত্রুটি: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }
//
//   // Input decoration helper
//   InputDecoration _inputDecoration(String hint) {
//     return InputDecoration(
//       hintText: hint,
//       filled: true,
//       fillColor: Colors.white,
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(color: Colors.white, width: 2),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(color: Colors.white, width: 2),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(color: Colors.green, width: 2),
//       ),
//       contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//     );
//   }
//
//     Widget buildOfficerSelection() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//
//         const SizedBox(height: 10),
//         Wrap(
//           spacing: 12,
//           runSpacing: 12,
//           children: advisers.map((officer) {
//
//
//
//             final officerId = officer['id'] ?? '';
//             final officerName = officer['username'] ?? ' অফিসার';
//             final officerDesig = officer['expertize'] ?? ' পদবি';
//             final isSelected = selectedAdviserIds.contains(officerId);
//
//             return GestureDetector(
//               onTap: () {
//                 setState(() {
//                   if (isSelected) {
//                     selectedAdviserIds.remove(officerId);
//                   } else {
//                     selectedAdviserIds.add(officerId);
//                   }
//                 });
//               },
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 width: 200,
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(14),
//                   border: Border.all(
//                     color: isSelected ? Colors.green : Colors.grey.shade300,
//                     width: isSelected ? 2 : 1,
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.grey.shade200,
//                       blurRadius: 6,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: Row(
//                   children: [
//                     CircleAvatar(
//                       radius: 18,
//                       backgroundColor:
//                       isSelected ? Colors.green : Colors.grey.shade400,
//                       child: Icon(
//                         isSelected ? Icons.check : Icons.person,
//                         color: Colors.white,
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             officerName,
//                             style: const TextStyle(
//                               fontWeight: FontWeight.w600,
//                               fontSize: 13.5,
//                             ),
//                           ),
//                           Text(
//                             officerDesig,
//                             style: TextStyle(
//                               color: Colors.grey.shade600,
//                               fontSize: 12,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           }).toList(),
//         ),
//       ],
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F9FA),
//       appBar: AppBar(
//         elevation: 0,
//         backgroundColor: Colors.green,
//         foregroundColor: Colors.white,
//         title: const Text(
//           "ফসলের সেবা সম্পর্কিত তথ্য",
//           style: TextStyle(fontWeight: FontWeight.w600),
//         ),
//       ),
//       body: Stack(
//         children: [
//           SingleChildScrollView(
//             padding: const EdgeInsets.all(18),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   "ফসলের শিরোনাম *",
//                   style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
//                 ),
//                 const SizedBox(height: 6),
//                 TextField(
//                   controller: _titleController,
//                   decoration: _inputDecoration("ফসলের শিরোনাম লিখুন..."),
//                 ),
//                 const SizedBox(height: 15),
//
//                 const Text(
//                   "ফসলের বিস্তারিত বিবরণ *",
//                   style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
//                 ),
//                 const SizedBox(height: 6),
//                 TextField(
//                   controller: _descriptionController,
//                   maxLines: 4,
//                   decoration: _inputDecoration("ফসলের লক্ষণ ও বিস্তারিত লিখুন..."),
//                 ),
//                 const SizedBox(height: 16),
//
//                 const Text(
//                   "কৃষি অফিসার নির্বাচন করুন *",
//                   style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
//                 ),
//                 const SizedBox(height: 6),
//
//                 buildOfficerSelection(),
//                 const SizedBox(height: 30),
//                 // Container(
//                 //   padding: const EdgeInsets.symmetric(horizontal: 12),
//                 //   decoration: BoxDecoration(
//                 //     color: Colors.white,
//                 //     borderRadius: BorderRadius.circular(12),
//                 //     border: Border.all(color: Colors.white, width: 2),
//                 //   ),
//                 //   child: DropdownButtonHideUnderline(
//                 //     child: DropdownButton<String>(
//                 //       value: selectedAdviserId,
//                 //       hint: isLoadingAdvisers
//                 //           ? const Text("অফিসার লোড হচ্ছে...")
//                 //           : const Text("অফিসার নির্বাচন করুন"),
//                 //       isExpanded: true,
//                 //       items: advisers.map((adviser) {
//                 //         final adviserId = adviser['id']?.toString() ?? '';
//                 //         // final adviserName = adviser['name'] ?? 'অজানা অফিসার';
//                 //         final adviserDesignation = adviser['expertize'] ?? 'কৃষি অফিসার';
//                 //         return DropdownMenuItem<String>(
//                 //           value: adviserId,
//                 //           child: Column(
//                 //             crossAxisAlignment: CrossAxisAlignment.start,
//                 //             mainAxisSize: MainAxisSize.min,
//                 //             children: [
//                 //               // Text(
//                 //               //   adviserName,
//                 //               //   style: const TextStyle(
//                 //               //     fontWeight: FontWeight.w600,
//                 //               //   ),
//                 //               // ),
//                 //               Text(
//                 //                 adviserDesignation,
//                 //                 style: const TextStyle(
//                 //                   fontSize: 12,
//                 //                   color: Colors.grey,
//                 //                 ),
//                 //               ),
//                 //             ],
//                 //           ),
//                 //         );
//                 //       }).toList(),
//                 //       onChanged: (value) {
//                 //         setState(() {
//                 //           selectedAdviserId = value;
//                 //         });
//                 //       },
//                 //     ),
//                 //   ),
//                 // ),
//                 if (isLoadingAdvisers)
//                   const Padding(
//                     padding: EdgeInsets.only(top: 8.0),
//                     child: LinearProgressIndicator(),
//                   ),
//                 const SizedBox(height: 16),
//
//                 const Text(
//                   "ফসলের ছবি *",
//                   style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
//                 ),
//                 const SizedBox(height: 8),
//                 GestureDetector(
//                   onTap: pickImages,
//                   child: Container(
//                     width: double.infinity,
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       border: Border.all(color: Colors.grey.shade300),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Column(
//                       children: [
//                         if (selectedImages.isNotEmpty)
//                           Padding(
//                             padding: const EdgeInsets.all(10),
//                             child: Wrap(
//                               spacing: 10,
//                               runSpacing: 10,
//                               children: selectedImages
//                                   .map((img) => Stack(
//                                 children: [
//                                   ClipRRect(
//                                     borderRadius: BorderRadius.circular(8),
//                                     child: Image.file(
//                                       img,
//                                       width: 90,
//                                       height: 90,
//                                       fit: BoxFit.cover,
//                                     ),
//                                   ),
//                                   Positioned(
//                                     top: 0,
//                                     right: 0,
//                                     child: GestureDetector(
//                                       onTap: () {
//                                         setState(() {
//                                           selectedImages.remove(img);
//                                         });
//                                       },
//                                       child: Container(
//                                         decoration: const BoxDecoration(
//                                           color: Colors.red,
//                                           shape: BoxShape.circle,
//                                         ),
//                                         child: const Icon(
//                                           Icons.close,
//                                           size: 16,
//                                           color: Colors.white,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ))
//                                   .toList(),
//                             ),
//                           )
//                         else
//                           Padding(
//                             padding: const EdgeInsets.symmetric(
//                                 vertical: 30, horizontal: 16),
//                             child: Column(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 const Icon(
//                                   Icons.cloud_upload_outlined,
//                                   size: 40,
//                                   color: Colors.grey,
//                                 ),
//                                 const SizedBox(height: 8),
//                                 Text(
//                                   "ছবি নির্বাচন করুন বা এখানে যুক্ত করুন",
//                                   style: TextStyle(color: Colors.grey.shade700),
//                                 ),
//                                 const SizedBox(height: 4),
//                                 const Text(
//                                   "JPEG, PNG (max 10 MB)",
//                                   style:
//                                   TextStyle(fontSize: 12, color: Colors.grey),
//                                 ),
//                                 const SizedBox(height: 10),
//                                 OutlinedButton(
//                                   onPressed: pickImages,
//                                   style: OutlinedButton.styleFrom(
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(8),
//                                     ),
//                                   ),
//                                   child: const Text(
//                                     "ছবি যুক্ত করুন",
//                                     style: TextStyle(
//                                       fontWeight: FontWeight.w500,
//                                       color: Colors.black87,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                       ],
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(height: 30),
//
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed: isLoading ? null : submitData,
//                     style: ElevatedButton.styleFrom(
//                       padding: const EdgeInsets.symmetric(vertical: 16),
//                       backgroundColor: Colors.green,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(18),
//                       ),
//                     ),
//                     child: isLoading
//                         ? const SizedBox(
//                       height: 20,
//                       width: 20,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                       ),
//                     )
//                         : const Text(
//                       "রিপোর্ট জমা দিন",
//                       style: TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(height: 15),
//
//                 // Crop Service List Button
//                 SizedBox(
//                   width: double.infinity,
//                   child: OutlinedButton(
//                     onPressed: () {
//                       Navigator.pushNamed(context, '/farmer_crop_list');
//                     },
//                     style: OutlinedButton.styleFrom(
//                       padding: const EdgeInsets.symmetric(vertical: 16),
//                       side: const BorderSide(color: Colors.green, width: 2),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(18),
//                       ),
//                     ),
//                     child: const Text(
//                       "ফসল সেবা তালিকা",
//                       style: TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.green,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           if (isLoading)
//             Container(
//               color: Colors.black.withOpacity(0.5),
//               child: const Center(
//                 child: CircularProgressIndicator(),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CropService extends StatefulWidget {
  const CropService({super.key});

  @override
  State<CropService> createState() => _CropServiceState();
}

class _CropServiceState extends State<CropService> {
  // Controllers
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  // Advisers list from API
  List<dynamic> advisers = [];
  bool isLoading = false;
  bool isLoadingAdvisers = false;

  // Multiple image files
  List<File> selectedImages = [];
  List<int> selectedAdviserIds = [];

  // Get farmer ID from SharedPreferences
  Future<String?> getFarmerId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('farmer_id');
  }

  // Fetch advisers from backend API
  Future<void> fetchAdvisers() async {
    setState(() {
      isLoadingAdvisers = true;
    });

    try {
      final response = await http.get(
        Uri.parse('http://68.178.163.174:8080/adviser/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseData = jsonDecode(response.body);
        setState(() {
          advisers = responseData;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("অফিসার লোড করতে সমস্যা: ${response.statusCode}"),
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
        isLoadingAdvisers = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchAdvisers();
  }

  // Pick multiple images
  Future<void> pickImages() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        selectedImages = result.paths
            .where((path) => path != null)
            .map((path) => File(path!))
            .toList();
      });
    }
  }

  // Submit data to backend
  Future<void> submitData() async {
    // Validate fields
    if (_titleController.text.trim().isEmpty ||
        _descriptionController.text.trim().isEmpty ||
        selectedImages.isEmpty ||
        selectedAdviserIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("সব ফিল্ড পূরণ করুন"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Get farmer ID
    final farmerId = await getFarmerId();
    if (farmerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("কৃষক আইডি পাওয়া যায়নি। আবার লগইন করুন"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      int successCount = 0;
      int totalCount = selectedAdviserIds.length;

      // Send request for each adviser
      for (var adviserId in selectedAdviserIds) {
        try {
          // Create multipart request
          var request = http.MultipartRequest(
            'POST',
            Uri.parse('http://68.178.163.174:8080/disease_report'),
          );

          // Add text fields
          request.fields['title'] = _titleController.text.trim();
          request.fields['description'] = _descriptionController.text.trim();
          request.fields['farmerId'] = farmerId.toString();
          request.fields['adviserId'] = adviserId.toString();

          // Add images
          for (var image in selectedImages) {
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

          // Send request
          var response = await request.send();
          var responseString = await response.stream.bytesToString();

          if (response.statusCode == 200) {
            successCount++;
          } else {
            print("Failed for adviser $adviserId: ${response.statusCode}");
          }
        } catch (e) {
          print("Error for adviser $adviserId: $e");
        }
      }

      // Show result
      if (successCount == totalCount) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("✅ রোগের রিপোর্ট $successCount জন কৃষি পরামর্শককে সফলভাবে জমা হয়েছে!"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("⚠️ $successCount/$totalCount জন কৃষি পরামর্শককে রিপোর্ট জমা হয়েছে"),
            backgroundColor: Colors.orange,
          ),
        );
      }

      // Clear fields only if at least one was successful
      if (successCount > 0) {
        setState(() {
          _titleController.clear();
          _descriptionController.clear();
          selectedImages.clear();
          selectedAdviserIds.clear();
        });
      }

    } catch (e) {
      // Network or other errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("নেটওয়ার্ক ত্রুটি: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Input decoration helper
  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.white, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.white, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.green, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }

  Widget buildOfficerSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "কৃষি অফিসার নির্বাচন করুন *",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 10),
        isLoadingAdvisers
            ? const Center(child: CircularProgressIndicator())
            : Wrap(
          spacing: 12,
          runSpacing: 12,
          children: advisers.map((officer) {
            final officerId = officer['id'] ?? '';
            final officerName = officer['username'] ?? ' অফিসার';
            final officerDesig = officer['expertize'] ?? ' পদবি';
            final isSelected = selectedAdviserIds.contains(officerId);

            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    selectedAdviserIds.remove(officerId);
                  } else {
                    selectedAdviserIds.add(officerId);
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 200,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? Colors.green : Colors.grey.shade300,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade200,
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor:
                      isSelected ? Colors.green : Colors.grey.shade400,
                      child: Icon(
                        isSelected ? Icons.check : Icons.person,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            officerName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            officerDesig,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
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
          "ফসলের সেবা সম্পর্কিত তথ্য",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "ফসলের শিরোনাম *",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _titleController,
                  decoration: _inputDecoration("ফসলের শিরোনাম লিখুন..."),
                ),
                const SizedBox(height: 15),

                const Text(
                  "ফসলের বিস্তারিত বিবরণ *",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: _inputDecoration("ফসলের লক্ষণ ও বিস্তারিত লিখুন..."),
                ),
                const SizedBox(height: 16),

                buildOfficerSelection(),
                const SizedBox(height: 30),

                const Text(
                  "ফসলের ছবি *",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: pickImages,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        if (selectedImages.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: selectedImages
                                  .map((img) => Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      img,
                                      width: 90,
                                      height: 90,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          selectedImages.remove(img);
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
                              ))
                                  .toList(),
                            ),
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 30, horizontal: 16),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.cloud_upload_outlined,
                                  size: 40,
                                  color: Colors.grey,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "ছবি নির্বাচন করুন বা এখানে যুক্ত করুন",
                                  style: TextStyle(color: Colors.grey.shade700),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  "JPEG, PNG (max 10 MB)",
                                  style:
                                  TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton(
                                  onPressed: pickImages,
                                  style: OutlinedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text(
                                    "ছবি যুক্ত করুন",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : submitData,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                        : const Text(
                      "রিপোর্ট জমা দিন",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Crop Service List Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/farmer_crop_list');
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.green, width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text(
                      "ফসল সেবা তালিকা",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}