import 'package:flutter/material.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F5),

      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),  // Add padding
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Padding(
                padding: const EdgeInsets.only(bottom: 18.0),
                child: Center(
                  child: Image.asset(
                    'assets/logo.png',
                    height: 50,
                  ),
                ),
              ),

              SizedBox(height: 20,),
              // Image Section
              Container(
                width: MediaQuery.of(context).size.width * 0.7, // 70% of screen width
                height: MediaQuery.of(context).size.height * 0.3, // 30% of screen height
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18), // Set the desired border radius
                  image: DecorationImage(
                    image: AssetImage('assets/images/isoil2.jpeg'), // Image source
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              SizedBox(height: 30),  // Space between image and text

              // Welcome Text and Description
              Column(
                mainAxisAlignment: MainAxisAlignment.center, // উপর-নিচ থেকে মাঝখানে আনবে
                crossAxisAlignment: CrossAxisAlignment.center, // ডানে-বামে থেকে মাঝখানে আনবে
                children: [
                  Text(
                    'I-Soil মোবাইল অ্যাপে আপনাকে স্বাগতম!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Text(
                'AI-ভিত্তিক মাটির পুষ্টি বিশ্লেষণ, পূর্বাভাস ও সার ব্যবহারের '
                    '\n সঠিক নির্দেশনা!',
                style: TextStyle(
                  fontSize: 16, // Set the font size
                  color: Colors.black54,
                  fontWeight: FontWeight.w500
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 30),  // Space between text and button

              // Get Started Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF1E8449), // Dark Green background
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15), // Adjusted horizontal padding for smaller width
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30), // Rounded corners
                  ),
                  minimumSize: Size(120, 50), // Set a specific width (200) and maintain the height
                ),
                onPressed: () {
                  Navigator.pushNamed(context, '/login');
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'অ্যাপে প্রবেশ করুন',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 10), // Space between text and icon
                    Icon(
                      Icons.arrow_forward,
                      color: Colors.white,
                      size: 20,
                    ),
                  ],
                ),
              ),



              SizedBox(height: 32,),

              // Footer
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
                          Padding(
                            padding: const EdgeInsets.only(bottom: 20.0),
                            child: Center(
                              child: Center(child: Text('    System Developed By', style: TextStyle(fontSize: 14),)),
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
}
