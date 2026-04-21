import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class ForgotPasswordScreen extends StatefulWidget {
  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  
  int _step = 0; // 0: Email, 1: OTP, 2: New Password
  bool _isLoading = false;
  String? _receivedOtp; // For convenience in this demo

  Future<void> _requestOTP() async {
    if (_emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Email wajib diisi')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final response = await ApiService.post('/auth/forgot-password/request', {
        'email': _emailController.text,
      });
      
      if (response['otp'] != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('OTP (Simulasi): ${response['otp']}'),
          duration: Duration(seconds: 15),
          backgroundColor: Colors.blue,
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('OTP telah dikirim ke email Anda! Silakan cek kotak masuk.'),
        ));
      }
      
      setState(() => _step = 1);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('OTP wajib diisi')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ApiService.post('/auth/forgot-password/verify', {
        'email': _emailController.text,
        'otp': _otpController.text,
      });
      setState(() => _step = 2);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Password baru wajib diisi')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ApiService.post('/auth/forgot-password/reset', {
        'email': _emailController.text,
        'otp': _otpController.text,
        'newPassword': _passwordController.text,
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Password berhasil diperbarui!')));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.light().copyWith(
        primaryColor: Colors.black,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: AppBarTheme(backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text('LUPA PASSWORD', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w300)),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStepper(),
              SizedBox(height: 40),
              if (_step == 0) _buildEmailStep(),
              if (_step == 1) _buildOTPStep(),
              if (_step == 2) _buildPasswordStep(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepper() {
    return Row(
      children: [
        _stepCircle('1', _step >= 0),
        _stepLine(_step >= 1),
        _stepCircle('2', _step >= 1),
        _stepLine(_step >= 2),
        _stepCircle('3', _step >= 2),
      ],
    );
  }

  Widget _stepCircle(String text, bool active) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: active ? Colors.black : Colors.grey[200],
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(text, style: TextStyle(color: active ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _stepLine(bool active) {
    return Expanded(
      child: Container(
        height: 2,
        color: active ? Colors.black : Colors.grey[200],
      ),
    );
  }

  Widget _buildEmailStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Masukkan email terdaftar Anda.', style: TextStyle(color: Colors.grey)),
        SizedBox(height: 24),
        TextField(
          controller: _emailController,
          decoration: InputDecoration(
            labelText: 'Email',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        SizedBox(height: 32),
        _buildButton('KIRIM OTP', _requestOTP),
      ],
    );
  }

  Widget _buildOTPStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Masukkan 6 digit kode OTP yang dikirim ke email Anda.', style: TextStyle(color: Colors.grey)),
        SizedBox(height: 24),
        TextField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          style: TextStyle(letterSpacing: 8, fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            labelText: 'Kode OTP',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        SizedBox(height: 32),
        _buildButton('VERIFIKASI OTP', _verifyOTP),
      ],
    );
  }

  Widget _buildPasswordStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Buat password baru yang kuat.', style: TextStyle(color: Colors.grey)),
        SizedBox(height: 24),
        TextField(
          controller: _passwordController,
          obscureText: true,
          decoration: InputDecoration(
            labelText: 'Password Baru',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        SizedBox(height: 32),
        _buildButton('RESET PASSWORD', _resetPassword),
      ],
    );
  }

  Widget _buildButton(String text, VoidCallback onPressed) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.black,
        minimumSize: Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: _isLoading ? null : onPressed,
      child: _isLoading 
        ? SpinKitThreeBounce(color: Colors.white, size: 20)
        : Text(text, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }
}
