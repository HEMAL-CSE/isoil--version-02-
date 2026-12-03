import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:krishimanage/services/auth_api_service.dart';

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
  }

  Future<void> loginUser() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authData = await AuthApiService.login(
        identifier: _phoneController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });

      final user = authData['user'];
      if (user is! Map<String, dynamic>) {
        Fluttertoast.showToast(
          msg: "সার্ভার থেকে ব্যবহারকারীর তথ্য পাওয়া যায়নি।",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
        return;
      }

      final role = user['role']?.toString().toUpperCase() ?? '';
      final isApproved = user['approved'] == true;

      if (!isApproved && role != 'ADMIN') {
        await AuthApiService.clearSession();
        Fluttertoast.showToast(
          msg:
              "আপনার অ্যাকাউন্টটি এখনো অনুমোদিত হয়নি। অনুগ্রহ করে অ্যাডমিনের অনুমোদনের জন্য অপেক্ষা করুন।",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.orange,
          textColor: Colors.white,
        );
        return;
      }

      await AuthApiService.saveSession(authData);

      Fluttertoast.showToast(
        msg: "লগইন সফল হয়েছে!",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );

      if (!mounted) return;
      if (role == 'FARMER') {
        Navigator.pushReplacementNamed(context, '/');
      } else if (role == 'ADVISER') {
        Navigator.pushReplacementNamed(context, '/agricultureofficer');
      } else if (role == 'ADMIN') {
        Navigator.pushReplacementNamed(context, '/admindashboard');
      } else {
        Navigator.pushReplacementNamed(context, '/');
      }
    } on AuthApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      Fluttertoast.showToast(
        msg: e.toString(),
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      Fluttertoast.showToast(
        msg: "নেটওয়ার্ক ত্রুটি: $e",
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

                        // Identifier (Email or Phone Number)
                        _buildSectionTitle('ইমেইল বা মোবাইল নম্বর'),
                        SizedBox(height: 16),

                        _buildTextField(
                          controller: _phoneController,
                          label: 'ইমেইল বা মোবাইল নম্বর',
                          hint: 'example@email.com অথবা 017XXXXXXXX',
                          icon: Icons.person_outline,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            final trimmed = value?.trim() ?? '';
                            if (trimmed.isEmpty) {
                              return 'ইমেইল বা মোবাইল নম্বর প্রয়োজন';
                            }
                            if (trimmed.contains('@')) {
                              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,}$')
                                  .hasMatch(trimmed)) {
                                return 'সঠিক ইমেইল লিখুন';
                              }
                            } else if (!RegExp(r'^[+]?[0-9]{7,15}$')
                                .hasMatch(trimmed)) {
                              return 'সঠিক মোবাইল নম্বর বা ইমেইল লিখুন';
                            }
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

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _otpController.dispose();
    super.dispose();
  }
}