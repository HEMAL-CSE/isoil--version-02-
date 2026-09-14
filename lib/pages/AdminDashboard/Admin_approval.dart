import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';

class AdminApproval extends StatefulWidget {
  const AdminApproval({super.key});

  @override
  State<AdminApproval> createState() => _AdminApprovalState();
}

class _AdminApprovalState extends State<AdminApproval> {
  List<dynamic> requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotApprovedFarmers();
  }

  Future<void> _fetchNotApprovedFarmers() async {
    try {
      final response = await http.get(
        Uri.parse('http://68.178.163.174:8080/farmer/not_approved'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseData = json.decode(response.body);
        print(responseData);
        setState(() {
          requests = responseData.map((farmer) {
            return {
              "id": farmer['id'],
              "name": farmer['username'] ?? 'Unknown',
              "address": farmer['address'] ?? 'Unknown',
              "phone": farmer['phoneNumber'] ?? 'Unknown',
              "land": farmer['landArea'] ?? 'Unknown',
              "experience": farmer['experience'] ?? 'Unknown',

              "user_code": farmer['userCode'] ?? 'Unknown',
              "user_id": farmer['userId'],
              "status": "Pending"
            };
          }).toList();
          _isLoading = false;
        });
      } else {
        throw Exception('Failed to load farmers');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      Fluttertoast.showToast(
        msg: "Error loading farmers: $e",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  Future<void> handleRequest(int index, bool approved) async {
    final farmerId = requests[index]["id"];

    try {
      final response = await http.put(
        Uri.parse('http://68.178.163.174:8080/farmer/approve/$farmerId'),
      );

      if (response.statusCode == 200) {
        setState(() {
          requests[index]["status"] = approved ? "Approved" : "Rejected";
        });

        Fluttertoast.showToast(
          msg: "${requests[index]["name"]} has been ${requests[index]["status"]}.",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );

        // Remove approved/rejected farmer from list after a delay
        if (approved) {
          Future.delayed(Duration(seconds: 2), () {
            setState(() {
              requests.removeAt(index);
            });
          });
        }
      } else {
        throw Exception('Failed to update farmer status');
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Error updating farmer: $e",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: const Text(
          "কৃষক অনুরোধ তালিকা",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : requests.isEmpty
          ? const Center(
        child: Text(
          "কোনো অনুরোধ নেই",
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      )
          : RefreshIndicator(
        onRefresh: _fetchNotApprovedFarmers,
        child: ListView.builder(
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final item = requests[index];

            // Status color
            Color statusColor;
            switch (item["status"]) {
              case "Approved":
                statusColor = Colors.green;
                break;
              case "Rejected":
                statusColor = Colors.red;
                break;
              default:
                statusColor = Colors.orange;
            }

            return Card(
              elevation: 3,
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      "কৃষকের নাম: ${item["name"] ?? "Unknown"}",
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),

                    Text(
                      "ঠিকানা: ${item["address"] ?? "Unknown"}",
                      style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),

                    // Address
                    Text(
                      "মোবাইল নম্বর: ${item["phone"] ?? "Unknown"}",
                      style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),

                    // Land area
                    Text(
                      "জমির পরিমাণ: ${item["land"] ?? "Unknown"}",
                      style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),

                    Text(
                      "কৃষি ক্ষেত্রে অভিজ্ঞতা (বছর): ${item["experience"] ?? "Unknown"}",
                      style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),

                    Text(
                      "ইউজার কোড: ${item["user_code"] ?? "Unknown"}",
                      style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),

                    // Status
                    Row(
                      children: [
                        const Text(
                          "Status: ",
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          item["status"] ?? "Pending",
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: statusColor),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Action heading
                    const Text(
                      "Action",
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),

                    // Buttons (responsive)
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: item["status"] == "Pending"
                                ? () => handleRequest(index, true)
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              "Approve",
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: item["status"] == "Pending"
                                ? () => handleRequest(index, false)
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              "Reject",
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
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
    );
  }
}