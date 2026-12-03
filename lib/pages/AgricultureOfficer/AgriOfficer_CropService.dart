// // // import 'package:flutter/material.dart';
// // // import 'package:url_launcher/url_launcher.dart';
// // //
// // // class AgriOfficer_CropService extends StatefulWidget {
// // //   const AgriOfficer_CropService({Key? key}) : super(key: key);
// // //
// // //   @override
// // //   State<AgriOfficer_CropService> createState() =>
// // //       _AgriOfficer_CropServiceState();
// // // }
// // //
// // // class _AgriOfficer_CropServiceState extends State<AgriOfficer_CropService> {
// // //   final List<Map<String, dynamic>> submissions = [
// // //     {
// // //       'name': 'মো. রহিম উদ্দিন আব্দুল কাদের',
// // //       'crop': 'ধান চাষ',
// // //       'details':
// // //           'এই বছর ধান চাষের জন্য সার এবং বীজ সংক্রান্ত সহায়তা প্রয়োজন। মাঠ পর্যায়ে সেচ ব্যবস্থারও উন্নতি দরকার। '
// // //           'এই বছর ধান চাষের জন্য সার এবং বীজ সংক্রান্ত সহায়তা প্রয়োজন। মাঠ পর্যায়ে সেচ ব্যবস্থারও উন্নতি দরকার।',
// // //       'date': '২৫/১০/২০২৫',
// // //       'images': [
// // //         'https://i.ibb.co/4mBYHd3/rice-field.jpg',
// // //         'https://i.ibb.co/W3MbLTx/rice2.jpg',
// // //       ],
// // //     },
// // //     {
// // //       'name': 'আব্দুল কাদের',
// // //       'crop': 'গম চাষ',
// // //       'details':
// // //           'গম চাষের জন্য উন্নত মানের বীজ এবং সেচ ব্যবস্থা নিয়ে পরামর্শ চাই। নতুন জাতের ফলন কেমন হবে সেটাও জানতে চাই।',
// // //       'date': '২৪/১০/২০২৫',
// // //       'images': ['https://i.ibb.co/MVhb6zJ/wheat.jpg'],
// // //     },
// // //     {
// // //       'name': 'মো. হানিফ মিয়া',
// // //       'crop': 'পাট চাষ',
// // //       'details':
// // //           'এই বছর পাটের ফলন ভালো। তবে বাজার মূল্য এবং সংরক্ষণ পদ্ধতি নিয়ে দিকনির্দেশনা প্রয়োজন।',
// // //       'date': '২৩/১০/২০২৫',
// // //       'images': [],
// // //     },
// // //   ];
// // //
// // //   final Set<int> expandedItems = {};
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Scaffold(
// // //       backgroundColor: Colors.grey[100],
// // //       appBar: AppBar(
// // //         backgroundColor: const Color(0xFF4CAF50),
// // //         elevation: 0,
// // //         title: Row(
// // //           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
// // //           children: [
// // //             GestureDetector(
// // //               onTap: () async {
// // //                 var _url = Uri.parse('https://rda.gov.bd/');
// // //                 if (!await launchUrl(_url))
// // //                   throw Exception('Could not launch $_url');
// // //               },
// // //               child: Image.asset(
// // //                 'assets/rdalogo.webp',
// // //                 height: 22,
// // //                 fit: BoxFit.contain,
// // //               ),
// // //             ),
// // //             const SizedBox(width: 10),
// // //             const Text(
// // //               'কৃষি পরামর্শক',
// // //               style: TextStyle(
// // //                 color: Colors.white,
// // //                 fontWeight: FontWeight.bold,
// // //               ),
// // //             ),
// // //             const SizedBox(width: 10),
// // //             GestureDetector(
// // //               onTap: () async {
// // //                 var _url = Uri.parse('https://www.websoftbd.net/');
// // //                 if (!await launchUrl(_url))
// // //                   throw Exception('Could not launch $_url');
// // //               },
// // //               child: Image.asset(
// // //                 'assets/images/wsbd.png',
// // //                 height: 20,
// // //                 fit: BoxFit.contain,
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //         actions: [
// // //           IconButton(
// // //             icon: const Icon(Icons.notifications, color: Colors.white),
// // //             onPressed: () {},
// // //           ),
// // //         ],
// // //       ),
// // //       body: ListView.builder(
// // //         padding: const EdgeInsets.all(16),
// // //         itemCount: submissions.length,
// // //         itemBuilder: (context, index) {
// // //           final item = submissions[index];
// // //           final isExpanded = expandedItems.contains(index);
// // //           final hasImages = (item['images'] ?? []).isNotEmpty;
// // //
// // //           return GestureDetector(
// // //             onTap: () {
// // //               Navigator.push(
// // //                 context,
// // //                 MaterialPageRoute(builder: (_) => CropDetailPage(item: item)),
// // //               );
// // //             },
// // //             child: Container(
// // //               margin: const EdgeInsets.only(bottom: 16),
// // //               decoration: BoxDecoration(
// // //                 color: Colors.green.shade50,
// // //                 borderRadius: BorderRadius.circular(14),
// // //                 border: Border.all(color: Colors.green.shade300, width: 1.3),
// // //                 boxShadow: [
// // //                   BoxShadow(
// // //                     color: Colors.green.withValues(alpha: 0.15),
// // //                     blurRadius: 6,
// // //                     offset: const Offset(2, 4),
// // //                   ),
// // //                 ],
// // //               ),
// // //               padding: const EdgeInsets.all(16),
// // //               child: Column(
// // //                 crossAxisAlignment: CrossAxisAlignment.start,
// // //                 children: [
// // //                   // Name + Date
// // //                   Row(
// // //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                     children: [
// // //                       Expanded(
// // //                         child: Row(
// // //                           crossAxisAlignment: CrossAxisAlignment.start, //
// // //                           children: [
// // //                             Text(
// // //                               'কৃষকের নাম: ',
// // //                               style: TextStyle(
// // //                                 fontSize: 15,
// // //                                 fontWeight: FontWeight.w600,
// // //                                 color: Color(0xFF1B5E20),
// // //                               ),
// // //                             ),
// // //                             Flexible(
// // //                               child: Text(
// // //                                 item['name'],
// // //                                 style: const TextStyle(
// // //                                   fontSize: 15,
// // //                                   fontWeight: FontWeight.bold,
// // //                                   color: Color(0xFF1B5E20), // Dark Green
// // //                                 ),
// // //                                 overflow: TextOverflow.ellipsis,
// // //                                 maxLines: 1,
// // //                               ),
// // //                             ),
// // //                           ],
// // //                         ),
// // //                       ),
// // //
// // //                       // তারিখ
// // //                       Text(
// // //                         item['date'],
// // //                         style: TextStyle(color: Colors.grey[600]),
// // //                       ),
// // //                     ],
// // //                   ),
// // //                   const SizedBox(height: 10),
// // //                   Row(
// // //                     children: [
// // //                       Text(
// // //                         'ফসলের বিষয়: ',
// // //                         style: TextStyle(
// // //                           fontSize: 14,
// // //                           fontWeight: FontWeight.w700,
// // //                           color: Colors.green.shade900,
// // //                         ),
// // //                       ),
// // //                       Expanded(
// // //                         child: Text(
// // //                           item['crop'],
// // //                           style: TextStyle(
// // //                             fontSize: 14,
// // //                             fontWeight: FontWeight.w700,
// // //                             color: Colors.green.shade900,
// // //                           ),
// // //                         ),
// // //                       ),
// // //                     ],
// // //                   ),
// // //                   const SizedBox(height: 8),
// // //                   Text(
// // //                     'বিস্তারিত:',
// // //                     style: TextStyle(
// // //                       fontSize: 13,
// // //                       fontWeight: FontWeight.w600,
// // //                       color: Colors.grey[700],
// // //                     ),
// // //                   ),
// // //                   const SizedBox(height: 4),
// // //                   Text(
// // //                     isExpanded
// // //                         ? item['details']
// // //                         : (item['details'].length > 65
// // //                               ? '${item['details'].substring(0, 65)}...'
// // //                               : item['details']),
// // //                     style: const TextStyle(fontSize: 15, height: 1.4),
// // //                   ),
// // //                   if (item['details'].length > 65)
// // //                     TextButton(
// // //                       style: TextButton.styleFrom(padding: EdgeInsets.zero),
// // //                       onPressed: () {
// // //                         setState(() {
// // //                           if (isExpanded) {
// // //                             expandedItems.remove(index);
// // //                           } else {
// // //                             expandedItems.add(index);
// // //                           }
// // //                         });
// // //                       },
// // //                       child: Text(
// // //                         isExpanded ? 'কম দেখুন ▲' : 'আরও দেখুন ▼',
// // //                         style: const TextStyle(
// // //                           fontSize: 14,
// // //                           color: Colors.green,
// // //                           fontWeight: FontWeight.w600,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   if (hasImages)
// // //                     TextButton.icon(
// // //                       onPressed: () {
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => CropDetailPage(item: item),
// // //                           ),
// // //                         );
// // //                       },
// // //                       icon: const Icon(Icons.image, color: Colors.green),
// // //                       label: const Text(
// // //                         'ছবি আছে',
// // //                         style: TextStyle(
// // //                           fontSize: 14,
// // //                           fontWeight: FontWeight.w600,
// // //                           color: Colors.green,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                 ],
// // //               ),
// // //             ),
// // //           );
// // //         },
// // //       ),
// // //     );
// // //   }
// // // }
// // //
// // // class CropDetailPage extends StatefulWidget {
// // //   final Map<String, dynamic> item;
// // //   const CropDetailPage({Key? key, required this.item}) : super(key: key);
// // //
// // //   @override
// // //   State<CropDetailPage> createState() => _CropDetailPageState();
// // // }
// // //
// // // class _CropDetailPageState extends State<CropDetailPage> {
// // //   final Set<int> visibleImages = {};
// // //   final TextEditingController adviceController = TextEditingController();
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final item = widget.item;
// // //     final images = (item['images'] ?? []) as List<dynamic>;
// // //
// // //     return Scaffold(
// // //       appBar: AppBar(
// // //         title: Text(item['name'], style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),),
// // //         backgroundColor: const Color(0xFF4CAF50),
// // //       ),
// // //       body: SafeArea(
// // //         child: SingleChildScrollView(
// // //           padding: const EdgeInsets.all(16),
// // //           child: Column(
// // //             crossAxisAlignment: CrossAxisAlignment.start,
// // //             children: [
// // //               Container(
// // //                 width: double.infinity,
// // //                 padding: const EdgeInsets.all(16),
// // //                 decoration: BoxDecoration(
// // //                   color: Colors.green.shade50,
// // //                   borderRadius: BorderRadius.circular(12),
// // //                   border: Border.all(color: Colors.green.shade300),
// // //                   boxShadow: [
// // //                     BoxShadow(
// // //                       color: Colors.green.withValues(alpha: 0.15),
// // //                       blurRadius: 6,
// // //                       offset: const Offset(2, 4),
// // //                     ),
// // //                   ],
// // //                 ),
// // //                 child: Column(
// // //                   crossAxisAlignment: CrossAxisAlignment.start,
// // //                   children: [
// // //                     Text(
// // //                       'কৃষকের নাম:',
// // //                       style: TextStyle(
// // //                         fontSize: 15,
// // //                         fontWeight: FontWeight.w600,
// // //                         color: Colors.green.shade900,
// // //                       ),
// // //                     ),
// // //
// // //                     const SizedBox(height: 4),
// // //                     Text(
// // //                       item['name'],
// // //                       style: TextStyle(
// // //                         fontSize: 16,
// // //                         fontWeight: FontWeight.bold,
// // //                         color: Colors.green.shade900,
// // //                       ),
// // //                     ),
// // //                     const SizedBox(height: 10),
// // //                     Text(
// // //                       'ফসলের বিষয়: ${item['crop']}',
// // //                       style: TextStyle(
// // //                         fontSize: 14,
// // //                         fontWeight: FontWeight.w700,
// // //                         color: Colors.green.shade800,
// // //                       ),
// // //                     ),
// // //                     const SizedBox(height: 10),
// // //                     Text(
// // //                       'বিস্তারিত:',
// // //                       style: TextStyle(
// // //                         fontSize: 13,
// // //                         fontWeight: FontWeight.w600,
// // //                         color: Colors.grey[700],
// // //                       ),
// // //                     ),
// // //                     const SizedBox(height: 4),
// // //                     Text(
// // //                       item['details'],
// // //                       style: const TextStyle(
// // //                         fontSize: 14.5,
// // //                         height: 1.5,
// // //                         color: Colors.black87,
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //               const SizedBox(height: 16),
// // //               if (images.isNotEmpty)
// // //                 Column(
// // //                   crossAxisAlignment: CrossAxisAlignment.start,
// // //                   children: [
// // //                     const Text(
// // //                       'ছবি:',
// // //                       style: TextStyle(
// // //                         fontSize: 15,
// // //                         fontWeight: FontWeight.w600,
// // //                         color: Colors.black87,
// // //                       ),
// // //                     ),
// // //                     const SizedBox(height: 8),
// // //                     ListView.builder(
// // //                       shrinkWrap: true,
// // //                       physics: const NeverScrollableScrollPhysics(),
// // //                       itemCount: images.length,
// // //                       itemBuilder: (context, index) {
// // //                         final imgUrl = images[index];
// // //                         final isVisible = visibleImages.contains(index);
// // //                         return Column(
// // //                           crossAxisAlignment: CrossAxisAlignment.start,
// // //                           children: [
// // //                             Row(
// // //                               children: [
// // //                                 IconButton(
// // //                                   icon: Icon(
// // //                                     isVisible
// // //                                         ? Icons.image_outlined
// // //                                         : Icons.image,
// // //                                     color: Colors.green,
// // //                                   ),
// // //                                   onPressed: () {
// // //                                     setState(() {
// // //                                       if (isVisible) {
// // //                                         visibleImages.remove(index);
// // //                                       } else {
// // //                                         visibleImages.add(index);
// // //                                       }
// // //                                     });
// // //                                   },
// // //                                 ),
// // //                                 Text(
// // //                                   isVisible ? 'ছবি লুকান' : 'ছবি দেখুন',
// // //                                   style: const TextStyle(
// // //                                     fontSize: 14,
// // //                                     color: Colors.green,
// // //                                     fontWeight: FontWeight.w600,
// // //                                   ),
// // //                                 ),
// // //                               ],
// // //                             ),
// // //                             if (isVisible)
// // //                               ClipRRect(
// // //                                 borderRadius: BorderRadius.circular(10),
// // //                                 child: Image.network(
// // //                                   imgUrl,
// // //                                   width: double.infinity,
// // //                                   fit: BoxFit.cover,
// // //                                 ),
// // //                               ),
// // //                             const SizedBox(height: 8),
// // //                           ],
// // //                         );
// // //                       },
// // //                     ),
// // //                   ],
// // //                 ),
// // //               const SizedBox(height: 16),
// // //               // TextField for officer advice
// // //               Text(
// // //                 'কৃষি কর্মকর্তার পরামর্শ লিখুন:',
// // //                 style: TextStyle(
// // //                   fontSize: 14,
// // //                   fontWeight: FontWeight.w600,
// // //                   color: Colors.green.shade700,
// // //                 ),
// // //               ),
// // //               const SizedBox(height: 6),
// // //               TextField(
// // //                 controller: adviceController,
// // //                 maxLines: 3,
// // //                 decoration: InputDecoration(
// // //                   hintText: 'পরামর্শ লিখুন...',
// // //                   filled: true,
// // //                   fillColor: Colors.grey.shade100,
// // //                   border: OutlineInputBorder(
// // //                     borderRadius: BorderRadius.circular(10),
// // //                     borderSide: BorderSide(color: Colors.green),
// // //                   ),
// // //                 ),
// // //               ),
// // //               SizedBox(height: 15,),
// // //
// // //               Padding(
// // //                 padding: const EdgeInsets.only(top: 25.0),
// // //                 child: SizedBox(
// // //                   width: double.infinity,
// // //                   child: Builder(
// // //                     builder: (BuildContext innerContext) {
// // //                       return ElevatedButton(
// // //                         onPressed: () {
// // //                           const snackBar = SnackBar(
// // //                             content: Text('আপনার তথ্য সফলভাবে জমা দেওয়া হয়েছে!'),
// // //                             duration: Duration(seconds: 3),
// // //                             backgroundColor: Color(0xFF388E3C),
// // //                           );
// // //                           ScaffoldMessenger.of(innerContext).showSnackBar(snackBar);
// // //                         },
// // //                         style: ElevatedButton.styleFrom(
// // //                           // backgroundColor: const Color(0xFF1B5E20),
// // //                           backgroundColor: const Color(0xFF388E3C),
// // //                           foregroundColor: Colors.white,
// // //                           padding: const EdgeInsets.symmetric(vertical: 16),
// // //                           elevation: 5,
// // //                           shape: RoundedRectangleBorder(
// // //                             borderRadius: BorderRadius.circular(10),
// // //                           ),
// // //                         ),
// // //                         child: const Text(
// // //                           "জমা দিন",
// // //                           style: TextStyle(
// // //                             fontSize: 18,
// // //                             fontWeight: FontWeight.w700,
// // //                             letterSpacing: 0.5,
// // //                           ),
// // //                         ),
// // //                       );
// // //                     },
// // //                   ),
// // //                 ),
// // //               )
// // //             ],
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }
// // import 'package:flutter/material.dart';
// // import 'package:url_launcher/url_launcher.dart';
// // import 'package:http/http.dart' as http;
// // import 'dart:convert';
// // import 'package:shared_preferences/shared_preferences.dart';
// //
// // class AgriOfficer_CropService extends StatefulWidget {
// //   const AgriOfficer_CropService({Key? key}) : super(key: key);
// //
// //   @override
// //   State<AgriOfficer_CropService> createState() =>
// //       _AgriOfficer_CropServiceState();
// // }
// //
// // class _AgriOfficer_CropServiceState extends State<AgriOfficer_CropService> {
// //   List<dynamic> submissions = [];
// //   final Set<int> expandedItems = {};
// //   bool isLoading = true;
// //   String errorMessage = '';
// //
// //   // Get adviser ID from SharedPreferences
// //   Future<String?> getAdviserId() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     return prefs.getString('adviser_id');
// //   }
// //
// //   // Fetch disease reports for this adviser from backend
// //   Future<void> fetchAdviserReports() async {
// //     setState(() {
// //       isLoading = true;
// //       errorMessage = '';
// //     });
// //
// //     try {
// //       final adviserId = await getAdviserId();
// //       if (adviserId == null) {
// //         setState(() {
// //           errorMessage = 'অফিসার আইডি পাওয়া যায়নি। আবার লগইন করুন';
// //           isLoading = false;
// //         });
// //         return;
// //       }
// //
// //       final response = await http.get(
// //         Uri.parse('http://68.178.163.174:8080/disease_report/adviser/$adviserId'),
// //         headers: {'Content-Type': 'application/json'},
// //       );
// //
// //       if (response.statusCode == 200) {
// //         final List<dynamic> responseData = jsonDecode(response.body);
// //         setState(() {
// //           submissions = responseData;
// //         });
// //       } else {
// //         setState(() {
// //           errorMessage = 'ডেটা লোড করতে সমস্যা: ${response.statusCode}';
// //         });
// //       }
// //     } catch (e) {
// //       setState(() {
// //         errorMessage = 'নেটওয়ার্ক ত্রুটি: $e';
// //       });
// //     } finally {
// //       setState(() {
// //         isLoading = false;
// //       });
// //     }
// //   }
// //
// //   // Update treatment for a report
// //   Future<void> updateTreatment(int reportId, String treatment) async {
// //     try {
// //       final response = await http.put(
// //         Uri.parse('http://68.178.163.174:8080/disease_report/$reportId/treatment'),
// //         headers: {'Content-Type': 'application/json'},
// //         body: jsonEncode({'treatment': treatment}),
// //       );
// //
// //       if (response.statusCode == 200) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(
// //             content: Text('✅ পরামর্শ সফলভাবে জমা দেওয়া হয়েছে!'),
// //             backgroundColor: Colors.green,
// //           ),
// //         );
// //         // Refresh the list
// //         fetchAdviserReports();
// //       } else {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(
// //             content: Text('ত্রুটি: ${response.statusCode}'),
// //             backgroundColor: Colors.red,
// //           ),
// //         );
// //       }
// //     } catch (e) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(
// //           content: Text('নেটওয়ার্ক ত্রুটি: $e'),
// //           backgroundColor: Colors.red,
// //         ),
// //       );
// //     }
// //   }
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     fetchAdviserReports();
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: Colors.grey[100],
// //       appBar: AppBar(
// //         backgroundColor: const Color(0xFF4CAF50),
// //         elevation: 0,
// //         title: Row(
// //           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
// //           children: [
// //             GestureDetector(
// //               onTap: () async {
// //                 var _url = Uri.parse('https://rda.gov.bd/');
// //                 if (!await launchUrl(_url))
// //                   throw Exception('Could not launch $_url');
// //               },
// //               child: Image.asset(
// //                 'assets/rdalogo.webp',
// //                 height: 22,
// //                 fit: BoxFit.contain,
// //               ),
// //             ),
// //             const SizedBox(width: 10),
// //             const Text(
// //               'কৃষি পরামর্শক',
// //               style: TextStyle(
// //                 color: Colors.white,
// //                 fontWeight: FontWeight.bold,
// //               ),
// //             ),
// //             const SizedBox(width: 10),
// //             GestureDetector(
// //               onTap: () async {
// //                 var _url = Uri.parse('https://www.websoftbd.net/');
// //                 if (!await launchUrl(_url))
// //                   throw Exception('Could not launch $_url');
// //               },
// //               child: Image.asset(
// //                 'assets/images/wsbd.png',
// //                 height: 20,
// //                 fit: BoxFit.contain,
// //               ),
// //             ),
// //           ],
// //         ),
// //         actions: [
// //           IconButton(
// //             icon: const Icon(Icons.refresh, color: Colors.white),
// //             onPressed: fetchAdviserReports,
// //           ),
// //           IconButton(
// //             icon: const Icon(Icons.notifications, color: Colors.white),
// //             onPressed: () {},
// //           ),
// //         ],
// //       ),
// //       body: isLoading
// //           ? const Center(child: CircularProgressIndicator())
// //           : errorMessage.isNotEmpty
// //           ? Center(
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Text(
// //               errorMessage,
// //               style: const TextStyle(color: Colors.red),
// //               textAlign: TextAlign.center,
// //             ),
// //             const SizedBox(height: 16),
// //             ElevatedButton(
// //               onPressed: fetchAdviserReports,
// //               child: const Text('আবার চেষ্টা করুন'),
// //             ),
// //           ],
// //         ),
// //       )
// //           : submissions.isEmpty
// //           ? const Center(
// //         child: Text(
// //           'কোন রিপোর্ট পাওয়া যায়নি',
// //           style: TextStyle(fontSize: 16),
// //         ),
// //       )
// //           : ListView.builder(
// //         padding: const EdgeInsets.all(16),
// //         itemCount: submissions.length,
// //         itemBuilder: (context, index) {
// //           final item = submissions[index];
// //           final isExpanded = expandedItems.contains(index);
// //           final hasImages = (item['imageUrls'] ?? []).isNotEmpty;
// //           final reportId = item['id'];
// //           final farmerName = item['farmerName'] ?? 'অজানা কৃষক';
// //           final title = item['title'] ?? 'রোগের রিপোর্ট';
// //           final description = item['description'] ?? 'কোন বিবরণ নেই';
// //           final reportDate = item['reportDate'] != null
// //               ? _formatDate(item['reportDate'])
// //               : 'তারিখ নেই';
// //           final status = item['status'] ?? 'pending';
// //           final currentTreatment = item['treatment'] ?? '';
// //
// //           return GestureDetector(
// //             onTap: () {
// //               Navigator.push(
// //                 context,
// //                 MaterialPageRoute(
// //                   builder: (_) => CropDetailPage(
// //                     item: item,
// //                     onTreatmentUpdate: (treatment) {
// //                       updateTreatment(reportId, treatment);
// //                     },
// //                     currentTreatment: currentTreatment,
// //                   ),
// //                 ),
// //               );
// //             },
// //             child: Container(
// //               margin: const EdgeInsets.only(bottom: 16),
// //               decoration: BoxDecoration(
// //                 color: _getStatusColor(status),
// //                 borderRadius: BorderRadius.circular(14),
// //                 border: Border.all(
// //                     color: Colors.green.shade300, width: 1.3),
// //                 boxShadow: [
// //                   BoxShadow(
// //                     color: Colors.green.withValues(alpha: 0.15),
// //                     blurRadius: 6,
// //                     offset: const Offset(2, 4),
// //                   ),
// //                 ],
// //               ),
// //               padding: const EdgeInsets.all(16),
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   // Name + Date + Status
// //                   Row(
// //                     mainAxisAlignment:
// //                     MainAxisAlignment.spaceBetween,
// //                     children: [
// //                       Expanded(
// //                         child: Row(
// //                           crossAxisAlignment:
// //                           CrossAxisAlignment.start,
// //                           children: [
// //                             Text(
// //                               'কৃষক: ',
// //                               style: TextStyle(
// //                                 fontSize: 15,
// //                                 fontWeight: FontWeight.w600,
// //                                 color: Color(0xFF1B5E20),
// //                               ),
// //                             ),
// //                             Flexible(
// //                               child: Text(
// //                                 farmerName,
// //                                 style: const TextStyle(
// //                                   fontSize: 15,
// //                                   fontWeight: FontWeight.bold,
// //                                   color: Color(0xFF1B5E20),
// //                                 ),
// //                                 overflow: TextOverflow.ellipsis,
// //                                 maxLines: 1,
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                       // Column(
// //                       //   crossAxisAlignment: CrossAxisAlignment.end,
// //                       //   children: [
// //                       //     Text(
// //                       //       reportDate,
// //                       //       style: TextStyle(color: Colors.grey[600]),
// //                       //     ),
// //                       //     const SizedBox(height: 4),
// //                       //     Container(
// //                       //       padding: const EdgeInsets.symmetric(
// //                       //           horizontal: 8, vertical: 2),
// //                       //       decoration: BoxDecoration(
// //                       //         color: _getStatusBadgeColor(status),
// //                       //         borderRadius: BorderRadius.circular(12),
// //                       //       ),
// //                       //       child: Text(
// //                       //         _getStatusText(status),
// //                       //         style: const TextStyle(
// //                       //           fontSize: 12,
// //                       //           color: Colors.white,
// //                       //           fontWeight: FontWeight.w600,
// //                       //         ),
// //                       //       ),
// //                       //     ),
// //                       //   ],
// //                       // ),
// //                     ],
// //                   ),
// //                   const SizedBox(height: 10),
// //                   Row(
// //                     children: [
// //                       Text(
// //                         'শিরোনাম: ',
// //                         style: TextStyle(
// //                           fontSize: 14,
// //                           fontWeight: FontWeight.w700,
// //                           color: Colors.green.shade900,
// //                         ),
// //                       ),
// //                       Expanded(
// //                         child: Text(
// //                           title,
// //                           style: TextStyle(
// //                             fontSize: 14,
// //                             fontWeight: FontWeight.w700,
// //                             color: Colors.green.shade900,
// //                           ),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                   const SizedBox(height: 8),
// //                   Text(
// //                     'বিস্তারিত:',
// //                     style: TextStyle(
// //                       fontSize: 13,
// //                       fontWeight: FontWeight.w600,
// //                       color: Colors.grey[700],
// //                     ),
// //                   ),
// //                   const SizedBox(height: 4),
// //                   Text(
// //                     isExpanded
// //                         ? description
// //                         : (description.length > 65
// //                         ? '${description.substring(0, 65)}...'
// //                         : description),
// //                     style: const TextStyle(
// //                         fontSize: 15, height: 1.4),
// //                   ),
// //                   if (description.length > 65)
// //                     TextButton(
// //                       style: TextButton.styleFrom(
// //                           padding: EdgeInsets.zero),
// //                       onPressed: () {
// //                         setState(() {
// //                           if (isExpanded) {
// //                             expandedItems.remove(index);
// //                           } else {
// //                             expandedItems.add(index);
// //                           }
// //                         });
// //                       },
// //                       child: Text(
// //                         isExpanded ? 'কম দেখুন ▲' : 'আরও দেখুন ▼',
// //                         style: const TextStyle(
// //                           fontSize: 14,
// //                           color: Colors.green,
// //                           fontWeight: FontWeight.w600,
// //                         ),
// //                       ),
// //                     ),
// //                   if (hasImages)
// //                     TextButton.icon(
// //                       onPressed: () {
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => CropDetailPage(
// //                               item: item,
// //                               onTreatmentUpdate: (treatment) {
// //                                 updateTreatment(
// //                                     reportId, treatment);
// //                               },
// //                               currentTreatment: currentTreatment,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                       icon: const Icon(Icons.image,
// //                           color: Colors.green),
// //                       label: const Text(
// //                         'ছবি আছে',
// //                         style: TextStyle(
// //                           fontSize: 14,
// //                           fontWeight: FontWeight.w600,
// //                           color: Colors.green,
// //                         ),
// //                       ),
// //                     ),
// //                   if (currentTreatment.isNotEmpty)
// //                     Container(
// //                       margin: const EdgeInsets.only(top: 8),
// //                       padding: const EdgeInsets.all(8),
// //                       decoration: BoxDecoration(
// //                         color: Colors.blue.shade50,
// //                         borderRadius: BorderRadius.circular(8),
// //                         border: Border.all(color: Colors.blue.shade200),
// //                       ),
// //                       child: Row(
// //                         children: [
// //                           Icon(Icons.medical_services,
// //                               color: Colors.blue.shade700, size: 16),
// //                           const SizedBox(width: 8),
// //                           Expanded(
// //                             child: Text(
// //                               'পরামর্শ: $currentTreatment',
// //                               style: TextStyle(
// //                                 fontSize: 13,
// //                                 color: Colors.blue.shade800,
// //                                 fontWeight: FontWeight.w500,
// //                               ),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                 ],
// //               ),
// //             ),
// //           );
// //         },
// //       ),
// //     );
// //   }
// //
// //   Color _getStatusColor(String status) {
// //     switch (status.toLowerCase()) {
// //       case 'completed':
// //         return Colors.green.shade50;
// //       case 'in_progress':
// //         return Colors.orange.shade50;
// //       case 'pending':
// //       default:
// //         return Colors.grey.shade50;
// //     }
// //   }
// //
// //   Color _getStatusBadgeColor(String status) {
// //     switch (status.toLowerCase()) {
// //       case 'completed':
// //         return Colors.green;
// //       case 'in_progress':
// //         return Colors.orange;
// //       case 'pending':
// //       default:
// //         return Colors.grey;
// //     }
// //   }
// //
// //   // String _getStatusText(String status) {
// //   //   switch (status.toLowerCase()) {
// //   //     case 'completed':
// //   //       return 'সম্পন্ন';
// //   //     case 'in_progress':
// //   //       return 'চলমান';
// //   //     case 'pending':
// //   //     default:
// //   //       return 'বিচারাধীন';
// //   //   }
// //   // }
// //
// //   String _formatDate(String dateString) {
// //     try {
// //       final date = DateTime.parse(dateString);
// //       return '${date.day}/${date.month}/${date.year}';
// //     } catch (e) {
// //       return dateString;
// //     }
// //   }
// // }
// //
// // class CropDetailPage extends StatefulWidget {
// //   final Map<String, dynamic> item;
// //   final Function(String) onTreatmentUpdate;
// //   final String currentTreatment;
// //
// //   const CropDetailPage({
// //     Key? key,
// //     required this.item,
// //     required this.onTreatmentUpdate,
// //     required this.currentTreatment,
// //   }) : super(key: key);
// //
// //   @override
// //   State<CropDetailPage> createState() => _CropDetailPageState();
// // }
// //
// // class _CropDetailPageState extends State<CropDetailPage> {
// //   final Set<int> visibleImages = {};
// //   final TextEditingController adviceController = TextEditingController();
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     adviceController.text = widget.currentTreatment;
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final item = widget.item;
// //     final images = (item['imageUrls'] ?? []) as List<dynamic>;
// //     final farmerName = item['farmerName'] ?? 'অজানা কৃষক';
// //     final title = item['title'] ?? 'রোগের রিপোর্ট';
// //     final description = item['description'] ?? 'কোন বিবরণ নেই';
// //     final reportDate = item['reportDate'] != null
// //         ? _formatDate(item['reportDate'])
// //         : 'তারিখ নেই';
// //
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: Text(farmerName,
// //             style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
// //         backgroundColor: const Color(0xFF4CAF50),
// //       ),
// //       body: SafeArea(
// //         child: SingleChildScrollView(
// //           padding: const EdgeInsets.all(16),
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Container(
// //                 width: double.infinity,
// //                 padding: const EdgeInsets.all(16),
// //                 decoration: BoxDecoration(
// //                   color: Colors.green.shade50,
// //                   borderRadius: BorderRadius.circular(12),
// //                   border: Border.all(color: Colors.green.shade300),
// //                   boxShadow: [
// //                     BoxShadow(
// //                       color: Colors.green.withValues(alpha: 0.15),
// //                       blurRadius: 6,
// //                       offset: const Offset(2, 4),
// //                     ),
// //                   ],
// //                 ),
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Text(
// //                       'কৃষকের নাম:',
// //                       style: TextStyle(
// //                         fontSize: 15,
// //                         fontWeight: FontWeight.w600,
// //                         color: Colors.green.shade900,
// //                       ),
// //                     ),
// //                     const SizedBox(height: 4),
// //                     Text(
// //                       farmerName,
// //                       style: TextStyle(
// //                         fontSize: 16,
// //                         fontWeight: FontWeight.bold,
// //                         color: Colors.green.shade900,
// //                       ),
// //                     ),
// //                     const SizedBox(height: 10),
// //                     Text(
// //                       'শিরোনাম: $title',
// //                       style: TextStyle(
// //                         fontSize: 14,
// //                         fontWeight: FontWeight.w700,
// //                         color: Colors.green.shade800,
// //                       ),
// //                     ),
// //                     const SizedBox(height: 10),
// //                     Text(
// //                       'রিপোর্ট তারিখ: $reportDate',
// //                       style: TextStyle(
// //                         fontSize: 14,
// //                         color: Colors.grey.shade700,
// //                       ),
// //                     ),
// //                     const SizedBox(height: 10),
// //                     Text(
// //                       'বিস্তারিত:',
// //                       style: TextStyle(
// //                         fontSize: 13,
// //                         fontWeight: FontWeight.w600,
// //                         color: Colors.grey[700],
// //                       ),
// //                     ),
// //                     const SizedBox(height: 4),
// //                     Text(
// //                       description,
// //                       style: const TextStyle(
// //                         fontSize: 14.5,
// //                         height: 1.5,
// //                         color: Colors.black87,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //               const SizedBox(height: 16),
// //               if (images.isNotEmpty)
// //                 Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     const Text(
// //                       'ছবি:',
// //                       style: TextStyle(
// //                         fontSize: 15,
// //                         fontWeight: FontWeight.w600,
// //                         color: Colors.black87,
// //                       ),
// //                     ),
// //                     const SizedBox(height: 8),
// //                     ListView.builder(
// //                       shrinkWrap: true,
// //                       physics: const NeverScrollableScrollPhysics(),
// //                       itemCount: images.length,
// //                       itemBuilder: (context, index) {
// //                         final imgUrl = images[index];
// //                         final isVisible = visibleImages.contains(index);
// //                         return Column(
// //                           crossAxisAlignment: CrossAxisAlignment.start,
// //                           children: [
// //                             Row(
// //                               children: [
// //                                 IconButton(
// //                                   icon: Icon(
// //                                     isVisible
// //                                         ? Icons.image_outlined
// //                                         : Icons.image,
// //                                     color: Colors.green,
// //                                   ),
// //                                   onPressed: () {
// //                                     setState(() {
// //                                       if (isVisible) {
// //                                         visibleImages.remove(index);
// //                                       } else {
// //                                         visibleImages.add(index);
// //                                       }
// //                                     });
// //                                   },
// //                                 ),
// //                                 Text(
// //                                   isVisible ? 'ছবি লুকান' : 'ছবি দেখুন',
// //                                   style: const TextStyle(
// //                                     fontSize: 14,
// //                                     color: Colors.green,
// //                                     fontWeight: FontWeight.w600,
// //                                   ),
// //                                 ),
// //                               ],
// //                             ),
// //                             if (isVisible)
// //                               ClipRRect(
// //                                 borderRadius: BorderRadius.circular(10),
// //                                 child: Image.network(
// //                                   'http://68.178.163.174:8080$imgUrl', // Adjust URL as needed
// //                                   width: double.infinity,
// //                                   height: 200,
// //                                   fit: BoxFit.cover,
// //                                   errorBuilder: (context, error, stackTrace) {
// //                                     return Container(
// //                                       height: 200,
// //                                       color: Colors.grey.shade300,
// //                                       child: const Center(
// //                                         child: Icon(Icons.error,
// //                                             color: Colors.grey),
// //                                       ),
// //                                     );
// //                                   },
// //                                 ),
// //                               ),
// //                             const SizedBox(height: 8),
// //                           ],
// //                         );
// //                       },
// //                     ),
// //                   ],
// //                 ),
// //               const SizedBox(height: 16),
// //               // TextField for officer advice
// //               Text(
// //                 'কৃষি কর্মকর্তার পরামর্শ লিখুন:',
// //                 style: TextStyle(
// //                   fontSize: 14,
// //                   fontWeight: FontWeight.w600,
// //                   color: Colors.green.shade700,
// //                 ),
// //               ),
// //               const SizedBox(height: 6),
// //               TextField(
// //                 controller: adviceController,
// //                 maxLines: 4,
// //                 decoration: InputDecoration(
// //                   hintText: 'রোগের চিকিৎসা ও পরামর্শ লিখুন...',
// //                   filled: true,
// //                   fillColor: Colors.grey.shade100,
// //                   border: OutlineInputBorder(
// //                     borderRadius: BorderRadius.circular(10),
// //                     borderSide: const BorderSide(color: Colors.green),
// //                   ),
// //                 ),
// //               ),
// //               const SizedBox(height: 15),
// //               Padding(
// //                 padding: const EdgeInsets.only(top: 25.0),
// //                 child: SizedBox(
// //                   width: double.infinity,
// //                   child: ElevatedButton(
// //                     onPressed: () {
// //                       if (adviceController.text.trim().isEmpty) {
// //                         ScaffoldMessenger.of(context).showSnackBar(
// //                           const SnackBar(
// //                             content: Text('পরামর্শ লিখুন'),
// //                             backgroundColor: Colors.red,
// //                           ),
// //                         );
// //                         return;
// //                       }
// //                       widget.onTreatmentUpdate(adviceController.text.trim());
// //                       Navigator.pop(context);
// //                     },
// //                     style: ElevatedButton.styleFrom(
// //                       backgroundColor: const Color(0xFF388E3C),
// //                       foregroundColor: Colors.white,
// //                       padding: const EdgeInsets.symmetric(vertical: 16),
// //                       elevation: 5,
// //                       shape: RoundedRectangleBorder(
// //                         borderRadius: BorderRadius.circular(10),
// //                       ),
// //                     ),
// //                     child: const Text(
// //                       "পরামর্শ জমা দিন",
// //                       style: TextStyle(
// //                         fontSize: 18,
// //                         fontWeight: FontWeight.w700,
// //                         letterSpacing: 0.5,
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               )
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   String _formatDate(String dateString) {
// //     try {
// //       final date = DateTime.parse(dateString);
// //       return '${date.day}/${date.month}/${date.year}';
// //     } catch (e) {
// //       return dateString;
// //     }
// //   }
// // }
//
// import 'dart:io';
//
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
//
// class AgriOfficer_CropService extends StatefulWidget {
//   const AgriOfficer_CropService({Key? key}) : super(key: key);
//
//   @override
//   State<AgriOfficer_CropService> createState() =>
//       _AgriOfficer_CropServiceState();
// }
//
// class _AgriOfficer_CropServiceState extends State<AgriOfficer_CropService> {
//   List<dynamic> submissions = [];
//   final Set<int> expandedItems = {};
//   bool isLoading = true;
//   String errorMessage = '';
//
//   // Get adviser ID from SharedPreferences
//   Future<String?> getAdviserId() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString('adviser_id');
//   }
//
//   // Fetch disease reports for this adviser from backend
//   Future<void> fetchAdviserReports() async {
//     setState(() {
//       isLoading = true;
//       errorMessage = '';
//     });
//
//     try {
//       final adviserId = await getAdviserId();
//       if (adviserId == null) {
//         setState(() {
//           errorMessage = 'অফিসার আইডি পাওয়া যায়নি। আবার লগইন করুন';
//           isLoading = false;
//         });
//         return;
//       }
//
//       final response = await http.get(
//         Uri.parse('http://68.178.163.174:8080/disease_report/adviser/$adviserId'),
//         headers: {'Content-Type': 'application/json'},
//       );
//
//       if (response.statusCode == 200) {
//         final List<dynamic> responseData = jsonDecode(response.body);
//         setState(() {
//           submissions = responseData;
//         });
//       } else {
//         setState(() {
//           errorMessage = 'ডেটা লোড করতে সমস্যা: ${response.statusCode}';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         errorMessage = 'নেটওয়ার্ক ত্রুটি: $e';
//       });
//     } finally {
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }
//
//   // Update treatment for a report
//   Future<void> updateTreatment(int reportId, String treatment) async {
//     try {
//       final response = await http.put(
//         Uri.parse('http://68.178.163.174:8080/disease_report/$reportId/treatment'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'treatment': treatment}),
//       );
//
//       if (response.statusCode == 200) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('✅ পরামর্শ সফলভাবে জমা দেওয়া হয়েছে!'),
//             backgroundColor: Colors.green,
//           ),
//         );
//         // Refresh the list
//         fetchAdviserReports();
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('ত্রুটি: ${response.statusCode}'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('নেটওয়ার্ক ত্রুটি: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }
//
//   List<File> selectedImages = [];
//
//
//   @override
//   void initState() {
//     super.initState();
//     fetchAdviserReports();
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
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF4CAF50),
//         elevation: 0,
//         title: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//           children: [
//             GestureDetector(
//               onTap: () async {
//                 var _url = Uri.parse('https://rda.gov.bd/');
//                 if (!await launchUrl(_url))
//                   throw Exception('Could not launch $_url');
//               },
//               child: Image.asset(
//                 'assets/rdalogo.webp',
//                 height: 22,
//                 fit: BoxFit.contain,
//               ),
//             ),
//             const SizedBox(width: 10),
//             const Text(
//               'কৃষি পরামর্শক',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(width: 10),
//             GestureDetector(
//               onTap: () async {
//                 var _url = Uri.parse('https://www.websoftbd.net/');
//                 if (!await launchUrl(_url))
//                   throw Exception('Could not launch $_url');
//               },
//               child: Image.asset(
//                 'assets/images/wsbd.png',
//                 height: 20,
//                 fit: BoxFit.contain,
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh, color: Colors.white),
//             onPressed: fetchAdviserReports,
//           ),
//           IconButton(
//             icon: const Icon(Icons.notifications, color: Colors.white),
//             onPressed: () {},
//           ),
//         ],
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : errorMessage.isNotEmpty
//           ? Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               errorMessage,
//               style: const TextStyle(color: Colors.red),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: fetchAdviserReports,
//               child: const Text('আবার চেষ্টা করুন'),
//             ),
//           ],
//         ),
//       )
//           : submissions.isEmpty
//           ? const Center(
//         child: Text(
//           'কোন রিপোর্ট পাওয়া যায়নি',
//           style: TextStyle(fontSize: 16),
//         ),
//       )
//           : ListView.builder(
//         padding: const EdgeInsets.all(16),
//         itemCount: submissions.length,
//         itemBuilder: (context, index) {
//           final item = submissions[index];
//           final isExpanded = expandedItems.contains(index);
//           final hasImages = (item['imageUrls'] ?? []).isNotEmpty;
//           final reportId = item['id'];
//           final farmerName = item['farmerName'] ?? 'অজানা কৃষক';
//           final title = item['title'] ?? 'রোগের রিপোর্ট';
//           final description = item['description'] ?? 'কোন বিবরণ নেই';
//           final reportDate = item['reportDate'] != null
//               ? _formatDate(item['reportDate'])
//               : 'তারিখ নেই';
//           final status = item['status'] ?? 'pending';
//           final currentTreatment = item['treatment'] ?? '';
//
//           return GestureDetector(
//             onTap: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => CropDetailPage(
//                     item: item,
//                     onTreatmentUpdate: (treatment) {
//                       updateTreatment(reportId, treatment);
//                     },
//                     currentTreatment: currentTreatment,
//                   ),
//                 ),
//               );
//             },
//             child: Container(
//               margin: const EdgeInsets.only(bottom: 16),
//               decoration: BoxDecoration(
//                 color: _getStatusColor(status),
//                 borderRadius: BorderRadius.circular(14),
//                 border: Border.all(
//                     color: Colors.green.shade300, width: 1.3),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.green.withValues(alpha: 0.15),
//                     blurRadius: 6,
//                     offset: const Offset(2, 4),
//                   ),
//                 ],
//               ),
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Name + Date + Status
//                   Row(
//                     mainAxisAlignment:
//                     MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         child: Row(
//                           crossAxisAlignment:
//                           CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'কৃষক: ',
//                               style: TextStyle(
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.w600,
//                                 color: Color(0xFF1B5E20),
//                               ),
//                             ),
//                             Flexible(
//                               child: Text(
//                                 farmerName,
//                                 style: const TextStyle(
//                                   fontSize: 15,
//                                   fontWeight: FontWeight.bold,
//                                   color: Color(0xFF1B5E20),
//                                 ),
//                                 overflow: TextOverflow.ellipsis,
//                                 maxLines: 1,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       Text(
//                         reportDate,
//                         style: TextStyle(color: Colors.grey[600]),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 10),
//                   Row(
//                     children: [
//                       Text(
//                         'শিরোনাম: ',
//                         style: TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w700,
//                           color: Colors.green.shade900,
//                         ),
//                       ),
//                       Expanded(
//                         child: Text(
//                           title,
//                           style: TextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w700,
//                             color: Colors.green.shade900,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'বিস্তারিত:',
//                     style: TextStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.grey[700],
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     isExpanded
//                         ? description
//                         : (description.length > 65
//                         ? '${description.substring(0, 65)}...'
//                         : description),
//                     style: const TextStyle(
//                         fontSize: 15, height: 1.4),
//                   ),
//                   if (description.length > 65)
//                     TextButton(
//                       style: TextButton.styleFrom(
//                           padding: EdgeInsets.zero),
//                       onPressed: () {
//                         setState(() {
//                           if (isExpanded) {
//                             expandedItems.remove(index);
//                           } else {
//                             expandedItems.add(index);
//                           }
//                         });
//                       },
//                       child: Text(
//                         isExpanded ? 'কম দেখুন ▲' : 'আরও দেখুন ▼',
//                         style: const TextStyle(
//                           fontSize: 14,
//                           color: Colors.green,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   if (hasImages)
//                     TextButton.icon(
//                       onPressed: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => CropDetailPage(
//                               item: item,
//                               onTreatmentUpdate: (treatment) {
//                                 updateTreatment(
//                                     reportId, treatment);
//                               },
//                               currentTreatment: currentTreatment,
//                             ),
//                           ),
//                         );
//                       },
//                       icon: const Icon(Icons.image,
//                           color: Colors.green),
//                       label: const Text(
//                         'ছবি আছে',
//                         style: TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.green,
//                         ),
//                       ),
//                     ),
//                   if (currentTreatment.isNotEmpty)
//                     Container(
//                       margin: const EdgeInsets.only(top: 8),
//                       padding: const EdgeInsets.all(8),
//                       decoration: BoxDecoration(
//                         color: Colors.blue.shade50,
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(color: Colors.blue.shade200),
//                       ),
//                       child: Row(
//                         children: [
//                           Icon(Icons.medical_services,
//                               color: Colors.blue.shade700, size: 16),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: Text(
//                               'পরামর্শ: $currentTreatment',
//                               style: TextStyle(
//                                 fontSize: 13,
//                                 color: Colors.blue.shade800,
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'completed':
//         return Colors.green.shade50;
//       case 'in_progress':
//         return Colors.orange.shade50;
//       case 'pending':
//       default:
//         return Colors.grey.shade50;
//     }
//   }
//
//   String _formatDate(String dateString) {
//     try {
//       final date = DateTime.parse(dateString);
//       return '${date.day}/${date.month}/${date.year}';
//     } catch (e) {
//       return dateString;
//     }
//   }
// }
//
// class CropDetailPage extends StatefulWidget {
//   final Map<String, dynamic> item;
//   final Function(String) onTreatmentUpdate;
//   final String currentTreatment;
//
//   const CropDetailPage({
//     Key? key,
//     required this.item,
//     required this.onTreatmentUpdate,
//     required this.currentTreatment,
//   }) : super(key: key);
//
//   @override
//   State<CropDetailPage> createState() => _CropDetailPageState();
// }
//
// class _CropDetailPageState extends State<CropDetailPage> {
//   final Set<int> visibleImages = {};
//   final TextEditingController adviceController = TextEditingController();
//
//   @override
//   void initState() {
//     super.initState();
//     adviceController.text = widget.currentTreatment;
//   }
//
//   void _showZoomableImage(BuildContext context, String imageUrl, String imageName) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return Dialog(
//           backgroundColor: Colors.transparent,
//           insetPadding: const EdgeInsets.all(20),
//           child: Stack(
//             children: [
//               // Zoomable image
//               InteractiveViewer(
//                 panEnabled: true,
//                 boundaryMargin: const EdgeInsets.all(100),
//                 minScale: 0.1,
//                 maxScale: 5,
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(12),
//                   child: Image.network(
//                     'http://68.178.163.174:8080$imageUrl',
//                     fit: BoxFit.contain,
//                     errorBuilder: (context, error, stackTrace) {
//                       return Container(
//                         width: double.infinity,
//                         height: 300,
//                         color: Colors.grey.shade300,
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const Icon(Icons.error, color: Colors.grey, size: 50),
//                             const SizedBox(height: 10),
//                             Text(
//                               'ছবি লোড করতে সমস্যা',
//                               style: TextStyle(
//                                 color: Colors.grey.shade700,
//                                 fontSize: 16,
//                               ),
//                             ),
//                           ],
//                         ),
//                       );
//                     },
//                     loadingBuilder: (context, child, loadingProgress) {
//                       if (loadingProgress == null) return child;
//                       return Container(
//                         width: double.infinity,
//                         height: 300,
//                         color: Colors.grey.shade200,
//                         child: Center(
//                           child: CircularProgressIndicator(
//                             value: loadingProgress.expectedTotalBytes != null
//                                 ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
//                                 : null,
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ),
//
//               // Close button
//               Positioned(
//                 top: 10,
//                 right: 10,
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: Colors.black54,
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: IconButton(
//                     icon: const Icon(Icons.close, color: Colors.white),
//                     onPressed: () {
//                       Navigator.of(context).pop();
//                     },
//                   ),
//                 ),
//               ),
//
//               // Image name/indicator at bottom
//               Positioned(
//                 bottom: 10,
//                 left: 0,
//                 right: 0,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                   decoration: BoxDecoration(
//                     color: Colors.black54,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Text(
//                     imageName,
//                     textAlign: TextAlign.center,
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 14,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final item = widget.item;
//     final images = (item['imageUrls'] ?? []) as List<dynamic>;
//     final farmerName = item['farmerName'] ?? 'অজানা কৃষক';
//     final title = item['title'] ?? 'রোগের রিপোর্ট';
//     final description = item['description'] ?? 'কোন বিবরণ নেই';
//     final reportDate = item['reportDate'] != null
//         ? _formatDate(item['reportDate'])
//         : 'তারিখ নেই';
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(farmerName,
//             style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
//         backgroundColor: const Color(0xFF4CAF50),
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: Colors.green.shade50,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.green.shade300),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.green.withValues(alpha: 0.15),
//                       blurRadius: 6,
//                       offset: const Offset(2, 4),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'কৃষকের নাম:',
//                       style: TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.green.shade900,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       farmerName,
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.green.shade900,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       'শিরোনাম: $title',
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w700,
//                         color: Colors.green.shade800,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       'রিপোর্ট তারিখ: $reportDate',
//                       style: TextStyle(
//                         fontSize: 14,
//                         color: Colors.grey.shade700,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       'বিস্তারিত:',
//                       style: TextStyle(
//                         fontSize: 13,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.grey[700],
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       description,
//                       style: const TextStyle(
//                         fontSize: 14.5,
//                         height: 1.5,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 16),
//               if (images.isNotEmpty)
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'ছবি:',
//                       style: TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     ListView.builder(
//                       shrinkWrap: true,
//                       physics: const NeverScrollableScrollPhysics(),
//                       itemCount: images.length,
//                       itemBuilder: (context, index) {
//                         final imgUrl = images[index];
//                         final isVisible = visibleImages.contains(index);
//                         final imageName = 'ছবি ${index + 1}';
//
//                         return Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               children: [
//                                 IconButton(
//                                   icon: Icon(
//                                     isVisible
//                                         ? Icons.image_outlined
//                                         : Icons.image,
//                                     color: Colors.green,
//                                   ),
//                                   onPressed: () {
//                                     setState(() {
//                                       if (isVisible) {
//                                         visibleImages.remove(index);
//                                       } else {
//                                         visibleImages.add(index);
//                                       }
//                                     });
//                                   },
//                                 ),
//                                 Text(
//                                   isVisible ? 'ছবি লুকান' : 'ছবি দেখুন',
//                                   style: const TextStyle(
//                                     fontSize: 14,
//                                     color: Colors.green,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                                 const Spacer(),
//                                 if (isVisible)
//                                   IconButton(
//                                     icon: const Icon(Icons.zoom_in, color: Colors.blue),
//                                     onPressed: () {
//                                       _showZoomableImage(context, imgUrl, imageName);
//                                     },
//                                     tooltip: 'জুম করতে ক্লিক করুন',
//                                   ),
//                               ],
//                             ),
//                             if (isVisible)
//                               GestureDetector(
//                                 onTap: () {
//                                   _showZoomableImage(context, imgUrl, imageName);
//                                 },
//                                 child: ClipRRect(
//                                   borderRadius: BorderRadius.circular(10),
//                                   child: Image.network(
//                                     'http://68.178.163.174:8080$imgUrl',
//                                     width: double.infinity,
//                                     height: 200,
//                                     fit: BoxFit.cover,
//                                     errorBuilder: (context, error, stackTrace) {
//                                       return Container(
//                                         height: 200,
//                                         color: Colors.grey.shade300,
//                                         child: const Center(
//                                           child: Column(
//                                             mainAxisAlignment: MainAxisAlignment.center,
//                                             children: [
//                                               Icon(Icons.error, color: Colors.grey),
//                                               SizedBox(height: 8),
//                                               Text('ছবি লোড করতে সমস্যা'),
//                                             ],
//                                           ),
//                                         ),
//                                       );
//                                     },
//                                   ),
//                                 ),
//                               ),
//                             const SizedBox(height: 8),
//                           ],
//                         );
//                       },
//                     ),
//                   ],
//                 ),
//               const SizedBox(height: 16),
//               // TextField for officer advice
//               Text(
//                 'কৃষি কর্মকর্তার পরামর্শ লিখুন:',
//                 style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.green.shade700,
//                 ),
//               ),
//               const SizedBox(height: 6),
//               TextField(
//                 controller: adviceController,
//                 maxLines: 4,
//                 decoration: InputDecoration(
//                   hintText: 'রোগের চিকিৎসা ও পরামর্শ লিখুন...',
//                   filled: true,
//                   fillColor: Colors.grey.shade100,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(10),
//                     borderSide: const BorderSide(color: Colors.green),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 15),
//
//               // Add Image Picker File on Agri_consultant Dashboard:
//
//               const Text(
//                 "ফসলের ছবি *",
//                 style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
//               ),
//               const SizedBox(height: 8),
//
//
//               Padding(
//                 padding: const EdgeInsets.only(top: 25.0),
//                 child: SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed: () {
//                       if (adviceController.text.trim().isEmpty) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                             content: Text('পরামর্শ লিখুন'),
//                             backgroundColor: Colors.red,
//                           ),
//                         );
//                         return;
//                       }
//                       widget.onTreatmentUpdate(adviceController.text.trim());
//                       Navigator.pop(context);
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF388E3C),
//                       foregroundColor: Colors.white,
//                       padding: const EdgeInsets.symmetric(vertical: 16),
//                       elevation: 5,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                     child: const Text(
//                       "পরামর্শ জমা দিন",
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.w700,
//                         letterSpacing: 0.5,
//                       ),
//                     ),
//                   ),
//                 ),
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   String _formatDate(String dateString) {
//     try {
//       final date = DateTime.parse(dateString);
//       return '${date.day}/${date.month}/${date.year}';
//     } catch (e) {
//       return dateString;
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:krishimanage/pages/AgricultureOfficer/AdviserCropDetailPage.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AgriOfficer_CropService extends StatefulWidget {
  const AgriOfficer_CropService({Key? key}) : super(key: key);

  @override
  State<AgriOfficer_CropService> createState() => _AgriOfficer_CropServiceState();
}

class _AgriOfficer_CropServiceState extends State<AgriOfficer_CropService> {
  List<dynamic> submissions = [];
  final Set<int> expandedItems = {};
  bool isLoading = true;
  String errorMessage = '';

  // Get adviser ID from SharedPreferences
  Future<String?> getAdviserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('adviser_id');
  }

  // Fetch disease reports for this adviser from backend
  Future<void> fetchAdviserReports() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final adviserId = await getAdviserId();
      if (adviserId == null) {
        setState(() {
          errorMessage = 'অফিসার আইডি পাওয়া যায়নি। আবার লগইন করুন';
          isLoading = false;
        });
        return;
      }

      final response = await http.get(
        Uri.parse('http://68.178.163.174:8080/disease_report/adviser/$adviserId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseData = jsonDecode(response.body);
        setState(() {
          submissions = responseData;
        });
      } else {
        setState(() {
          errorMessage = 'ডেটা লোড করতে সমস্যা: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'নেটওয়ার্ক ত্রুটি: $e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Update treatment for a report
  Future<void> updateTreatment(int reportId, String treatment) async {
    try {
      final response = await http.put(
        Uri.parse('http://68.178.163.174:8080/disease_report/$reportId/treatment'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'treatment': treatment}),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ পরামর্শ সফলভাবে জমা দেওয়া হয়েছে!'),
            backgroundColor: Colors.green,
          ),
        );
        // Refresh the list
        fetchAdviserReports();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ত্রুটি: ${response.statusCode}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('নেটওয়ার্ক ত্রুটি: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchAdviserReports();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF4CAF50),
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            GestureDetector(
              onTap: () async {
                var _url = Uri.parse('https://rda.gov.bd/');
                if (!await launchUrl(_url))
                  throw Exception('Could not launch $_url');
              },
              child: Image.asset(
                'assets/rdalogo.webp',
                height: 22,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'কৃষি পরামর্শক ড্যাশবোর্ড',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () async {
                var _url = Uri.parse('https://www.websoftbd.net/');
                if (!await launchUrl(_url))
                  throw Exception('Could not launch $_url');
              },
              child: Image.asset(
                'assets/images/wsbd.png',
                height: 20,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: fetchAdviserReports,
          ),
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              errorMessage,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: fetchAdviserReports,
              child: const Text('আবার চেষ্টা করুন'),
            ),
          ],
        ),
      )
          : submissions.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'কোন রিপোর্ট পাওয়া যায়নি',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            Text(
              'কৃষকদের কাছ থেকে নতুন রিপোর্টের জন্য অপেক্ষা করুন',
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      )
          : Column(
        children: [
          // Summary Cards
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                _buildSummaryCard(
                  'মোট রিপোর্ট',
                  submissions.length,
                  Colors.blue,
                  Icons.description,
                ),
                const SizedBox(width: 12),
                _buildSummaryCard(
                  'বিচারাধীন',
                  submissions.where((item) => item['status'] == 'PENDING').length,
                  Colors.orange,
                  Icons.pending_actions,
                ),
                const SizedBox(width: 12),
                _buildSummaryCard(
                  'চলমান',
                  submissions.where((item) =>
                  item['status'] == 'ADVISER_RESPONDED' ||
                      item['status'] == 'FARMER_FOLLOWED_UP').length,
                  Colors.green,
                  Icons.autorenew,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: submissions.length,
              itemBuilder: (context, index) {
                final item = submissions[index];
                final isExpanded = expandedItems.contains(index);
                final hasImages = (item['imageUrls'] ?? []).isNotEmpty;
                final reportId = item['id'];
                final farmerName = item['farmerName'] ?? 'অজানা কৃষক';
                final title = item['title'] ?? 'রোগের রিপোর্ট';
                final description = item['description'] ?? 'কোন বিবরণ নেই';
                final reportDate = item['reportDate'] != null
                    ? _formatDate(item['reportDate'])
                    : 'তারিখ নেই';
                final status = item['status'] ?? 'PENDING';
                final currentTreatment = item['treatment'] ?? '';

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdviserCropDetailPage(
                          item: item,
                          onTreatmentUpdate: (treatment) {
                            updateTreatment(reportId, treatment);
                          },
                          currentTreatment: currentTreatment,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: _getStatusColor(status),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: Colors.green.shade300, width: 1.3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withValues(alpha: 0.15),
                          blurRadius: 6,
                          offset: const Offset(2, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header with farmer info and status
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    farmerName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1B5E20),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'তারিখ: $reportDate',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusBadgeColor(status),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _getStatusText(status),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Title
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.green.shade900,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Description
                        Text(
                          isExpanded
                              ? description
                              : (description.length > 100
                              ? '${description.substring(0, 100)}...'
                              : description),
                          style: const TextStyle(
                              fontSize: 14, height: 1.4),
                        ),
                        if (description.length > 100)
                          TextButton(
                            style: TextButton.styleFrom(
                                padding: EdgeInsets.zero),
                            onPressed: () {
                              setState(() {
                                if (isExpanded) {
                                  expandedItems.remove(index);
                                } else {
                                  expandedItems.add(index);
                                }
                              });
                            },
                            child: Text(
                              isExpanded ? 'কম দেখুন ▲' : 'আরও দেখুন ▼',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                        // Indicators
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 12,
                          children: [
                            if (hasImages)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.image, size: 16, color: Colors.green),
                                  const SizedBox(width: 4),
                                  Text(
                                    'ছবি',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            if (currentTreatment.isNotEmpty)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.medical_services, size: 16, color: Colors.blue),
                                  const SizedBox(width: 4),
                                  Text(
                                    'পরামর্শ দেওয়া হয়েছে',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.blue.shade700,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),

                        // Quick action buttons
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AdviserCropDetailPage(
                                        item: item,
                                        onTreatmentUpdate: (treatment) {
                                          updateTreatment(reportId, treatment);
                                        },
                                        currentTreatment: currentTreatment,
                                      ),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  side: BorderSide(color: Colors.green.shade400),
                                ),
                                child: Text(
                                  currentTreatment.isEmpty ? 'পরামর্শ দিন' : 'বিস্তারিত দেখুন',
                                  style: TextStyle(
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.w600,
                                  ),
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
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, int count, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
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

  String _getStatusText(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return 'সম্পন্ন';
      case 'ADVISER_RESPONDED':
        return 'আপনি উত্তর দিয়েছেন';
      case 'FARMER_FOLLOWED_UP':
        return 'কৃষক উত্তর দিয়েছেন';
      case 'PENDING':
      default:
        return 'বিচারাধীন';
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
}