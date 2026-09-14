import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:krishimanage/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _otpController = TextEditingController();

  String _selectedUserType = 'select';
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _isOtpSent = false;
  bool _isOtpVerified = false;
  int _otpResendTimer = 30;
  bool _canResendOtp = false;

  final List<String> _userTypes = ['select','farmer', 'supervisor', 'admin'];

  final Map<String, String> _userTypeLabels = {
    'select': 'ব্যবহারকারীর ধরন',
    'farmer': 'কৃষক',
    'supervisor': 'কৃষি পরামর্শক',
    'admin': 'ডেটা বিশ্লেষক'
  };

  final Map<String, IconData> _userTypeIcons = {
    'select': Icons.arrow_downward,
    'farmer': Icons.agriculture,
    'supervisor': Icons.supervisor_account,
    'admin': Icons.person,
  };

  @override
  void initState() {
    super.initState();
    _startOtpTimer();
  }

  void _startOtpTimer() {
    Future.delayed(Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          if (_otpResendTimer > 0) {
            _otpResendTimer--;
            _startOtpTimer();
          } else {
            _canResendOtp = true;
          }
        });
      }
    });
  }

  Map<String, dynamic> decodeJwtToken(String token) {
    // Check if the token is valid
    try {
      // Decode the JWT token
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);

      // Extract the values of 'user_id' and 'role'
      String userId = decodedToken['user_id'];
      String role = decodedToken['role'];

      // Print the values or use them in your app
      return decodedToken;
    } catch (e) {
      print("Error decoding token: $e");
    }

    return {};
  }

  Future<bool> checkUserApproval(String role, String userId) async {
    try {
      if (role == 'farmer') {
        final response = await get(
          Uri.parse('http://68.178.163.174:8080/farmer/user/$userId'),
        );

        if (response.statusCode == 200) {
          final farmerData = json.decode(response.body);
          return farmerData['approved'] == true;
        }
      } else if (role == 'adviser') {
        final response = await get(
          Uri.parse('http://68.178.163.174:8080/adviser/user/$userId'),
        );

        if (response.statusCode == 200) {
          final adviserData = json.decode(response.body);
          return adviserData['approved'] == true;
        }
      }
      return false;
    } catch (e) {
      print("Error checking approval status: $e");
      return false;
    }
  }

  Future<void> checkAndUpdateFCMToken(String userId) async {
    try {
      // Get current FCM token from NotificationService
      String? currentFcmToken = NotificationService.fcmToken;

      if (currentFcmToken == null) {
        // Try to get token from Firebase directly
        currentFcmToken = await FirebaseMessaging.instance.getToken();
      }

      if (currentFcmToken == null) {
        print('⚠️ FCM token is null, skipping update');
        return;
      }

      // Get user data from server to check current FCM token
      final userResponse = await get(
        Uri.parse('http://68.178.163.174:8080/user/$userId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (userResponse.statusCode == 200) {
        final userData = json.decode(userResponse.body);
        final String? serverFcmToken = userData['fcmToken'];

        print('🔍 Server FCM Token: $serverFcmToken');
        print('📱 Current FCM Token: $currentFcmToken');

        // Check if tokens are different or server token is null
        if (serverFcmToken != currentFcmToken) {
          print('🔄 Updating FCM token on server...');

          // Prepare update data
          final Map<String, dynamic> updateData = {
            'fcmToken': currentFcmToken,
          };

          // Update FCM token on server using PUT method
          final updateResponse = await put(
            Uri.parse('http://68.178.163.174:8080/user/$userId/fcm-token'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode(updateData),
          );

          if (updateResponse.statusCode == 200) {
            print('✅ FCM token updated successfully on server');

            // Also save to SharedPreferences for consistency
            SharedPreferences prefs = await SharedPreferences.getInstance();
            await prefs.setString('fcm_token', currentFcmToken);

            Fluttertoast.showToast(
              msg: "Device registered successfully",
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.BOTTOM,
            );
          } else {
            print('❌ Failed to update FCM token: ${updateResponse.statusCode}');
            print('Response: ${updateResponse.body}');
          }
        } else {
          print('✅ FCM token is already up to date');
        }
      } else {
        print('❌ Failed to fetch user data: ${userResponse.statusCode}');
      }
    } catch (e) {
      print('❌ Error in checkAndUpdateFCMToken: $e');
    }
  }

// Update the loginUser function to include FCM token check
  Future<void> loginUser() async {
    // Check if the phone number and password fields are not empty
    if (_phoneController.text.isNotEmpty && _passwordController.text.isNotEmpty) {
      setState(() {
        _isLoading = true;
      });

      final Map<String, dynamic> loginData = {
        'userCode': _phoneController.text,
        'password': _passwordController.text,
      };

      try {
        final response = await post(
          Uri.parse('http://68.178.163.174:8080/user/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(loginData),
        );

        setState(() {
          _isLoading = false;
        });

        if (response.statusCode == 200) {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', response.body);

          Map decodedToken = decodeJwtToken(response.body);
          String role = decodedToken['role'];
          String user_id = decodedToken['user_id'];

          // Check and update FCM token
          await checkAndUpdateFCMToken(user_id);

          if(role == 'farmer'){
            bool isApproved = await checkUserApproval(role, user_id);
            if (!isApproved && role != 'admin') {
              Fluttertoast.showToast(
                msg: "Your account is pending approval. Please wait for admin approval.",
                toastLength: Toast.LENGTH_LONG,
                gravity: ToastGravity.BOTTOM,
                backgroundColor: Colors.orange,
                textColor: Colors.white,
              );
              return;
            }

            Fluttertoast.showToast(
              msg: "Login Successful",
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.BOTTOM,
              backgroundColor: Colors.green,
              textColor: Colors.white,
            );

            var url  = Uri.parse('http://68.178.163.174:8080/farmer/user/${user_id}');
            Response res2 = await get(url);
            var resBody = jsonDecode(res2.body);

            await prefs.setString('farmer_id', resBody['id'].toString());
            await prefs.setString('user_id', user_id.toString());
            Navigator.pushReplacementNamed(context, '/');
          } else if(role == 'adviser'){
            bool isApproved = await checkUserApproval(role, user_id);
            if (!isApproved && role != 'admin') {
              Fluttertoast.showToast(
                msg: "Your account is pending approval. Please wait for admin approval.",
                toastLength: Toast.LENGTH_LONG,
                gravity: ToastGravity.BOTTOM,
                backgroundColor: Colors.orange,
                textColor: Colors.white,
              );
              return;
            }

            Fluttertoast.showToast(
              msg: "Login Successful",
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.BOTTOM,
              backgroundColor: Colors.green,
              textColor: Colors.white,
            );

            var url  = Uri.parse('http://68.178.163.174:8080/adviser/user/${user_id}');
            Response res2 = await get(url);
            var resBody = jsonDecode(res2.body);

            await prefs.setString('adviser_id', resBody['id'].toString());
            await prefs.setString('user_id', user_id.toString());
            Navigator.pushReplacementNamed(context, '/agricultureofficer');
          } else if(role == 'admin'){
            Fluttertoast.showToast(
              msg: "Login Successful",
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.BOTTOM,
              backgroundColor: Colors.green,
              textColor: Colors.white,
            );

            await prefs.setString('user_id', user_id.toString());
            Navigator.pushReplacementNamed(context, '/admindashboard');
          }
        } else {
          Fluttertoast.showToast(
            msg: "Invalid credentials",
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Colors.red,
            textColor: Colors.white,
          );
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        Fluttertoast.showToast(
          msg: "An error occurred: $e",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } else {
      Fluttertoast.showToast(
        msg: "Please enter both user code and password",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.orange,
        textColor: Colors.white,
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [

              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: Image.asset(
                    'assets/logo.png',
                    height: 50,
                    width: 50, // Important: add width for perfect circle
                  ),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Center(
                          child: Container(
                            margin: EdgeInsets.only(bottom: 32),
                            child: Column(
                              children: [
                                Text(
                                  'Isoil অ্যাপে লগইন করুন',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[800],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'আপনার অ্যাকাউন্টে প্রবেশ করুন',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),

                        // User Type Selection
                        _buildSectionTitle('ব্যবহারকারীর ধরন'),
                        SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedUserType,
                            decoration: InputDecoration(
                              labelText: 'ব্যবহারকারীর ধরন নির্বাচন করুন',
                              prefixIcon: Icon(Icons.person, color: Color(0xFF4CAF50)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey[300]!),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey[300]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Color(0xFF4CAF50), width: 2),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            items: _userTypes.map((String type) {
                              return DropdownMenuItem<String>(
                                value: type,
                                child: Row(
                                  children: [
                                    Icon(_userTypeIcons[type]!, color: Color(0xFF4CAF50)),
                                    SizedBox(width: 12),
                                    Text(_userTypeLabels[type]!),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (String? value) {
                              setState(() {
                                _selectedUserType = value!;
                                _isOtpSent = false;
                                _isOtpVerified = false;
                                _otpResendTimer = 30;
                                _canResendOtp = false;
                                _startOtpTimer();
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'ব্যবহারকারীর ধরন নির্বাচন করুন';
                              }
                              return null;
                            },
                          ),
                        ),

                        SizedBox(height: 24),

                        // Phone Number
                        _buildSectionTitle('ইউজার কোড'),
                        SizedBox(height: 16),

                        _buildTextField(
                          controller: _phoneController,
                          label: 'ইউজার কোড',
                          hint: ' ইউজার কোড দিন',
                          icon: Icons.phone,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(11),
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'ইউজার কোড প্রয়োজন';
                            }
                            // if (value.length < 11) {
                            //   return 'সঠিক ফোন নম্বর লিখুন';
                            // }
                            return null;
                          },
                        ),

                        SizedBox(height: 24),

                        // Authentication Method
                        // if (_selectedUserType == 'farmer') ...[
                        //   // OTP Section for Farmers
                        //   _buildSectionTitle('ওটিপি যাচাইকরণ'),
                        //   SizedBox(height: 16),
                        //
                        //   if (!_isOtpSent) ...[
                        //     SizedBox(
                        //       width: double.infinity,
                        //       child: ElevatedButton(
                        //         onPressed: _isLoading ? null : _sendOtp,
                        //         style: ElevatedButton.styleFrom(
                        //           backgroundColor: Color(0xFF4CAF50),
                        //           padding: EdgeInsets.symmetric(vertical: 16),
                        //           shape: RoundedRectangleBorder(
                        //             borderRadius: BorderRadius.circular(12),
                        //           ),
                        //         ),
                        //         child: _isLoading
                        //             ? SizedBox(
                        //                 width: 20,
                        //                 height: 20,
                        //                 child: CircularProgressIndicator(
                        //                   strokeWidth: 2,
                        //                   valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        //                 ),
                        //               )
                        //             : Text(
                        //                 'ওটিপি পাঠান',
                        //                 style: TextStyle(
                        //                   fontSize: 16,
                        //                   fontWeight: FontWeight.bold,
                        //                   color: Colors.white,
                        //                 ),
                        //               ),
                        //       ),
                        //     ),
                        //   ] else ...[
                        //     _buildTextField(
                        //       controller: _otpController,
                        //       label: 'ওটিপি কোড',
                        //       hint: '৬ অঙ্কের কোড লিখুন',
                        //       icon: Icons.security,
                        //       keyboardType: TextInputType.number,
                        //       inputFormatters: [
                        //         FilteringTextInputFormatter.digitsOnly,
                        //         LengthLimitingTextInputFormatter(6),
                        //       ],
                        //       validator: (value) {
                        //         if (value == null || value.isEmpty) {
                        //           return 'ওটিপি কোড প্রয়োজন';
                        //         }
                        //         if (value.length != 6) {
                        //           return '৬ অঙ্কের কোড লিখুন';
                        //         }
                        //         return null;
                        //       },
                        //     ),
                        //
                        //     SizedBox(height: 16),
                        //
                        //     Row(
                        //       children: [
                        //         Expanded(
                        //           child: ElevatedButton(
                        //             onPressed: _isLoading ? null : _verifyOtp,
                        //             style: ElevatedButton.styleFrom(
                        //               backgroundColor: Color(0xFF4CAF50),
                        //               padding: EdgeInsets.symmetric(vertical: 16),
                        //               shape: RoundedRectangleBorder(
                        //                 borderRadius: BorderRadius.circular(12),
                        //               ),
                        //             ),
                        //             child: _isLoading
                        //                 ? SizedBox(
                        //                     width: 20,
                        //                     height: 20,
                        //                     child: CircularProgressIndicator(
                        //                       strokeWidth: 2,
                        //                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        //                     ),
                        //                   )
                        //                 : Text(
                        //                     'ওটিপি যাচাই করুন',
                        //                     style: TextStyle(
                        //                       fontSize: 16,
                        //                       fontWeight: FontWeight.bold,
                        //                       color: Colors.white,
                        //                     ),
                        //                   ),
                        //           ),
                        //         ),
                        //         SizedBox(width: 12),
                        //         OutlinedButton(
                        //           onPressed: _canResendOtp ? _resendOtp : null,
                        //           style: OutlinedButton.styleFrom(
                        //             side: BorderSide(color: Color(0xFF4CAF50)),
                        //             padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        //             shape: RoundedRectangleBorder(
                        //               borderRadius: BorderRadius.circular(12),
                        //             ),
                        //           ),
                        //           child: Text(
                        //             _canResendOtp ? 'পুনরায় পাঠান' : '${_otpResendTimer}s',
                        //             style: TextStyle(
                        //               color: _canResendOtp ? Color(0xFF4CAF50) : Colors.grey,
                        //             ),
                        //           ),
                        //         ),
                        //       ],
                        //     ),
                        //   ],
                        // ] else ...[
                        // Password Section for Supervisors and Admins
                        _buildSectionTitle('পাসওয়ার্ড'),
                        SizedBox(height: 16),

                        _buildTextField(
                          controller: _passwordController,
                          label: 'পাসওয়ার্ড',
                          hint: 'আপনার পাসওয়ার্ড লিখুন',
                          icon: Icons.lock,
                          isPassword: true,
                          isPasswordVisible: _isPasswordVisible,
                          onPasswordVisibilityChanged: (value) {
                            setState(() {
                              _isPasswordVisible = value;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'পাসওয়ার্ড প্রয়োজন';
                            }
                            return null;
                          },
                        ),
                        // ],

                        SizedBox(height: 32),

                        // Login Button
                        // if ((_selectedUserType == 'farmer' && _isOtpVerified) ||
                        //     (_selectedUserType != 'farmer')) ...[
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : loginUser,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF4CAF50),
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
                              'লগইন করুন',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        // ],

                        SizedBox(height: 24),

                        // Registration Link
                        Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'অ্যাকাউন্ট নেই? ',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/user_type_selection');
                                },
                                child: Text(
                                  'নিবন্ধন করুন',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4CAF50),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 16),

                        // Forgot Password (for supervisors and admins)
                        // if (_selectedUserType != 'farmer') ...[
                        Center(
                          child: TextButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('পাসওয়ার্ড পুনরুদ্ধার বৈশিষ্ট্য শীঘ্রই আসছে'),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                            },
                            child: Text(
                              'পাসওয়ার্ড ভুলে গেছেন?',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF4CAF50),
                              ),
                            ),
                          ),
                        ),
                        // ],
                      ],
                    ),
                  ),
                ),
              ),

              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Container(

                      width: 100,
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 20.0),
                            child: Center(
                              child: Center(child: Text('   Financially Supported By', style: TextStyle(fontSize: 14),)),
                            ),
                          ),
                          Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 18.0),
                                child: Center(
                                  child: Image.asset(
                                    'assets/govtlogo.png',
                                    height: 40,
                                  ),
                                ),
                              ),

                              SizedBox(width: 10,),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 18.0),
                                child: Center(
                                  child: Image.asset(
                                    'assets/bcct.png',
                                    height: 40,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 130,
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 20.0),
                            child: Center(
                              child: Center(child: Text('  Planned and  Implemented By', style: TextStyle(fontSize: 14),)),
                            ),
                          ),
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 18.0),
                              child: Center(
                                child: Image.asset(
                                  'assets/rdalogo.png',
                                  height: 40,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      width: 100,
                      child: Column(
                        children: [
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 20.0),
                              child: Center(
                                child: Center(child: Text('   System Developed By', style: TextStyle(fontSize: 14),)),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 18.0),
                            child: Center(
                              child: Image.asset(
                                'assets/wsdlogo.png',
                                height: 40,
                              ),
                            ),
                          ),
                        ],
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
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    bool isPassword = false,
    bool isPasswordVisible = false,
    Function(bool)? onPasswordVisibilityChanged,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      obscureText: isPassword && !isPasswordVisible,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: Color(0xFF4CAF50)),
        suffixIcon: isPassword
            ? IconButton(
          icon: Icon(
            isPasswordVisible ? Icons.visibility : Icons.visibility_off,
            color: Colors.grey[600],
          ),
          onPressed: () {
            onPasswordVisibilityChanged?.call(!isPasswordVisible);
          },
        )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFF4CAF50), width: 2),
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

  void _sendOtp() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // Simulate OTP sending
      await Future.delayed(Duration(seconds: 2));

      setState(() {
        _isLoading = false;
        _isOtpSent = true;
        _otpResendTimer = 30;
        _canResendOtp = false;
      });

      _startOtpTimer();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ওটিপি পাঠানো হয়েছে: 123456'),
          backgroundColor: Color(0xFF4CAF50),
        ),
      );
    }
  }

  void _verifyOtp() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // Simulate OTP verification
      await Future.delayed(Duration(seconds: 1));

      setState(() {
        _isLoading = false;
        _isOtpVerified = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ওটিপি যাচাইকরণ সফল!'),
          backgroundColor: Color(0xFF4CAF50),
        ),
      );
    }
  }

  void _resendOtp() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate OTP resending
    await Future.delayed(Duration(seconds: 1));

    setState(() {
      _isLoading = false;
      _otpResendTimer = 30;
      _canResendOtp = false;
    });

    _startOtpTimer();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ওটিপি পুনরায় পাঠানো হয়েছে: 123456'),
        backgroundColor: Color(0xFF4CAF50),
      ),
    );
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // Simulate login process
      await Future.delayed(Duration(seconds: 2));

      setState(() {
        _isLoading = false;
      });

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('লগইন সফল হয়েছে!'),
          backgroundColor: Color(0xFF4CAF50),
        ),
      );

      // Navigate to main app
      Navigator.pushReplacementNamed(context, '/');
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _otpController.dispose();
    super.dispose();
  }
}