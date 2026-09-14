import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:geocoding/geocoding.dart';

// ============================================================================
// CONSTANTS & CONFIGURATION
// ============================================================================

class ApiConstants {
  static const String baseUrl = 'https://api.waziup.io/api/v2/devices';
  static const Duration refreshInterval = Duration(seconds: 20);
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);
}

class SensorIds {
  static const String ph = 'PH';
  static const String ec = 'EC';
  static const String moisture = 'Mois';
  static const String temperature = 'TC';
  static const String nitrogen = 'Nitrogen';
  static const String phosphorus = 'Phosphorus';
  static const String potassium = 'Potassium';
  static const String salinity = 'Salinity';
}

// ============================================================================
// MODELS
// ============================================================================

class Location {
  final double latitude;
  final double longitude;

  const Location({required this.latitude, required this.longitude});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Location &&
              runtimeType == other.runtimeType &&
              latitude == other.latitude &&
              longitude == other.longitude;

  @override
  int get hashCode => latitude.hashCode ^ longitude.hashCode;

  bool get isValid => latitude != 0.0 && longitude != 0.0;
  String get coordinates => '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
}

class SensorValue {
  final dynamic value;
  final DateTime? dateReceived;

  const SensorValue({required this.value, this.dateReceived});

  factory SensorValue.fromJson(Map<String, dynamic> json) {
    return SensorValue(
      value: json['value'],
      dateReceived: json['date_received'] != null
          ? DateTime.parse(json['date_received'])
          : null,
    );
  }
}

class Sensor {
  final String id;
  final String name;
  final String sensorKind;
  final String quantityKind;
  final String unit;
  final SensorValue? value;

  const Sensor({
    required this.id,
    required this.name,
    required this.sensorKind,
    required this.quantityKind,
    required this.unit,
    this.value,
  });

  factory Sensor.fromJson(Map<String, dynamic> json) {
    return Sensor(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      sensorKind: json['sensor_kind'] ?? '',
      quantityKind: json['quantity_kind'] ?? '',
      unit: json['unit'] ?? '',
      value: json['value'] != null ? SensorValue.fromJson(json['value']) : null,
    );
  }

  bool get hasValue => value != null && value!.value != null;
}

class SoilDeviceData {
  final String id;
  final String? name;
  final String? owner;
  final String? domain;
  final String? visibility;
  final DateTime? dateCreated;
  final DateTime? dateModified;
  final Location? location;
  final List<Sensor> sensors;
  final DateTime lastUpdated;
  String? address;
  bool addressFetching;

  SoilDeviceData({
    required this.id,
    this.name,
    this.owner,
    this.domain,
    this.visibility,
    this.dateCreated,
    this.dateModified,
    this.location,
    required this.sensors,
    required this.lastUpdated,
    this.address,
    this.addressFetching = false,
  });

  factory SoilDeviceData.fromJson(Map<String, dynamic> json) {
    final sensors = (json['sensors'] as List?)
        ?.map((s) => Sensor.fromJson(s))
        .toList() ?? [];

    final location = json['location'] != null
        ? Location.fromJson(json['location'])
        : null;

    return SoilDeviceData(
      id: json['id'] ?? '',
      name: json['name'],
      owner: json['owner'],
      domain: json['domain'],
      visibility: json['visibility'],
      dateCreated: json['date_created'] != null
          ? DateTime.parse(json['date_created'])
          : null,
      dateModified: json['date_modified'] != null
          ? DateTime.parse(json['date_modified'])
          : null,
      location: location,
      sensors: sensors,
      lastUpdated: DateTime.now(),
      address: null,
      addressFetching: false,
    );
  }

  dynamic getSensorValue(String sensorId) {
    final sensor = sensors.firstWhere(
          (s) => s.id.toLowerCase() == sensorId.toLowerCase(),
      orElse: () => const Sensor(
        id: '',
        name: '',
        sensorKind: '',
        quantityKind: '',
        unit: '',
        value: null,
      ),
    );
    return sensor.value?.value;
  }

  String getFormattedSensorValue(String sensorId, {int decimals = 2}) {
    final value = getSensorValue(sensorId);
    if (value == null) return '--';
    if (value is num) {
      return value.toStringAsFixed(decimals);
    }
    return value.toString();
  }

  DateTime? getLatestUpdateTime() {
    DateTime? latest;
    for (final sensor in sensors) {
      if (sensor.value?.dateReceived != null) {
        if (latest == null || sensor.value!.dateReceived!.isAfter(latest)) {
          latest = sensor.value!.dateReceived;
        }
      }
    }
    return latest;
  }

  bool hasSameLocation(SoilDeviceData other) {
    if (location == null && other.location == null) return true;
    if (location == null || other.location == null) return false;
    return location == other.location;
  }

  SoilDeviceData copyWith({
    String? id,
    String? name,
    String? owner,
    String? domain,
    String? visibility,
    DateTime? dateCreated,
    DateTime? dateModified,
    Location? location,
    List<Sensor>? sensors,
    DateTime? lastUpdated,
    String? address,
    bool? addressFetching,
  }) {
    return SoilDeviceData(
      id: id ?? this.id,
      name: name ?? this.name,
      owner: owner ?? this.owner,
      domain: domain ?? this.domain,
      visibility: visibility ?? this.visibility,
      dateCreated: dateCreated ?? this.dateCreated,
      dateModified: dateModified ?? this.dateModified,
      location: location ?? this.location,
      sensors: sensors ?? this.sensors,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      address: address ?? this.address,
      addressFetching: addressFetching ?? this.addressFetching,
    );
  }

  String getLocationDisplay() {
    if (location == null) return 'Location not available';
    final coords = location!.coordinates;
    if (address != null && address!.isNotEmpty && address != coords) {
      return address!;
    }
    return coords;
  }

  String getCoordinates() {
    return location?.coordinates ?? '0.000000, 0.000000';
  }
}

class SoilDevice {
  final String id;
  final String? name;
  final bool online;
  final Map<String, dynamic>? metadata;

  const SoilDevice({
    required this.id,
    this.name,
    this.online = false,
    this.metadata,
  });

  factory SoilDevice.fromJson(Map<String, dynamic> json) {
    return SoilDevice(
      id: json['id'] ?? '',
      name: json['name'] ?? json['id'],
      online: json['online'] ?? false,
      metadata: json['metadata'],
    );
  }

  String get displayName => name ?? id;
}

// ============================================================================
// GEOCODING SERVICE
// ============================================================================

class GeocodingHelper {
  static final Map<String, String> _cache = {};

  static Future<String> getAddressFromCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    final cacheKey = '${latitude.toStringAsFixed(6)},${longitude.toStringAsFixed(6)}';

    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey]!;
    }

    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);

      if (placemarks.isNotEmpty) {
        final place = placemarks[0];
        final addressParts = <String>[];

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

        final address = addressParts.isNotEmpty ? addressParts.join(', ') : 'Location found';
        _cache[cacheKey] = address;
        return address;
      }
      return '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
    } catch (e) {
      return '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
    }
  }

  static void clearCache() {
    _cache.clear();
  }
}

// ============================================================================
// DATA PROVIDER / SERVICE
// ============================================================================

class SoilDataService {
  final http.Client _client = http.Client();

  Future<List<SoilDevice>> fetchDevices() async {
    try {
      final response = await _client.get(
        Uri.parse(ApiConstants.baseUrl),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to load devices: ${response.statusCode}');
      }

      final List<dynamic> devicesList = json.decode(response.body);

      return devicesList
          .where((device) =>
      device['id']?.toString().contains('soil-node') ?? false)
          .map((device) => SoilDevice.fromJson(device))
          .toList();
    } catch (e) {
      throw Exception('Error fetching devices: $e');
    }
  }

  Future<SoilDeviceData> fetchDeviceDetails(String deviceId) async {
    try {
      final response = await _client.get(
        Uri.parse('${ApiConstants.baseUrl}/$deviceId'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw Exception('Device not found or invalid ID');
      }

      final data = json.decode(response.body);
      return SoilDeviceData.fromJson(data);
    } catch (e) {
      throw Exception('Invalid device ID or connection error');
    }
  }

  Future<Map<String, SoilDeviceData>> fetchAllDeviceData(
      List<SoilDevice> devices) async {
    final Map<String, SoilDeviceData> dataMap = {};

    final futures = devices.map((device) async {
      try {
        final data = await fetchDeviceDetails(device.id);
        return MapEntry(device.id, data);
      } catch (e) {
        print('Error fetching data for ${device.id}: $e');
        return null;
      }
    });

    final results = await Future.wait(futures);

    for (final result in results) {
      if (result != null) {
        dataMap[result.key] = result.value;
      }
    }

    return dataMap;
  }

  void dispose() {
    _client.close();
  }
}

// ============================================================================
// VIEW MODELS
// ============================================================================

class SoilDataState {
  final List<SoilDevice> devices;
  final Map<String, SoilDeviceData> deviceData;
  final bool isLoading;
  final bool isRefreshing;
  final String? errorMessage;
  final DateTime lastRefreshTime;

  SoilDataState({
    this.devices = const [],
    this.deviceData = const {},
    this.isLoading = true,
    this.isRefreshing = false,
    this.errorMessage,
    DateTime? lastRefreshTime,
  }) : lastRefreshTime = lastRefreshTime ?? DateTime.now();

  SoilDataState copyWith({
    List<SoilDevice>? devices,
    Map<String, SoilDeviceData>? deviceData,
    bool? isLoading,
    bool? isRefreshing,
    String? errorMessage,
    DateTime? lastRefreshTime,
  }) {
    return SoilDataState(
      devices: devices ?? this.devices,
      deviceData: deviceData ?? this.deviceData,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: errorMessage ?? this.errorMessage,
      lastRefreshTime: lastRefreshTime ?? this.lastRefreshTime,
    );
  }

  bool get hasError => errorMessage != null;
  bool get hasDevices => devices.isNotEmpty;
  bool get hasData => deviceData.isNotEmpty;

  static SoilDataState initial() {
    return SoilDataState(
      devices: const [],
      deviceData: const {},
      isLoading: true,
      isRefreshing: false,
      errorMessage: null,
    );
  }
}

// ============================================================================
// MAIN WIDGET
// ============================================================================

class SoilDataPage extends StatefulWidget {
  const SoilDataPage({Key? key}) : super(key: key);

  @override
  State<SoilDataPage> createState() => _SoilDataPageState();
}

class _SoilDataPageState extends State<SoilDataPage>
    with AutomaticKeepAliveClientMixin {
  late final SoilDataService _dataService;
  SoilDataState _state = SoilDataState.initial();
  Timer? _autoRefreshTimer;
  final TextEditingController _deviceIdController = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _dataService = SoilDataService();
    _initializeData();
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    _dataService.dispose();
    _deviceIdController.dispose();
    GeocodingHelper.clearCache();
    super.dispose();
  }

  // ==========================================================================
  // DATA LOADING METHODS
  // ==========================================================================

  Future<void> _initializeData() async {
    await _loadAllData();
    _startAutoRefresh();
  }

  void _startAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(
      ApiConstants.refreshInterval,
          (_) => _refreshDataSilently(),
    );
  }

  Future<void> _loadAllData() async {
    if (!mounted) return;

    setState(() {
      _state = _state.copyWith(isLoading: true, errorMessage: null);
    });

    try {
      final devices = await _dataService.fetchDevices();

      if (devices.isEmpty) {
        setState(() {
          _state = _state.copyWith(
            devices: [],
            deviceData: {},
            isLoading: false,
            errorMessage: 'কোনো সয়েল ডিভাইস পাওয়া যায়নি',
          );
        });
        return;
      }

      final deviceData = await _dataService.fetchAllDeviceData(devices);

      Map<String, SoilDeviceData> updatedDeviceData = {};
      for (final entry in deviceData.entries) {
        final data = entry.value;
        if (data.location != null && data.location!.isValid) {
          updatedDeviceData[entry.key] = data.copyWith(addressFetching: true);
        } else {
          updatedDeviceData[entry.key] = data;
        }
      }

      setState(() {
        _state = _state.copyWith(
          devices: devices,
          deviceData: updatedDeviceData,
          isLoading: false,
          errorMessage: null,
        );
      });

      _fetchAddressesForDevices(updatedDeviceData);
    } catch (e) {
      setState(() {
        _state = _state.copyWith(
          isLoading: false,
          errorMessage: 'ডেটা লোড করতে সমস্যা: $e',
        );
      });
    }
  }

  Future<void> _fetchAddressesForDevices(Map<String, SoilDeviceData> deviceData) async {
    for (final entry in deviceData.entries) {
      final deviceId = entry.key;
      final data = entry.value;

      if (data.location == null || !data.location!.isValid) continue;

      if (data.address != null &&
          data.address!.isNotEmpty &&
          data.address != data.location!.coordinates) {
        if (data.addressFetching) {
          setState(() {
            final updatedData = data.copyWith(addressFetching: false);
            _state = _state.copyWith(
              deviceData: {..._state.deviceData, deviceId: updatedData},
            );
          });
        }
        continue;
      }

      try {
        final address = await GeocodingHelper.getAddressFromCoordinates(
          latitude: data.location!.latitude,
          longitude: data.location!.longitude,
        );

        if (mounted && address != data.address) {
          final updatedData = data.copyWith(
            address: address,
            addressFetching: false,
          );
          setState(() {
            _state = _state.copyWith(
              deviceData: {..._state.deviceData, deviceId: updatedData},
            );
          });
        }
      } catch (e) {
        if (mounted) {
          final updatedData = data.copyWith(addressFetching: false);
          setState(() {
            _state = _state.copyWith(
              deviceData: {..._state.deviceData, deviceId: updatedData},
            );
          });
        }
      }
    }
  }

  Future<void> _refreshDataSilently() async {
    if (_state.isLoading || _state.isRefreshing || !mounted) return;

    try {
      final deviceData = await _dataService.fetchAllDeviceData(_state.devices);

      if (mounted) {
        final addressNeeded = <String, SoilDeviceData>{};

        for (final entry in deviceData.entries) {
          final oldData = _state.deviceData[entry.key];
          final newData = entry.value;

          if (newData.location != null && newData.location!.isValid) {
            final locationChanged = oldData == null ||
                !oldData.hasSameLocation(newData) ||
                oldData.address == null ||
                oldData.address == oldData.location?.coordinates;

            if (locationChanged) {
              addressNeeded[entry.key] = newData.copyWith(addressFetching: true);
            }
          }
        }

        Map<String, SoilDeviceData> updatedData = {};
        for (final entry in deviceData.entries) {
          if (addressNeeded.containsKey(entry.key)) {
            updatedData[entry.key] = addressNeeded[entry.key]!;
          } else {
            updatedData[entry.key] = entry.value;
          }
        }

        setState(() {
          _state = _state.copyWith(
            deviceData: updatedData,
            lastRefreshTime: DateTime.now(),
          );
        });

        if (addressNeeded.isNotEmpty) {
          _fetchAddressesForDevices(addressNeeded);
        }
      }
    } catch (e) {
      print('Silent refresh error: $e');
    }
  }

  Future<void> _refreshDataWithIndicator() async {
    if (_state.isRefreshing) return;

    setState(() {
      _state = _state.copyWith(isRefreshing: true);
    });

    try {
      final deviceData = await _dataService.fetchAllDeviceData(_state.devices);

      if (mounted) {
        Map<String, SoilDeviceData> updatedData = {};
        final addressNeeded = <String, SoilDeviceData>{};

        for (final entry in deviceData.entries) {
          final data = entry.value;
          if (data.location != null && data.location!.isValid) {
            if (data.address != null &&
                data.address!.isNotEmpty &&
                data.address != data.location!.coordinates) {
              updatedData[entry.key] = data;
            } else {
              final markedData = data.copyWith(addressFetching: true);
              updatedData[entry.key] = markedData;
              addressNeeded[entry.key] = markedData;
            }
          } else {
            updatedData[entry.key] = data;
          }
        }

        setState(() {
          _state = _state.copyWith(
            deviceData: updatedData,
            isRefreshing: false,
            lastRefreshTime: DateTime.now(),
          );
        });

        if (addressNeeded.isNotEmpty) {
          _fetchAddressesForDevices(addressNeeded);
        }

        _showSnackBar('ডেটা আপডেট হয়েছে', Colors.green);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _state = _state.copyWith(isRefreshing: false);
        });
        _showSnackBar('রিফ্রেশ করতে সমস্যা: $e', Colors.red);
      }
    }
  }

  // ==========================================================================
  // HELPER METHODS
  // ==========================================================================

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showAddDeviceDialog() {
    _deviceIdController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('নতুন ডিভাইস সংযুক্ত করুন'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _deviceIdController,
              decoration: const InputDecoration(
                labelText: 'ডিভাইস ID',
                hintText: 'যেমন: soil-node-02',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _addNewDevice(),
            ),
            const SizedBox(height: 12),
            Text(
              'সঠিক ডিভাইস ID দিন। ভুল ID দিলে ডিভাইস সংযুক্ত হবে না।',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            onPressed: _addNewDevice,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
            ),
            child: const Text('যোগ করুন'),
          ),
        ],
      ),
    );
  }

  Future<void> _addNewDevice() async {
    final deviceId = _deviceIdController.text.trim();
    if (deviceId.isEmpty) {
      _showSnackBar('দয়া করে ডিভাইস ID দিন', Colors.orange);
      return;
    }

    Navigator.pop(context);

    if (_state.devices.any((d) => d.id == deviceId)) {
      _showSnackBar('এই ডিভাইসটি ইতিমধ্যে সংযুক্ত', Colors.orange);
      return;
    }

    _showSnackBar('ডিভাইস সংযুক্ত হচ্ছে...', Colors.blue);

    try {
      final data = await _dataService.fetchDeviceDetails(deviceId);
      final newDevice = SoilDevice(id: deviceId, name: deviceId, online: true);

      SoilDeviceData deviceData = data;
      if (data.location != null && data.location!.isValid) {
        deviceData = data.copyWith(addressFetching: true);
      }

      setState(() {
        _state = _state.copyWith(
          devices: [..._state.devices, newDevice],
          deviceData: {..._state.deviceData, deviceId: deviceData},
        );
      });

      if (data.location != null && data.location!.isValid) {
        _fetchAddressesForDevices({deviceId: deviceData});
      }

      _showSnackBar('$deviceId সফলভাবে সংযুক্ত হয়েছে', Colors.green);
    } catch (e) {
      _showSnackBar(
        'ডিভাইস সংযুক্ত করা যায়নি। দয়া করে সঠিক ID দিন।',
        Colors.red,
      );
    }
  }

  // ==========================================================================
  // BUILD METHODS
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      title: const Text(
        'মাটি ও পানির তথ্য',
        style: TextStyle(
          color: Colors.black87,
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: _state.isRefreshing
              ? const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
            ),
          )
              : const Icon(Icons.refresh, color: Colors.black87),
          onPressed: _state.isRefreshing ? null : _refreshDataWithIndicator,
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.terrain, size: 30, color: Color(0xFF4CAF50)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'মাটি ও পানির তথ্য',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  '${_state.devices.length}টি ডিভাইস সংযুক্ত',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          if (!_state.isLoading)
            IconButton(
              icon: const Icon(Icons.add, color: Color(0xFF4CAF50)),
              onPressed: _showAddDeviceDialog,
            ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_state.isLoading) {
      return _buildLoadingState();
    }

    if (_state.hasError) {
      return _buildErrorState();
    }

    if (!_state.hasDevices) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _refreshDataWithIndicator,
      color: const Color(0xFF4CAF50),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _state.devices.length,
        itemBuilder: (context, index) {
          final device = _state.devices[index];
          final deviceData = _state.deviceData[device.id];
          return SoilDeviceCard(
            device: device,
            deviceData: deviceData,
            key: ValueKey(device.id),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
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
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              _state.errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadAllData,
              icon: const Icon(Icons.refresh),
              label: const Text('পুনরায় চেষ্টা করুন'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.devices_other, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            'কোনো ডিভাইস পাওয়া যায়নি',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'একটি নতুন ডিভাইস সংযুক্ত করুন',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _showAddDeviceDialog,
            icon: const Icon(Icons.add),
            label: const Text('ডিভাইস সংযুক্ত করুন'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// DEVICE CARD WIDGET
// ============================================================================

class SoilDeviceCard extends StatelessWidget {
  final SoilDevice device;
  final SoilDeviceData? deviceData;

  const SoilDeviceCard({
    Key? key,
    required this.device,
    this.deviceData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (deviceData == null) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: _buildCardDecoration(),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: _buildCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderSection(context), // Changed: Added context
          _buildLocationSection(),
          _buildLastModifiedSection(),
          _buildSensorsSection(),
        ],
      ),
    );
  }

  BoxDecoration _buildCardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.1),
          spreadRadius: 1,
          blurRadius: 6,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  // UPDATED: Added context parameter and Details button
  Widget _buildHeaderSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.devices, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deviceData?.name ?? device.id,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'ID: ${device.id}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // NEW: Details Button
          GestureDetector(
            onTap: () {
              _navigateToDeviceDetail(context);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text(
                    'বিস্তারিত',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 12,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // NEW: Navigation Method
  void _navigateToDeviceDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DeviceDetailPage(
          device: device,
          deviceData: deviceData!,
        ),
      ),
    );
  }

  Widget _buildLocationSection() {
    final location = deviceData?.location;
    final hasValidLocation = location != null && location.isValid;

    if (!hasValidLocation) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.grey[50],
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.location_on,
              size: 18,
              color: Color(0xFF4CAF50),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _buildLocationText(),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationText() {
    final location = deviceData?.location;
    if (location == null) return const SizedBox.shrink();

    final address = deviceData?.address;
    final isAddressFetching = deviceData?.addressFetching ?? false;

    if (isAddressFetching) {
      return Row(
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'ঠিকানা লোড হচ্ছে...',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    final hasAddress = address != null &&
        address.isNotEmpty &&
        address != location.coordinates;

    if (hasAddress) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  address,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            location.coordinates,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[500],
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      );
    }

    return Text(
      location.coordinates,
      style: TextStyle(
        fontSize: 12,
        color: Colors.grey[600],
        fontWeight: FontWeight.w500,
      ),
      overflow: TextOverflow.ellipsis,
    );
  }

  // Last Modified Section - Only shows dateModified from API
  Widget _buildLastModifiedSection() {
    final dateModified = deviceData?.dateModified;

    if (dateModified == null) {
      return const SizedBox.shrink();
    }

    // Convert UTC to Bangladesh Time (UTC+6)
    String formatToBDTime(DateTime dateTime) {
      final bdTime = dateTime.toUtc().add(const Duration(hours: 6));
      return DateFormat('dd MMM yyyy, hh:mm a').format(bdTime);
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue[50]!,
            Colors.blue[100]!.withOpacity(0.5),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.blue[200]!,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                Icons.update,
                size: 14,
                color: Colors.blue[700],
              ),
              const SizedBox(width: 6),
              Text(
                'সর্বশেষ পরিবর্তন:',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.blue[700],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Text(
            formatToBDTime(dateModified),
            style: TextStyle(
              fontSize: 11,
              color: Colors.blue[800],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSensorsSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Row 1: pH and EC
          Row(
            children: [
              Expanded(
                child: _buildSensorItem(
                  icon: Icons.science,
                  label: 'pH',
                  value: deviceData!.getFormattedSensorValue(SensorIds.ph, decimals: 2),
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSensorItem(
                  icon: Icons.electrical_services,
                  label: 'EC (S/m)',
                  value: deviceData!.getFormattedSensorValue(SensorIds.ec, decimals: 2),
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row 2: Temperature and Moisture
          Row(
            children: [
              Expanded(
                child: _buildSensorItem(
                  icon: Icons.thermostat,
                  label: 'তাপমাত্রা (°C)',
                  value: _formatTemperature(
                    deviceData!.getFormattedSensorValue(SensorIds.temperature, decimals: 1),
                  ),
                  color: Colors.red,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSensorItem(
                  icon: Icons.water_drop,
                  label: 'আর্দ্রতা (%)',
                  value: _formatMoisture(
                    deviceData!.getFormattedSensorValue(SensorIds.moisture, decimals: 0),
                  ),
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row 3: N, P, K (Bengali labels)
          Row(
            children: [
              Expanded(
                child: _buildSensorItem(
                  icon: Icons.grain,
                  label: 'নাইট্রোজেন (N) (mg/m³)',
                  value: deviceData!.getFormattedSensorValue(SensorIds.nitrogen, decimals: 0),
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSensorItem(
                  icon: Icons.grain,
                  label: 'ফসফরাস (P) (mg/m³)',
                  value: deviceData!.getFormattedSensorValue(SensorIds.phosphorus, decimals: 0),
                  color: Colors.purple,
                ),
              ),
              const SizedBox(width: 8),

            ],
          ),
          const SizedBox(height: 12),

          // Row 4: Salinity
          Row(
            children: [
              Expanded(
                child: _buildSensorItem(
                  icon: Icons.grain,
                  label: 'পটাশিয়াম (K) (mg/m³)',
                  value: deviceData!.getFormattedSensorValue(SensorIds.potassium, decimals: 0),
                  color: Colors.teal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSensorItem(
                  icon: Icons.opacity,
                  label: 'লবণাক্ততা (mg/m³)',
                  value: deviceData!.getFormattedSensorValue(SensorIds.salinity, decimals: 2),
                  color: Colors.brown,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSensorItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _formatTemperature(String value) {
    if (value == '--') return '--';
    return '$value°C';
  }

  String _formatMoisture(String value) {
    if (value == '--') return '--';
    return '$value%';
  }
}

// ============================================================================
// DEVICE DETAIL PAGE (Keep this at the bottom of your file)
// ============================================================================

// ============================================================================
// DEVICE DETAIL PAGE - OPTIMIZED WITH NAVIGATION
// ============================================================================

class DeviceDetailPage extends StatelessWidget {
  final SoilDevice device;
  final SoilDeviceData deviceData;

  const DeviceDetailPage({
    Key? key,
    required this.device,
    required this.deviceData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDeviceHeaderCard(),
              const SizedBox(height: 12),
              _buildLocationCard(),
              const SizedBox(height: 16),
              const Text(
                '📊 সেন্সর ডেটা',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.2,
                children: [
                  _buildSensorCard(
                    context: context,
                    title: 'pH',
                    value: deviceData.getFormattedSensorValue(SensorIds.ph, decimals: 2),
                    icon: Icons.science,
                    color: const Color(0xFF43A047),
                    sensorId: SensorIds.ph,
                  ),
                  _buildSensorCard(
                    context: context,
                    title: 'EC',
                    value: deviceData.getFormattedSensorValue(SensorIds.ec, decimals: 2),
                    icon: Icons.electrical_services,
                    color: const Color(0xFF1E88E5),
                    sensorId: SensorIds.ec,
                  ),
                  _buildSensorCard(
                    context: context,
                    title: 'তাপমাত্রা',
                    value: _formatTemperature(deviceData.getFormattedSensorValue(
                      SensorIds.temperature,
                      decimals: 1,
                    )),
                    icon: Icons.thermostat,
                    color: const Color(0xFFE53935),
                    sensorId: SensorIds.temperature,
                  ),
                  _buildSensorCard(
                    context: context,
                    title: 'আর্দ্রতা',
                    value: _formatMoisture(deviceData.getFormattedSensorValue(
                      SensorIds.moisture,
                      decimals: 0,
                    )),
                    icon: Icons.water_drop,
                    color: const Color(0xFF00838F),
                    sensorId: SensorIds.moisture,
                  ),
                  _buildSensorCard(
                    context: context,
                    title: 'N',
                    value: deviceData.getFormattedSensorValue(SensorIds.nitrogen, decimals: 0),
                    icon: Icons.grain,
                    color: const Color(0xFFF57C00),
                    sensorId: SensorIds.nitrogen,
                  ),
                  _buildSensorCard(
                    context: context,
                    title: 'P',
                    value: deviceData.getFormattedSensorValue(SensorIds.phosphorus, decimals: 0),
                    icon: Icons.grass,
                    color: const Color(0xFF7B1FA2),
                    sensorId: SensorIds.phosphorus,
                  ),
                  _buildSensorCard(
                    context: context,
                    title: 'K',
                    value: deviceData.getFormattedSensorValue(SensorIds.potassium, decimals: 0),
                    icon: Icons.opacity,
                    color: const Color(0xFF00695C),
                    sensorId: SensorIds.potassium,
                  ),
                  _buildSensorCard(
                    context: context,
                    title: 'লবণাক্ততা',
                    value: deviceData.getFormattedSensorValue(SensorIds.salinity, decimals: 2),
                    icon: Icons.opacity,
                    color: const Color(0xFF5D4037),
                    sensorId: SensorIds.salinity,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildLastUpdatedInfo(),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            deviceData.name ?? device.id,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            'ID: ${device.id}',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 9,
            ),
          ),
        ],
      ),
      leading: Container(
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87, size: 18),
          onPressed: () => Navigator.pop(context),
          padding: EdgeInsets.zero,
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(10),
          ),
          child: IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black87, size: 18),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('🔄 রিফ্রেশ করা হচ্ছে...'),
                  duration: Duration(seconds: 1),
                  backgroundColor: Color(0xFF4CAF50),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDeviceHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4CAF50).withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.terrain, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deviceData.name ?? 'স্মার্ট সয়েল মনিটর',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                // Row(
                //   children: [
                //     _buildBadge(deviceData.visibility ?? 'Public'),
                //     const SizedBox(width: 6),
                //     _buildBadge(deviceData.domain ?? 'Default'),
                //   ],
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 8),
      ),
    );
  }

  Widget _buildLocationCard() {
    if (deviceData.location == null || !deviceData.location!.isValid) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.location_on,
              color: Color(0xFF4CAF50),
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deviceData.address ?? deviceData.location!.coordinates,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (deviceData.address != null)
                  Text(
                    deviceData.location!.coordinates,
                    style: TextStyle(
                      fontSize: 8,
                      color: Colors.grey[500],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSensorCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String sensorId,
  }) {
    return GestureDetector(
      onTap: () {
        _navigateToSensorDetail(context, sensorId, title, icon, color);
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(icon, size: 14, color: color),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 10,
                  color: color.withOpacity(0.5),
                ),
              ],
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToSensorDetail(
      BuildContext context,
      String sensorId,
      String title,
      IconData icon,
      Color color,
      ) {
    // Get current value
    String value;
    switch (sensorId) {
      case SensorIds.ph:
        value = deviceData.getFormattedSensorValue(SensorIds.ph, decimals: 2);
        break;
      case SensorIds.ec:
        value = deviceData.getFormattedSensorValue(SensorIds.ec, decimals: 2);
        break;
      case SensorIds.temperature:
        value = _formatTemperature(
          deviceData.getFormattedSensorValue(SensorIds.temperature, decimals: 1),
        );
        break;
      case SensorIds.moisture:
        value = _formatMoisture(
          deviceData.getFormattedSensorValue(SensorIds.moisture, decimals: 0),
        );
        break;
      case SensorIds.nitrogen:
        value = deviceData.getFormattedSensorValue(SensorIds.nitrogen, decimals: 0);
        break;
      case SensorIds.phosphorus:
        value = deviceData.getFormattedSensorValue(SensorIds.phosphorus, decimals: 0);
        break;
      case SensorIds.potassium:
        value = deviceData.getFormattedSensorValue(SensorIds.potassium, decimals: 0);
        break;
      case SensorIds.salinity:
        value = deviceData.getFormattedSensorValue(SensorIds.salinity, decimals: 2);
        break;
      default:
        value = '--';
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SensorDetailPage(
          deviceId: device.id,
          deviceName: deviceData.name ?? device.id,
          sensorId: sensorId,
          sensorLabel: title,
          sensorValue: value,
          sensorIcon: icon,
          sensorColor: color,
        ),
      ),
    );
  }

  Widget _buildLastUpdatedInfo() {
    final dateModified = deviceData.dateModified;
    if (dateModified == null) return const SizedBox.shrink();

    String formatToBDTime(DateTime dateTime) {
      final bdTime = dateTime.toUtc().add(const Duration(hours: 6));
      return DateFormat('dd MMM yyyy, hh:mm a').format(bdTime);
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.update, size: 12, color: Colors.grey[500]),
          const SizedBox(width: 4),
          Text(
            'সর্বশেষ আপডেট: ${formatToBDTime(dateModified)}',
            style: TextStyle(fontSize: 10, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  String _formatTemperature(String value) {
    if (value == '--') return '--';
    return '$value°C';
  }

  String _formatMoisture(String value) {
    if (value == '--') return '--';
    return '$value%';
  }
}

// ============================================================================
// SENSOR DETAIL PAGE - SIMPLE DETAIL VIEW
// ============================================================================

class SensorDetailPage extends StatelessWidget {
  final String deviceId;
  final String deviceName;
  final String sensorId;
  final String sensorLabel;
  final String sensorValue;
  final IconData sensorIcon;
  final Color sensorColor;

  const SensorDetailPage({
    Key? key,
    required this.deviceId,
    required this.deviceName,
    required this.sensorId,
    required this.sensorLabel,
    required this.sensorValue,
    required this.sensorIcon,
    required this.sensorColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          sensorLabel,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        leading: Container(
          margin: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(10),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87, size: 18),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Value Display Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [sensorColor, sensorColor.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: sensorColor.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(sensorIcon, size: 40, color: Colors.white.withOpacity(0.9)),
                    const SizedBox(height: 8),
                    Text(
                      sensorLabel,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      sensorValue,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Device: $deviceName',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Info Cards
              Row(
                children: [
                  Expanded(
                    child: _buildInfoCard(
                      'Device ID',
                      deviceId,
                      Icons.devices,
                      Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildInfoCard(
                      'Sensor ID',
                      sensorId,
                      Icons.sensors,
                      Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Coming Soon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Column(
                  children: [
                    Icon(Icons.history, size: 24, color: Colors.grey[400]),
                    const SizedBox(height: 8),
                    Text(
                      'সকল ডেটা শীঘ্রই আসছে',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                    Text(
                      'ডেইলি, সাপ্তাহিক, মাসিক ফিল্টার সহ',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[400],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: Colors.grey[500],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}