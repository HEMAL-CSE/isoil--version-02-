import 'package:flutter/material.dart';




// ------------------------------------------------------------
// প্রেডিকশন মডেল ক্লাস
// ------------------------------------------------------------
class PredictionModel {
  static String predictCrop({
    required double nitrogen,
    required double phosphorus,
    required double potassium,
    required double ph,
    required double temperature,
    required double humidity,
  }) {
    // মাটির অবস্থা বিশ্লেষণ
    String soilCondition = _analyzeSoil(nitrogen, phosphorus, potassium, ph);

    // আবহাওয়া অবস্থা বিশ্লেষণ
    String weatherCondition = _analyzeWeather(temperature, humidity);

    // ফসল প্রেডিকশন লজিক
    if (ph >= 6.0 && ph <= 7.5) {
      if (nitrogen >= 50 && phosphorus >= 40 && potassium >= 50) {
        if (temperature >= 25 && temperature <= 35) {
          return "ধান - উপযুক্ত ফসল\n\nমাটির অবস্থা: $soilCondition\nআবহাওয়া: $weatherCondition\n\nসুপারিশ: ইউরিয়া ২০ কেজি/একর, টিএসপি ১৫ কেজি/একর";
        }
      }
    }

    if (ph >= 6.5 && ph <= 7.5) {
      if (nitrogen >= 40 && phosphorus >= 35 && potassium >= 45) {
        if (temperature >= 20 && temperature <= 30) {
          return "গম - উপযুক্ত ফসল\n\nমাটির অবস্থা: $soilCondition\nআবহাওয়া: $weatherCondition\n\nসুপারিশ: ইউরিয়া ১৫ কেজি/একর, ডিএপি ২০ কেজি/একর";
        }
      }
    }

    if (ph >= 5.5 && ph <= 6.5) {
      if (nitrogen >= 45 && phosphorus >= 50 && potassium >= 40) {
        if (temperature >= 15 && temperature <= 25) {
          return "আলু - উপযুক্ত ফসল\n\nমাটির অবস্থা: $soilCondition\nআবহাওয়া: $weatherCondition\n\nসুপারিশ: এমওপি ২৫ কেজি/একর, জিপসাম ৫০ কেজি/একর";
        }
      }
    }

    if (ph >= 6.0 && ph <= 7.0) {
      if (nitrogen >= 35 && phosphorus >= 30 && potassium >= 35) {
        if (temperature >= 28 && temperature <= 38) {
          return "পাট - উপযুক্ত ফসল\n\nমাটির অবস্থা: $soilCondition\nআবহাওয়া: $weatherCondition\n\nসুপারিশ: ইউরিয়া ২৫ কেজি/একর, টিএসপি ১০ কেজি/একর";
        }
      }
    }

    return "কোনো উপযুক্ত ফসল পাওয়া যায়নি\n\nমাটির অবস্থা: $soilCondition\nআবহাওয়া: $weatherCondition\n\nসুপারিশ: মাটি পরীক্ষা করে পুষ্টি উপাদান বৃদ্ধি করুন";
  }

  static String _analyzeSoil(double nitrogen, double phosphorus, double potassium, double ph) {
    String condition = "";

    // pH বিশ্লেষণ
    if (ph < 5.5) condition += "অম্লীয় মাটি, ";
    else if (ph > 7.5) condition += "ক্ষারীয় মাটি, ";
    else condition += "উপযুক্ত pH, ";

    // নাইট্রোজেন বিশ্লেষণ
    if (nitrogen < 30) condition += "নাইট্রোজেনের অভাব, ";
    else if (nitrogen > 70) condition += "অতিরিক্ত নাইট্রোজেন, ";
    else condition += "পর্যাপ্ত নাইট্রোজেন, ";

    // ফসফরাস বিশ্লেষণ
    if (phosphorus < 25) condition += "ফসফরাসের অভাব, ";
    else if (phosphorus > 60) condition += "অতিরিক্ত ফসফরাস, ";
    else condition += "পর্যাপ্ত ফসফরাস, ";

    // পটাশিয়াম বিশ্লেষণ
    if (potassium < 30) condition += "পটাশিয়ামের অভাব";
    else if (potassium > 65) condition += "অতিরিক্ত পটাশিয়াম";
    else condition += "পর্যাপ্ত পটাশিয়াম";

    return condition;
  }

  static String _analyzeWeather(double temperature, double humidity) {
    String condition = "";

    if (temperature < 15) condition += "খুব ঠাণ্ডা, ";
    else if (temperature > 35) condition += "খুব গরম, ";
    else condition += "উপযুক্ত তাপমাত্রা, ";

    if (humidity < 40) condition += "শুষ্ক আবহাওয়া";
    else if (humidity > 80) condition += "আর্দ্র আবহাওয়া";
    else condition += "উপযুক্ত আর্দ্রতা";

    return condition;
  }
}

// ------------------------------------------------------------
// ড্যাশবোর্ড পৃষ্ঠা
// ------------------------------------------------------------
class PredctionModel extends StatelessWidget {
  const PredctionModel({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'ফসল বিশ্লেষণ',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Color(0xFF4CAF50),

      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "সিস্টেম ওভারভিউ",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            const Text(
              "আই সয়েল একটি এআই-চালিত মাটি বিশ্লেষণ টুল যা মাটির পুষ্টি, পরিবেশগত অবস্থা এবং ফসল সম্পর্কিত ডেটা প্রক্রিয়া করে। "
                  "এটি কৃষকদের মাটির উর্বরতা অনুকূল ফসলের ফলন উন্নত করার জন্য কার্যকরী বিশ্লেষণ প্রদান করে।",
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            // মাটি ডেটা ইনপুট কার্ড
            _infoCard(
              title: "মাটির ডেটা ইনপুট করুন",
              subtitle: "মাটির পুষ্টি মান এবং পরিবেশের বিবরণ লিখুন",
              icon: Icons.science_outlined,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SoilInputPage()),
                );
              },
            ),

            const SizedBox(height: 16),

            // এআই অন্তর্দৃষ্টি কার্ড
            _infoCard(
              title: "এআই বিশ্লেষণ",
              subtitle: "বুদ্ধিমান সুপারিশ পান",
              icon: Icons.auto_graph,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const InsightsPage()),
                );
              },
            ),

            const SizedBox(height: 16),

            // ফসল প্রেডিকশন কার্ড
            _infoCard(
              title: "ফসল প্রেডিকশন",
              subtitle: "মাটির অবস্থা অনুযায়ী উপযুক্ত ফসলের পূর্বাভাস",
              icon: Icons.psychology,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CropPredictionPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Function() onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.shade200),
        ),
        child: Row(
          children: [
            Icon(icon, size: 40, color: Colors.green),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(subtitle,
                      style: const TextStyle(fontSize: 14, color: Colors.black87)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// মাটি ইনপুট পৃষ্ঠা
// ------------------------------------------------------------
class SoilInputPage extends StatefulWidget {
  const SoilInputPage({super.key});

  @override
  State<SoilInputPage> createState() => _SoilInputPageState();
}

class _SoilInputPageState extends State<SoilInputPage> {
  final TextEditingController nitrogen = TextEditingController();
  final TextEditingController phosphorus = TextEditingController();
  final TextEditingController potassium = TextEditingController();
  final TextEditingController ph = TextEditingController();
  final TextEditingController temperature = TextEditingController();
  final TextEditingController humidity = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("মাটির ডেটা ইনপুট করুন"),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _inputField("নাইট্রোজেন (N) %", nitrogen),
            _inputField("ফসফরাস (P) %", phosphorus),
            _inputField("পটাশিয়াম (K) %", potassium),
            _inputField("pH মাত্রা", ph),
            _inputField("তাপমাত্রা (°C)", temperature),
            _inputField("আর্দ্রতা (%)", humidity),

            const SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.all(14),
                  minimumSize: const Size(double.infinity, 50)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ResultsPage(
                        nitrogen: nitrogen.text,
                        phosphorus: phosphorus.text,
                        potassium: potassium.text,
                        ph: ph.text,
                        temp: temperature.text,
                        humidity: humidity.text,
                      )),
                );
              },
              child: const Text("মাটি বিশ্লেষণ করুন",
                  style: TextStyle(fontSize: 18, color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }

  Widget _inputField(String title, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: title,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// ফলাফল পৃষ্ঠা
// ------------------------------------------------------------
class ResultsPage extends StatelessWidget {
  final String nitrogen, phosphorus, potassium, ph, temp, humidity;

  const ResultsPage({
    super.key,
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
    required this.ph,
    required this.temp,
    required this.humidity,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("এআই মাটি ফলাফল"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _resultTile("নাইট্রোজেন", "$nitrogen%"),
            _resultTile("ফসফরাস", "$phosphorus%"),
            _resultTile("পটাশিয়াম", "$potassium%"),
            _resultTile("pH মাত্রা", ph),
            _resultTile("তাপমাত্রা", "$temp°C"),
            _resultTile("আর্দ্রতা", "$humidity%"),

            const SizedBox(height: 20),
            const Text(
              "এআই সুপারিশ:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "মাটির পুষ্টি স্তরগুলি মাঝারি উর্বরতা নির্দেশ করে। উন্নত ফলনের জন্য জৈব কম্পোস্ট যোগ করুন এবং সঠিক সেচ বজায় রাখুন।",
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultTile(String key, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                key,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// ফসল প্রেডিকশন পৃষ্ঠা
// ------------------------------------------------------------
class CropPredictionPage extends StatefulWidget {
  const CropPredictionPage({super.key});

  @override
  State<CropPredictionPage> createState() => _CropPredictionPageState();
}

class _CropPredictionPageState extends State<CropPredictionPage> {
  final TextEditingController nitrogen = TextEditingController(text: "50");
  final TextEditingController phosphorus = TextEditingController(text: "40");
  final TextEditingController potassium = TextEditingController(text: "50");
  final TextEditingController ph = TextEditingController(text: "6.8");
  final TextEditingController temperature = TextEditingController(text: "28");
  final TextEditingController humidity = TextEditingController(text: "65");

  String predictionResult = "ফসল প্রেডিকশন এখানে দেখানো হবে...";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ফসল প্রেডিকশন"),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "মাটির তথ্য দিন এবং উপযুক্ত ফসলের পূর্বাভাস পান",
              style: TextStyle(fontSize: 16, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            _inputField("নাইট্রোজেন (N) %", nitrogen),
            _inputField("ফসফরাস (P) %", phosphorus),
            _inputField("পটাশিয়াম (K) %", potassium),
            _inputField("pH মাত্রা", ph),
            _inputField("তাপমাত্রা (°C)", temperature),
            _inputField("আর্দ্রতা (%)", humidity),

            const SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.all(14),
                  minimumSize: const Size(double.infinity, 50)),
              onPressed: _predictCrop,
              child: const Text("ফসল প্রেডিকশন করুন",
                  style: TextStyle(fontSize: 18, color: Colors.white)),
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "প্রেডিকশন ফলাফল:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    predictionResult,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputField(String title, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: title,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  void _predictCrop() {
    try {
      double n = double.tryParse(nitrogen.text) ?? 0;
      double p = double.tryParse(phosphorus.text) ?? 0;
      double k = double.tryParse(potassium.text) ?? 0;
      double pH = double.tryParse(ph.text) ?? 0;
      double temp = double.tryParse(temperature.text) ?? 0;
      double hum = double.tryParse(humidity.text) ?? 0;

      String result = PredictionModel.predictCrop(
        nitrogen: n,
        phosphorus: p,
        potassium: k,
        ph: pH,
        temperature: temp,
        humidity: hum,
      );

      setState(() {
        predictionResult = result;
      });
    } catch (e) {
      setState(() {
        predictionResult = "ত্রুটি: দয়া করে সঠিক সংখ্যা ইনপুট করুন";
      });
    }
  }
}

// ------------------------------------------------------------
// এআই অন্তর্দৃষ্টি পৃষ্ঠা
// ------------------------------------------------------------
class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("এআই বিশ্লেষণ"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "এআই-ভিত্তিক বিশ্লেষণ:\n\n"
                  "- ফসল পূর্বাভাস\n"
                  "- মাটি প্রবণতা বিশ্লেষণ\n"
                  "- আবহাওয়ার প্রভাব\n"
                  "- সার সুপারিশ\n"
                  "- রোগ প্রতিরোধ পরামর্শ\n"
                  "- সেচ ব্যবস্থাপনা\n"
                  "- ফসল ঘূর্ণন পরিকল্পনা",
              style: TextStyle(fontSize: 16, height: 1.5),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CropPredictionPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
              child: const Text(
                "ফসল প্রেডিকশন ট্রাই করুন",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}