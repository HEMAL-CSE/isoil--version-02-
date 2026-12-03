import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:geocoding/geocoding.dart';

// ============================================================================
// LAND DATA PAGE - WITH REAL-TIME LOCATION & GEOCODING
// ============================================================================

class LandDataPage extends StatefulWidget {
  const LandDataPage({super.key});

  @override
  State<LandDataPage> createState() => _LandDataPageState();
}

class _LandDataPageState extends State<LandDataPage> {
  bool isLoading = true;
  bool hasError = false;
  String errorMessage = '';
  List<Map<String, dynamic>> landData = [];
  Map<String, dynamic>? soilDeviceData;

  // Waziup API Configuration
  static const String waziupBaseUrl = 'https://api.waziup.io/api/v2';
  static const String deviceId = 'soil-node-01';

  @override
  void initState() {
    super.initState();
    _fetchAllData();
  }

  // ==========================================================================
  // OPTIMIZED: FETCH ALL DATA WITH TIMEOUT
  // ==========================================================================

  Future<void> _fetchAllData() async {
    setState(() {
      isLoading = true;
      hasError = false;
      errorMessage = '';
    });

    try {
      final results = await Future.wait([
        _fetchLandData().timeout(const Duration(seconds: 5)),
        _fetchSoilDeviceData().timeout(const Duration(seconds: 5)),
      ]).timeout(const Duration(seconds: 8));

      final landDataList = results[0] as List<Map<String, dynamic>>;
      final deviceData = results[1] as Map<String, dynamic>;

      if (landDataList.isEmpty) {
        setState(() {
          isLoading = false;
          hasError = true;
          errorMessage = 'কোন জমির তথ্য পাওয়া যায়নি';
        });
        return;
      }

      setState(() {
        soilDeviceData = deviceData.isNotEmpty ? deviceData : null;
        landData = landDataList;
        isLoading = false;
      });

      if (deviceData.isNotEmpty) {
        await _updateLandWithSoilData();
      }

    } catch (e) {
      print('Error fetching data: $e');
      setState(() {
        isLoading = false;
        hasError = true;
        errorMessage = 'ডেটা লোড করতে সমস্যা হয়েছে। ইন্টারনেট সংযোগ চেক করুন।';
      });
    }
  }

  // ==========================================================================
  // FETCH LAND DATA FROM BACKEND
  // ==========================================================================

  Future<List<Map<String, dynamic>>> _fetchLandData() async {
    try {
      final apiUrl = Uri.parse('http://68.178.163.174:8080/land/');
      final response = await http.get(
        apiUrl,
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((item) => Map<String, dynamic>.from(item)).toList();
      } else {
        throw Exception('Failed to load land data');
      }
    } catch (e) {
      print('Error fetching land data: $e');
      return [];
    }
  }

  // ==========================================================================
  // FETCH SOIL DEVICE DATA FROM WAZIUP API
  // ==========================================================================

  Future<Map<String, dynamic>> _fetchSoilDeviceData() async {
    try {
      final url = Uri.parse('$waziupBaseUrl/devices/$deviceId');
      final response = await http.get(
        url,
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load soil device data');
      }
    } catch (e) {
      print('Soil device data not available: $e');
      return {};
    }
  }

  // ==========================================================================
  // UPDATE LAND DATA WITH REAL-TIME SOIL DATA & GEOCODING
  // ==========================================================================

  Future<void> _updateLandWithSoilData() async {
    if (soilDeviceData == null || soilDeviceData!.isEmpty) {
      return;
    }

    final sensors = soilDeviceData!['sensors'] as List? ?? [];
    final location = soilDeviceData!['location'] as Map? ?? {};

    // Extract sensor values
    Map<String, dynamic> sensorValues = {};
    for (var sensor in sensors) {
      final sensorId = sensor['id']?.toString() ?? '';
      final value = sensor['value'] as Map?;
      if (value != null && value.containsKey('value')) {
        sensorValues[sensorId] = value['value'];
      }
    }

    // Update each land
    for (var i = 0; i < landData.length; i++) {
      final land = landData[i];

      // Update location from API
      if (location.isNotEmpty) {
        final lat = (location['latitude'] ?? 0).toString();
        final lng = (location['longitude'] ?? 0).toString();
        if (lat != '0' && lng != '0') {
          land['latitude'] = lat;
          land['longitude'] = lng;

          // ✅ GET ADDRESS FROM COORDINATES (GEOCODING)
          final address = await _getAddressFromCoordinates(
              double.parse(lat),
              double.parse(lng)
          );
          land['address'] = address;
        }
      }

      // Update soil data
      if (sensorValues.isNotEmpty) {
        final soilData = Map<String, dynamic>.from(land['soilData'] ?? {});
        soilData['pH'] = _formatValue(sensorValues['PH'] ?? sensorValues['pH']);
        soilData['EC'] = _formatValue(sensorValues['EC']);
        soilData['moisture'] = '${_formatValue(sensorValues['Mois'] ?? sensorValues['moisture'])}%';
        soilData['temperature'] = '${_formatValue(sensorValues['TC'] ?? sensorValues['temperature'])}°C';
        soilData['nitrogen'] = '${_formatValue(sensorValues['Nitrogen'] ?? sensorValues['nitrogen'])} mg/m³';
        soilData['phosphorous'] = '${_formatValue(sensorValues['Phosphorus'] ?? sensorValues['phosphorus'])} mg/m³';
        soilData['potassium'] = '${_formatValue(sensorValues['Potassium'] ?? sensorValues['potassium'])} mg/m³';
        soilData['salinity'] = '${_formatValue(sensorValues['Salinity'] ?? sensorValues['salinity'])} mg/m³';
        soilData['recommendation'] = _generateRecommendation(soilData);
        land['soilData'] = soilData;
      }

      land['lastUpdated'] = DateTime.now().toIso8601String();
    }

    if (mounted) {
      setState(() {
        landData = List<Map<String, dynamic>>.from(landData);
      });
    }
  }

  // ==========================================================================
  // GEOCODING: GET ADDRESS FROM LATITUDE & LONGITUDE
  // ==========================================================================

  Future<String> _getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      // Use geocoding to get address from coordinates
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks[0];

        // Build address from components
        List<String> addressParts = [];

        if (place.street != null && place.street!.isNotEmpty) {
          addressParts.add(place.street!);
        }
        if (place.subLocality != null && place.subLocality!.isNotEmpty) {
          addressParts.add(place.subLocality!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          addressParts.add(place.locality!);
        }
        if (place.postalCode != null && place.postalCode!.isNotEmpty) {
          addressParts.add(place.postalCode!);
        }
        if (place.country != null && place.country!.isNotEmpty) {
          addressParts.add(place.country!);
        }

        if (addressParts.isNotEmpty) {
          return addressParts.join(', ');
        } else {
          return '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
        }
      } else {
        return '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
      }
    } catch (e) {
      print('Geocoding error: $e');
      return '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
    }
  }

  // ==========================================================================
  // HELPER METHODS
  // ==========================================================================

  String _formatValue(dynamic value) {
    if (value == null) return 'N/A';
    if (value is num) {
      if (value % 1 == 0) return value.toInt().toString();
      return value.toStringAsFixed(2);
    }
    return value.toString();
  }

  String _generateRecommendation(Map<String, dynamic> soilData) {
    final recommendations = <String>[];

    final pH = soilData['pH']?.toString() ?? '';
    if (pH.isNotEmpty && pH != 'N/A') {
      final pHValue = double.tryParse(pH);
      if (pHValue != null) {
        if (pHValue < 6.0) recommendations.add('মাটির pH কম');
        else if (pHValue > 7.5) recommendations.add('মাটির pH বেশি');
        else recommendations.add('pH স্বাভাবিক');
      }
    }

    final nitrogen = soilData['nitrogen']?.toString() ?? '';
    if (nitrogen.isNotEmpty && nitrogen != 'N/A') {
      final nValue = double.tryParse(nitrogen.replaceAll(' mg/m³', ''));
      if (nValue != null) {
        if (nValue < 30) recommendations.add('নাইট্রোজেন কম');
        else if (nValue > 80) recommendations.add('নাইট্রোজেন বেশি');
      }
    }

    final moisture = soilData['moisture']?.toString() ?? '';
    if (moisture.isNotEmpty && moisture != 'N/A') {
      final mValue = double.tryParse(moisture.replaceAll('%', ''));
      if (mValue != null) {
        if (mValue < 40) recommendations.add('আর্দ্রতা কম');
        else if (mValue > 80) recommendations.add('আর্দ্রতা বেশি');
      }
    }

    if (recommendations.isEmpty) {
      return 'মাটির অবস্থা ভালো';
    }
    return recommendations.join(' • ');
  }

  // ==========================================================================
  // GOOGLE MAPS FUNCTION - OPEN WITH LATITUDE & LONGITUDE
  // ==========================================================================

  Future<void> _openInGoogleMaps(String latitude, String longitude) async {
    // Clean the coordinates - remove any extra characters
    final cleanLat = latitude.replaceAll('°', '').trim();
    final cleanLng = longitude.replaceAll('°', '').trim();

    // Build Google Maps URL with exact coordinates
    final url = 'https://www.google.com/maps/search/?api=1&query=$cleanLat,$cleanLng';

    try {
      final uri = Uri.parse(url);

      // Check if can launch URL
      if (await canLaunchUrl(uri)) {
        // Launch Google Maps directly
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        // Fallback: Open in browser
        await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
        );
      }
    } catch (e) {
      // Show error toast if can't open
      _showToast('Google Maps খোলা যায়নি। দয়া করে ম্যানুয়ালি খুলুন।');
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF4CAF50),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ==========================================================================
  // BUILD METHOD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: _buildFAB(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      title: Row(
        children: [
          const Text(
            'জমির তথ্য',
            style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          if (!isLoading && landData.isNotEmpty && soilDeviceData != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'লাইভ',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.black87),
          onPressed: _fetchAllData,
        ),
      ],
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
            ),
            SizedBox(height: 16),
            Text(
              'ডেটা লোড হচ্ছে...',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text(
                errorMessage,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _fetchAllData,
                icon: const Icon(Icons.refresh),
                label: const Text('পুনরায় চেষ্টা করুন'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (landData.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _fetchAllData,
      color: const Color(0xFF4CAF50),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: landData.length,
        itemBuilder: (context, index) {
          final land = landData[index];
          return _buildLandCard(land);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.agriculture, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'কোন জমি পাওয়া যায়নি',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'নতুন জমি যোগ করতে + বাটনে ক্লিক করুন',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: () {
        Navigator.pushNamed(context, '/add_land');
      },
      backgroundColor: const Color(0xFF4CAF50),
      icon: const Icon(Icons.add_location, color: Colors.white),
      label: const Text(
        'নতুন জমি',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }

  // ==========================================================================
  // LAND CARD WITH ADDRESS DISPLAY
  // ==========================================================================

  Widget _buildLandCard(Map<String, dynamic> land) {
    final soilData = land['soilData'] as Map<String, dynamic>? ?? {};
    final lat = land['latitude']?.toString() ?? 'N/A';
    final lng = land['longitude']?.toString() ?? 'N/A';
    final address = land['address']?.toString() ?? 'ঠিকানা পাওয়া যায়নি';
    final hasValidLocation = lat != 'N/A' && lat != '0' && lng != 'N/A' && lng != '0';

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: const Border(
            left: BorderSide(color: Color(0xFF4CAF50), width: 4),
          ),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    land['name'] ?? 'জমি',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4CAF50),
                    ),
                  ),
                ),
                if (soilDeviceData != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'রিয়েল-টাইম',
                      style: TextStyle(
                        fontSize: 8,
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 6),
            _buildInfoRow('আয়তন', land['area'] ?? 'N/A'),
            _buildInfoRow('মাটির ধরন', land['soilType'] ?? 'N/A'),
            _buildInfoRow('ফসল', land['crop'] ?? 'N/A'),

            // Location Section with Address & Google Maps Button
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Color(0xFF4CAF50), size: 16),
                      const SizedBox(width: 6),
                      const Text(
                        'জিপিএস অবস্থান',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4CAF50),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // ✅ DISPLAY ADDRESS FROM GEOCODING
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.home, size: 14, color: Colors.blue),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            address,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 6),
                  _buildInfoRow('অক্ষাংশ', '$lat°'),
                  _buildInfoRow('দ্রাঘিমাংশ', '$lng°'),

                  const SizedBox(height: 8),
                  // Google Maps Button - Opens with Latitude & Longitude
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: hasValidLocation
                          ? () => _openInGoogleMaps(lat, lng)
                          : null,
                      icon: const Icon(Icons.map, color: Colors.white, size: 18),
                      label: const Text(
                        'Google Maps এ খুলুন',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        disabledBackgroundColor: Colors.grey[300],
                      ),
                    ),
                  ),

                  // Show location status
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        hasValidLocation ? Icons.check_circle : Icons.error_outline,
                        size: 12,
                        color: hasValidLocation ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        hasValidLocation
                            ? '📍 অবস্থান সনাক্ত করা হয়েছে'
                            : '⚠️ অবস্থান সনাক্ত করা যায়নি',
                        style: TextStyle(
                          fontSize: 10,
                          color: hasValidLocation ? Colors.green[700] : Colors.red[700],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Soil Data
            const SizedBox(height: 8),
            Text(
              '🌱 মাটির তথ্য',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 2),
            _buildInfoRow('pH', soilData['pH'] ?? 'N/A'),
            _buildInfoRow('EC', soilData['EC'] ?? 'N/A'),
            _buildInfoRow('আর্দ্রতা', soilData['moisture'] ?? 'N/A'),
            _buildInfoRow('তাপমাত্রা', soilData['temperature'] ?? 'N/A'),
            _buildInfoRow('নাইট্রোজেন', soilData['nitrogen'] ?? 'N/A'),
            _buildInfoRow('ফসফরাস', soilData['phosphorous'] ?? 'N/A'),
            _buildInfoRow('পটাশিয়াম', soilData['potassium'] ?? 'N/A'),

            // Recommendation
            if (soilData.containsKey('recommendation'))
              Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.tips_and_updates, color: Colors.orange, size: 16),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        soilData['recommendation'] ?? '',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.orange[800],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : 'N/A',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}