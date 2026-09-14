// lib/main.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const Cropanalysis());
}


class Cropanalysis extends StatefulWidget {
  const Cropanalysis({super.key});

  @override
  State<Cropanalysis> createState() => _FertilizerScreenState();
}

class _FertilizerScreenState extends State<Cropanalysis> {
  String? selectedSeason;
  String? selectedCrop;
  String? selectedLandClass;
  double landAmount = 1;

  final seasons = ["খরিপ-১", "খরিপ-২", "রবি"];
  final crops = ["বোরো", "পতিত", "বোনা আমন", "পাট", "গম", "সরিষা", "পেঁয়াজ"];
  final landClasses = ["উঁচু জমি", "মাঝারি উঁচু জমি", "মাঝারি নিচু জমি", "নিচু জমি"];

  final Map<String, Map<String, double>> fertilizerData = {
    "বোরো": {
      "ইউরিয়া": 1529,
      "টিএসপি": 364,
      "এমওপি": 648,
      "জিপসাম": 272,
      "ম্যাগসাল": 0,
      "জিংক সাল": 29,
      "বোরিক এসিড": 0,
      "জৈব সার (গ্রাম)": 8000,
    },
    "পতিত": {
      "ইউরিয়া": 0,
      "টিএসপি": 0,
      "এমওপি": 0,
      "জিপসাম": 0,
      "ম্যাগসাল": 0,
      "জিংক সাল": 0,
      "বোরিক এসিড": 0,
      "জৈব সার (গ্রাম)": 0,
    },
    "বোনা আমন": {
      "ইউরিয়া": 316,
      "টিএসপি": 91,
      "এমওপি": 130,
      "জিপসাম": 91,
      "ম্যাগসাল": 0,
      "জিংক সাল": 19,
      "বোরিক এসিড": 1,
      "জৈব সার (গ্রাম)": 0,
    },
    "পাট": {
      "ইউরিয়া": 922,
      "টিএসপি": 219,
      "এমওপি": 324,
      "জিপসাম": 245,
      "ম্যাগসাল": 0,
      "জিংক সাল": 39,
      "বোরিক এসিড": 0,
      "জৈব সার (গ্রাম)": 0,
    },
    "গম": {
      "ইউরিয়া": 1054,
      "টিএসপি": 607,
      "এমওপি": 486,
      "জিপসাম": 227,
      "ম্যাগসাল": 0,
      "জিংক সাল": 48,
      "বোরিক এসিড": 48,
      "জৈব সার (গ্রাম)": 8000,
    },
    "সরিষা": {
      "ইউরিয়া": 791,
      "টিএসপি": 486,
      "এমওপি": 324,
      "জিপসাম": 340,
      "ম্যাগসাল": 0,
      "জিংক সাল": 58,
      "বোরিক এসিড": 24,
      "জৈব সার (গ্রাম)": 12000,
    },
    "পেঁয়াজ": {
      "ইউরিয়া": 79,
      "টিএসপি": 405,
      "এমওপি": 405,
      "জিপসাম": 453,
      "ম্যাগসাল": 0,
      "জিংক সাল": 48,
      "বোরিক এসিড": 36,
      "জৈব সার (কেজি)": 20000,
    },
  };

  Future<void> openGuide() async {
    final Uri url = Uri.parse("https://www.bfa-fertilizer.org/fertilizer-recommendation-guide/");
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception("Could not launch website");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        // ম্যানুয়ালি ব্যাক বাটন যোগ করুন
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
             Navigator.pop(context);
          },
        ),
        title: const Text(
          "সার সুপারিশ",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // -------- Input Card --------
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      _buildDropdown('মৌসুম', selectedSeason, seasons, (v) => setState(() => selectedSeason = v)),
                      const SizedBox(height: 10),
                      _buildDropdown('ফসলের জাত', selectedCrop, crops, (v) => setState(() => selectedCrop = v)),
                      const SizedBox(height: 10),
                      _buildDropdown('ভূমি শ্রেণী', selectedLandClass, landClasses, (v) => setState(() => selectedLandClass = v)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Expanded(child: Text('জমির পরিমাণ (শতাংশ)', style: TextStyle(fontSize: 14))),
                          SizedBox(
                            width: 110,
                            child: TextFormField(
                              initialValue: landAmount.toStringAsFixed(1),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              onChanged: (v) {
                                final parsed = double.tryParse(v.replaceAll(',', '.'));
                                setState(() => landAmount = (parsed != null && parsed > 0) ? parsed : 1);
                              },
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // -------- Fertilizer Table --------
              if (selectedCrop != null && fertilizerData.containsKey(selectedCrop))
                _buildFertilizerTable()
              else
                _emptyCard(),

              const SizedBox(height: 20),

              // -------- Note + Button --------
              Text(
                'নোট: প্রয়োগের আগে মাটি পরীক্ষা করুন।',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: openGuide,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text("ফার্টিলাইজার গাইড দেখুন", style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, String? value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey.shade800)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButton<String>(
            value: value,
            hint: const Text('নির্বাচন করুন'),
            isExpanded: true,
            underline: const SizedBox(),
            items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _emptyCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Text('ফসল নির্বাচন করুন — সারের মাত্রা দেখানো হবে।'),
      ),
    );
  }

  Widget _buildFertilizerTable() {
    final data = fertilizerData[selectedCrop]!;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(color: Colors.green.shade700, borderRadius: BorderRadius.circular(8)),
              child: const Text(
                'অনুমোদিত সারের মাত্রা (গ্রাম / শতাংশ)',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            Column(
              children: data.entries.map((e) {
                final name = e.key;
                final perPercent = e.value;
                final total = perPercent * landAmount;

                final displayPer = perPercent >= 1000
                    ? '${(perPercent / 1000).toStringAsFixed(2)} Kg'
                    : '${perPercent.toStringAsFixed(1)} g';

                final displayTotal = total >= 1000
                    ? '${(total / 1000).toStringAsFixed(2)} Kg'
                    : '${total.toStringAsFixed(1)} g';

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      Expanded(flex: 5, child: Text(name)),
                      Expanded(flex: 3, child: Text(displayPer, textAlign: TextAlign.right)),
                      const SizedBox(width: 12),
                      Expanded(flex: 3, child: Text(displayTotal, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold))),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
