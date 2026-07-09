// ignore_for_file: unused_field

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mydemo/user_data.dart';
import 'package:mydemo/screens/home_screen.dart';
import 'dart:math';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final Color _primaryColor = Colors.purple;

  // Form variables
  String firstName = "";
  String lastName = "";
  String dob = "";
  String email = "";
  String password = "";
  String cardNumber = "";
  String otpCode = "";
  String generatedOtp = "";

  // Form keys for validation
  final GlobalKey<FormState> _formKeyStep1 = GlobalKey<FormState>();
  final GlobalKey<FormState> _formKeyStep2 = GlobalKey<FormState>();
  final GlobalKey<FormState> _formKeyStep3 = GlobalKey<FormState>();
  final GlobalKey<FormState> _formKeyOtp = GlobalKey<FormState>();

  // Timer for OTP
  int _otpTimer = 60;
  bool _otpSent = false;
  bool _isResendEnabled = false;

  @override
  void initState() {
    super.initState();
    generatedOtp = "";
    otpCode = "";
  }

  void _nextStep() {
    bool isValid = false;
    
    if (_currentStep == 0) {
      isValid = _formKeyStep1.currentState!.validate();
      if (isValid) {
        _sendOtp();
      }
    } else if (_currentStep == 1) {
      isValid = _formKeyOtp.currentState!.validate();
      if (isValid) {
        if (otpCode == generatedOtp) {
          _pageController.nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
          setState(() => _currentStep++);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Invalid OTP code. Please try again.")),
          );
        }
      }
    } else if (_currentStep == 2) {
      isValid = _formKeyStep2.currentState!.validate();
      if (isValid) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
        setState(() => _currentStep++);
      }
    } else if (_currentStep == 3) {
      isValid = _formKeyStep3.currentState!.validate();
      if (isValid) {
        _signup();
      }
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep--);
    } else {
      Navigator.pop(context);
    }
  }

  void _signup() {
    registeredUsers.add({
      "firstName": firstName,
      "lastName": lastName,
      "dob": dob,
      "email": email,
      "password": password,
      "cardNumber": cardNumber,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Account Created Successfully ✅")),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  void _sendOtp() {
    generatedOtp = (100000 + Random().nextInt(900000)).toString();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("OTP sent to $email: $generatedOtp"),
        duration: const Duration(seconds: 5),
      ),
    );
    
    setState(() {
      _otpSent = true;
      _otpTimer = 60;
      _isResendEnabled = false;
    });
    
    _startOtpTimer();
    
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    setState(() => _currentStep++);
  }

  void _resendOtp() {
    if (_isResendEnabled) {
      _sendOtp();
    }
  }

  void _startOtpTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        if (_otpTimer > 0) {
          setState(() {
            _otpTimer--;
          });
          _startOtpTimer();
        } else {
          setState(() {
            _isResendEnabled = true;
          });
        }
      }
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: _primaryColor,
              onPrimary: Colors.white,
            ), dialogTheme: DialogThemeData(backgroundColor: Colors.white),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      setState(() {
        dob = "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      });
    }
  }

  // Validation functions
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    if (!RegExp(r'^[a-zA-Z0-9.+_-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(value)) {
      return 'Must include uppercase, lowercase & number';
    }
    return null;
  }

  String? _validateName(String? value, String fieldName) {
    if (value == null || value.isEmpty) return '$fieldName is required';
    if (value.length < 2) return '$fieldName must be at least 2 characters';
    if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(value)) {
      return '$fieldName can only contain letters';
    }
    return null;
  }

  String? _validateDOB(String? value) {
    if (value == null || value.isEmpty) return 'Date of Birth is required';
    if (!RegExp(r'^(0[1-9]|[12][0-9]|3[01])/(0[1-9]|1[0-2])/\d{4}$').hasMatch(value)) {
      return 'Enter valid DD/MM/YYYY format';
    }
    return null;
  }

  String? _validateCardNumber(String? value) {
    if (value == null || value.isEmpty) return 'Card number is required';
    if (value.length != 16 || !RegExp(r'^[0-9]{16}$').hasMatch(value)) {
      return 'Card number must be 16 digits';
    }
    return null;
  }

  String? _validateOtp(String? value) {
    if (value == null || value.isEmpty) return 'OTP is required';
    if (value.length != 6 || !RegExp(r'^[0-9]{6}$').hasMatch(value)) {
      return 'Enter a valid 6-digit OTP';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Scaffold(
      backgroundColor: Colors.grey[300],
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: size.width * 0.85,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo - har step pe dikhega
                const Icon(
                  Icons.account_balance_wallet,
                  size: 60,
                  color: Colors.purple,
                ),
                const SizedBox(height: 8),
                const Text(
                  "CashKaro",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
                const SizedBox(height: 20),
                
                // Progress indicator (simple version)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < 4; i++)
                      Container(
                        width: 20,
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: i <= _currentStep ? _primaryColor : Colors.grey[300],
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                
                // Steps content
                SizedBox(
                  height: 300, // Fixed height for consistent box size
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      // Step 1: Account Details
                      _buildAccountStep(),
                      
                      // Step 2: OTP Verification
                      _buildOtpStep(),
                      
                      // Step 3: Personal Information
                      _buildPersonalInfoStep(),
                      
                      // Step 4: Payment Information
                      _buildPaymentStep(),
                    ],
                  ),
                ),
                
                // Navigation buttons
                const SizedBox(height: 20),
                Row(
                  children: [
                    // Back button
                    if (_currentStep > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _previousStep,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text("Back"),
                        ),
                      ),
                    
                    if (_currentStep > 0) const SizedBox(width: 10),
                    
                    // Next/Submit button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _nextStep,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _currentStep == 3 ? "Create Account" : "Continue",
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Step 1: Account Details
  Widget _buildAccountStep() {
    return Form(
      key: _formKeyStep1,
      child: Column(
        children: [
          TextFormField(
            decoration: _inputDecoration("Email Address", Icons.email),
            onChanged: (val) => email = val.trim(),
            validator: _validateEmail,
          ),
          const SizedBox(height: 16),
          TextFormField(
            decoration: _inputDecoration("Create Password", Icons.lock),
            obscureText: true,
            onChanged: (val) => password = val,
            validator: _validatePassword,
          ),
          const SizedBox(height: 10),
          const Text(
            "Use at least 6 characters with uppercase, lowercase & number",
            style: TextStyle(color: Colors.grey, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Step 2: OTP Verification
  Widget _buildOtpStep() {
    return Form(
      key: _formKeyOtp,
      child: Column(
        children: [
          const Text(
            "Enter the 6-digit code sent to your email",
            style: TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            email,
            style: TextStyle(
              color: _primaryColor,
              fontWeight: FontWeight.bold
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            decoration: _inputDecoration("Enter OTP Code", Icons.lock),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            onChanged: (val) => otpCode = val,
            validator: _validateOtp,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Didn't receive the code? ",
                style: TextStyle(color: Colors.grey[700]),
              ),
              GestureDetector(
                onTap: _resendOtp,
                child: Text(
                  _isResendEnabled ? "Resend" : "Resend in $_otpTimer s",
                  style: TextStyle(
                    color: _isResendEnabled ? _primaryColor : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Step 3: Personal Information
  Widget _buildPersonalInfoStep() {
    return Form(
      key: _formKeyStep2,
      child: Column(
        children: [
          TextFormField(
            decoration: _inputDecoration("First Name", Icons.person),
            onChanged: (val) => firstName = val.trim(),
            validator: (val) => _validateName(val, "First Name"),
          ),
          const SizedBox(height: 16),
          TextFormField(
            decoration: _inputDecoration("Last Name", Icons.person),
            onChanged: (val) => lastName = val.trim(),
            validator: (val) => _validateName(val, "Last Name"),
          ),
          const SizedBox(height: 16),
          TextFormField(
            decoration: _inputDecoration("Date of Birth (DD/MM/YYYY)", Icons.calendar_today),
            onTap: () => _selectDate(context),
            readOnly: true,
            controller: TextEditingController(text: dob),
            validator: _validateDOB,
          ),
        ],
      ),
    );
  }

  // Step 4: Payment Information
  Widget _buildPaymentStep() {
    return Form(
      key: _formKeyStep3,
      child: Column(
        children: [
          TextFormField(
            decoration: _inputDecoration("Card Number", Icons.credit_card),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(16),
            ],
            onChanged: (val) => cardNumber = val.trim(),
            validator: _validateCardNumber,
          ),
          const SizedBox(height: 10),
          const Text(
            "Enter your 16-digit card number",
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      prefixIcon: Icon(icon, color: _primaryColor),
      floatingLabelBehavior: FloatingLabelBehavior.never, // ← YEH LINE ADD KI HAI
    );
  }
}