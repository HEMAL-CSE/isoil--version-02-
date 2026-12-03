import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddCropPage extends StatefulWidget {
  const AddCropPage({super.key});

  @override
  _AddCropPageState createState() => _AddCropPageState();
}

class _AddCropPageState extends State<AddCropPage> {
  final _formKey = GlobalKey<FormState>();
  final _cropNameController = TextEditingController();
  final _varietyController = TextEditingController();
  final _quantityController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? production_date;
  bool _isLoading = false;
  bool _isLoadingLands = false;
  String? _selectedCropType;
  String? _selectedSeason;
  String? _selectedSoilType;
  String? _selectedLandType;
  String? _selectedStatus;


  String? _selectedCategory;

  List<String> _lands = [];
  String? _errorMessage;

  final List<String> _cropTypes = [
    'ধান',
    'গম',
    'ভুট্টা',
    'আলু',
    'টমেটো',
    'পেঁয়াজ',
    'রসুন',
    'মরিচ',
    'বেগুন',
    'লাউ',
    'কুমড়া',
    'অন্যান্য',
  ];

  final List<String> cropCategory = [
  'আঁশ জাতীয় ফসল',
  'ডাল জাতীয় ফসল',
  'তৈল জাতীয় ফসল',
  'ফডার (ঘাস) জাতীয় ফসল',
  'ফুল জাতীয় ফসল',
  'বাগান জাতীয় ফসল',
 ' মসলা জাতীয় ফসল',
  'শস্য জাতীয় ফসল',
  'শাক সবজি জাতীয় ফসল',
  ];

  final List<String> _soilTypes = [
    'পলি মাটি',
    'খিয়ার মাটি',
  ];

  final List<String> _seasons = [
    'রবি',
    'খরিপ-১',
    'খরিপ-২',
  ];

  final List<String> _statuses = [
    'রোপণ শেষ',
    'বপন সম্পন্ন',
    'চারা প্রস্তুত',
    'পরিকল্পিত',
    'সম্পন্ন',
  ];

  // API base URL - update this to your backend URL
  static const String baseUrl = 'http://68.178.163.174:8080';
  static const String cropsEndpoint = '$baseUrl/crop';
  static const String landsEndpoint = '$baseUrl/land/';

  @override
  void initState() {
    super.initState();
    _fetchLands();
  }

  // Fetch lands from API
  Future<void> _fetchLands() async {
    setState(() {
      _isLoadingLands = true;
      _errorMessage = null;
    });

    try {
      final response = await http.get(Uri.parse(landsEndpoint));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        setState(() {
          _lands = data.map((land) {
            // Adjust these field names based on your actual API response structure
            return land['name']?.toString() ??
                land['landName']?.toString() ??
                land['id']?.toString() ??
                'জমি';
          }).toList();

          // Add "নতুন জমি" option at the end
          _lands.add('নতুন জমি');
        });
      } else {
        setState(() {
          _errorMessage = 'জমি ডেটা লোড করতে ব্যর্থ: ${response.statusCode}';
          // Fallback to default lands
          _lands = ['জমি ১', 'জমি ২', 'জমি ৩', 'নতুন জমি'];
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'ত্রুটি: $e';
        // Fallback to default lands
        _lands = ['জমি ১', 'জমি ২', 'জমি ৩', 'নতুন জমি'];
      });
    } finally {
      setState(() {
        _isLoadingLands = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: production_date ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != production_date) {
      setState(() {
        production_date = picked;
      });
    }
  }

  // API call to create crop
  Future<Map<String, dynamic>> _createCrop(Map<String, dynamic> cropData) async {
    final response = await http.post(
      Uri.parse(cropsEndpoint),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(cropData),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to create crop: ${response.statusCode}');
    }
  }

  void _handleSave() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Prepare data for API
        Map<String, dynamic> cropData = {
          'name': _cropNameController.text,
          'cropType': _selectedCropType,
          'variety': _varietyController.text,
          'quantity': _quantityController.text.isNotEmpty ? double.parse(_quantityController.text) : null,
          'season': _selectedSeason,
          'soilType': _selectedSoilType,
          'landType': _selectedLandType,
          'status': _selectedStatus,
          'productionDate': production_date?.toIso8601String(),
          'notes': _notesController.text,
          'landId': _selectedLandType, // Using land type as land ID

          'cropCategory': _selectedCategory,
        };

        // Remove null values
        cropData.removeWhere((key, value) => value == null);

        await _createCrop(cropData);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ফসলের তথ্য সফলভাবে সংরক্ষিত হয়েছে!'),
            backgroundColor: const Color(0xFF4CAF50),
          ),
        );

        // Navigate back
        Navigator.pop(context);
      } catch (e) {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ত্রুটি: ফসল সংরক্ষণ করা যায়নি। $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.grey[800]),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'নতুন ফসল যোগ করুন',
          style: TextStyle(
            color: Colors.grey[800],
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.help_outline, color: const Color(0xFF4CAF50)),
            onPressed: _showHelpDialog,
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: const Color(0xFF4CAF50)),
            onPressed: _fetchLands,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  margin: EdgeInsets.only(bottom: 24),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Color(0xFF4CAF50).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(40),
                        ),
                        child: Icon(
                          Icons.landscape,
                          size: 40,
                          color: const Color(0xFF4CAF50),
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'নতুন ফসলের তথ্য যোগ করুন',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'ফসলের ধরন, মৌসুম এবং জমি নির্বাচন করুন',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Error message if any
                if (_errorMessage != null)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12),
                    margin: EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning, color: Colors.orange),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(color: Colors.orange[800]),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Basic Information Section
                _buildSectionTitle('মৌলিক তথ্য '),
                SizedBox(height: 16),

                _buildTextField(
                  controller: _cropNameController,
                  label: 'ফসলের নাম',
                  hint: 'উচ্চ ফলনশীল ধান',
                  icon: Icons.grass,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'ফসলের নাম প্রয়োজন';
                    }
                    return null;
                  },
                ),

                // Dropdown section
                SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ফসলের ধরন
                    _buildDropdownField(
                      label: 'ফসলের ধরন',
                      icon: Icons.category,
                      value: _selectedCropType,
                      items: _cropTypes,
                      onChanged: (value) {
                        setState(() {
                          _selectedCropType = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'ফসলের ধরন নির্বাচন করুন';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 16),

                    // মাটির ধরন
                    _buildDropdownField(
                      label: 'মাটির ধরন',
                      icon: Icons.terrain,
                      value: _selectedSoilType,
                      items: _soilTypes,
                      onChanged: (value) {
                        setState(() {
                          _selectedSoilType = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'মাটির ধরন নির্বাচন করুন';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 16),

                    _buildDropdownField(
                      label: 'ফসলের ক্যাটাগরি',
                      icon: Icons.sunny,
                      value: _selectedCategory,
                      items: cropCategory,
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'ফসলের ক্যাটাগরি নির্বাচন করুন';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 16),
                    // ফসলের মৌসুম
                    _buildDropdownField(
                      label: 'ফসলের মৌসুম',
                      icon: Icons.sunny,
                      value: _selectedSeason,
                      items: _seasons,
                      onChanged: (value) {
                        setState(() {
                          _selectedSeason = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'ফসলের মৌসুম নির্বাচন করুন';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 16),

                    // জমি নির্বাচন with loading state
                    _isLoadingLands
                        ? Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.landscape, color: Colors.green),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'জমি ডেটা লোড হচ্ছে...',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ),
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ],
                      ),
                    )
                        : _buildDropdownField(
                      label: 'জমি নির্বাচন',
                      icon: Icons.landscape,
                      value: _selectedLandType,
                      items: _lands,
                      onChanged: (value) {
                        setState(() {
                          _selectedLandType = value;
                          if (value == 'নতুন জমি') {
                            // Navigate to add new land page
                            // Navigator.pushNamed(context, '/land-location');
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('নতুন জমি যোগ করার ফিচারটি শীঘ্রই আসছে'),
                                backgroundColor: Colors.blue,
                              ),
                            );
                          }
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'জমি নির্বাচন করুন';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 16),

                    // অবস্থা
                    _buildDropdownField(
                      label: 'অবস্থা',
                      icon: Icons.info,
                      value: _selectedStatus,
                      items: _statuses,
                      onChanged: (value) {
                        setState(() {
                          _selectedStatus = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'অবস্থা নির্বাচন করুন';
                        }
                        return null;
                      },
                    ),
                  ],
                ),

                SizedBox(height: 16),

                _buildTextField(
                  controller: _varietyController,
                  label: 'ফসলের জাত/ভ্যারাইটি',
                  hint: 'বিআর-২৮, বিআর-২৯, ইত্যাদি',
                  icon: Icons.science,
                ),

                SizedBox(height: 16),

                _buildTextField(
                  controller: _quantityController,
                  label: 'পরিমাণ (কেজি/একর)',
                  hint: '৫০',
                  icon: Icons.scale,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'পরিমাণ প্রয়োজন';
                    }
                    if (double.tryParse(value) == null) {
                      return 'সঠিক সংখ্যা লিখুন';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 24),

                // Planting Information Section
                _buildSectionTitle('রোপণ তথ্য'),
                SizedBox(height: 16),

                // Date Picker
                Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: GestureDetector(
                        onTap: () => _selectDate(context),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 10.0),
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 15.0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10.0),
                            border: Border.all(
                              color: production_date != null ? Colors.green.shade700 : Colors.grey.shade400,
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.06),
                                spreadRadius: 1,
                                blurRadius: 2,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.calendar_month,
                                color: production_date != null ? Colors.green.shade700 : Colors.green.shade700,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  production_date != null
                                      ? "${production_date!.toLocal()}".split(' ')[0]
                                      : 'পরিচর্যার তারিখ নির্বাচন করুন',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: production_date != null ? Colors.black : Colors.black54,
                                    fontWeight: production_date != null ? FontWeight.w500 : FontWeight.normal,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 25,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        color: Theme.of(context).scaffoldBackgroundColor,
                        child: Text(
                          'পরিচর্যার তারিখ:',
                          style: TextStyle(
                            fontSize: 14,
                            color: production_date != null ? Colors.green.shade700 : Colors.green.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 16),

                _buildTextField(
                  controller: _notesController,
                  label: 'বিশেষ নোট',
                  hint: 'সার, সেচ, কীটনাশক সম্পর্কিত তথ্য',
                  icon: Icons.note,
                  maxLines: 4,
                ),

                SizedBox(height: 32),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                        : Text(
                      'ফসল সংরক্ষণ করুন',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 24),

                // View Crops Link
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/cropping');
                    },
                    child: Text(
                      'আমার সব ফসল দেখুন',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4CAF50),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.grey[800],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF4CAF50)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[600]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[600]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: const Color(0xFF4CAF50), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: validator,
    );
  }

  Widget _buildDropdownField({
    required String label,
    required IconData icon,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return DropdownButtonFormField<String>(

      initialValue: value,
      hint: Text("$label নির্বাচন করুন"),   // ⭐ Placeholder here

      value: value,
      // hint: Text("$label নির্বাচন করুন"),
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.green),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('সাহায্য'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ফসল যোগ করার জন্য:'),
              SizedBox(height: 8),
              Text('• ফসলের নাম এবং ধরন নির্বাচন করুন'),
              Text('• মৌসুম এবং জমি নির্বাচন করুন'),
              Text('• রোপণের তারিখ নির্বাচন করুন'),
              Text('• প্রয়োজনীয় তথ্য পূরণ করুন'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('বুঝেছি'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _cropNameController.dispose();
    _varietyController.dispose();
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}