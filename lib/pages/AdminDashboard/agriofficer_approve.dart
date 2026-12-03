import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:krishimanage/services/admin_api_service.dart';

class AgriOfficerApprove extends StatefulWidget {
  const AgriOfficerApprove({super.key});

  @override
  State<AgriOfficerApprove> createState() => _AgriOfficerApproveState();
}

class _AgriOfficerApproveState extends State<AgriOfficerApprove> {
  List<dynamic> requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotApprovedAdvisers();
  }

  Future<void> _fetchNotApprovedAdvisers() async {
    try {
      final responseData = await AdminApiService.getUsers(
        role: 'ADVISER',
        approved: false,
      );
      if (!mounted) return;
      setState(() {
        requests = responseData.map((adviser) {
          return {
            "id": adviser['id'],
            "name": adviser['name'] ?? adviser['username'] ?? 'Unknown',
            "designation": "Agriculture Officer",
            "address": adviser['address'] ?? adviser['district'] ?? 'Unknown',
            "phone": adviser['phoneNumber'] ?? 'Unknown',
            "educational qualification":
                adviser['specialization'] ?? 'Unknown',
            "experience": adviser['experience'] ?? 'Unknown',
            "job location": adviser['presentAddress'] ?? 'Unknown',
            "total number farmar": adviser['landArea'] ?? 'Unknown',
            "user_code": adviser['email'] ?? 'Unknown',
            "user_id": adviser['id'],
            "status": "Pending"
          };
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      Fluttertoast.showToast(
        msg: "Error loading advisers: $e",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  Future<void> handleRequest(int index, bool approved) async {
    final rawId = requests[index]["id"];
    final int? adviserId =
        rawId is int ? rawId : int.tryParse(rawId.toString());
    if (adviserId == null) return;

    try {
      if (approved) {
        await AdminApiService.approveUser(adviserId);
      } else {
        await AdminApiService.revokeUser(adviserId);
      }

      if (!mounted) return;
      setState(() {
        requests[index]["status"] = approved ? "Approved" : "Rejected";
      });

      Fluttertoast.showToast(
        msg: "${requests[index]["name"]} has been ${requests[index]["status"]}.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: approved ? Colors.green : Colors.orange,
        textColor: Colors.white,
      );

      // Remove approved/rejected adviser from list after a delay
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        if (index < requests.length && requests[index]["id"] == rawId) {
          setState(() {
            requests.removeAt(index);
          });
        }
      });
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Error updating adviser: $e",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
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
          "কৃষি পরামর্শক অনুরোধ তালিকা",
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
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      )
          : RefreshIndicator(
        onRefresh: _fetchNotApprovedAdvisers,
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
                      "কৃষি পরামর্শকের নাম: ${item["name"] ?? "Unknown"}",
                      style: const TextStyle(
                          fontSize: 15.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),

                    // Address
                    Text(
                      "পদবি: ${item["designation"] ?? "Unknown"}",
                      style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),

                    Text(
                      "ঠিকানা: ${item["address"] ?? "Unknown"}",
                      style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),

                    Text(
                      "মোবাইল নম্বর: ${item["phone"] ?? "Unknown"}",
                      style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),

                    Text(
                      "শিক্ষাগত যোগ্যতা: ${item["educational qualification"] ?? "Unknown"}",
                      style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),

                    Text(
                      "অভিজ্ঞতা (বছর): ${item["experience"] ?? "Unknown"}",
                      style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),

                    Text(
                      "কর্মস্থল: ${item["job location"] ?? "Unknown"}",
                      style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),

                    Text(
                      "সর্বোচ্চ কৃষক সংখ্যা: ${item["total number farmar"] ?? "Unknown"}",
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
                    const SizedBox(height: 8),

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
                              style: TextStyle(color: Colors.white),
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
                              style: TextStyle(color: Colors.white),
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