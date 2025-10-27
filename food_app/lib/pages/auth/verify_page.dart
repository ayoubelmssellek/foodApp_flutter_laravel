import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_app/pages/delivery/delivery_home_page.dart' ;
import 'package:food_app/providers/auth_providers.dart';
import '../home/client_home_page.dart';

class VerifyPage extends ConsumerStatefulWidget {
  final String userType;
  final String phoneNumber;

  const VerifyPage({
    super.key,
    required this.userType,
    required this.phoneNumber,
  });

  @override
  ConsumerState<VerifyPage> createState() => _VerifyPageState();
}

class _VerifyPageState extends ConsumerState<VerifyPage> with SingleTickerProviderStateMixin {
  final List<TextEditingController> _codeControllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  Timer? _countdownTimer;
  int _countdown = 30;
  bool _isLoading = false;
  bool _isResending = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startCountdown();
    _setupFocusListeners();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0)
        .animate(CurvedAnimation(parent: _animationController, curve: Curves.elasticOut));

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _animationController, curve: Curves.easeIn));

    _animationController.forward();
  }

  void _setupFocusListeners() {
    for (int i = 0; i < _focusNodes.length; i++) {
      _focusNodes[i].addListener(() {
        if (!_focusNodes[i].hasFocus && _codeControllers[i].text.isEmpty) {
          setState(() => _errorMessage = null);
        }
      });
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
      }
    });
  }

  String _getVerificationCode() => _codeControllers.map((c) => c.text).join();

  void _onCodeChanged(String value, int index) {
    setState(() => _errorMessage = null);
    if (value.isNotEmpty && index < 3) _focusNodes[index + 1].requestFocus();
    if (value.isEmpty && index > 0) _focusNodes[index - 1].requestFocus();

    if (_getVerificationCode().length == 4) _verifyCode();
  }

  Future<void> _verifyCode() async {
    if (_getVerificationCode().length != 4) {
      setState(() => _errorMessage = 'الكود يجب أن يتكون من 4 أرقام');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final creds = {
      'number_phone': widget.phoneNumber,
      'code': _getVerificationCode(),
    };

    try {
      final result = await ref.read(verifyCodeProvider(creds).future);

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message']), backgroundColor: Colors.green.shade600),
        );
        _navigateToNextScreen();
      } else {
        setState(() => _errorMessage = result['message'] ?? 'حدث خطأ غير معروف');
        _animationController.forward(from: 0.0);
      }
    } catch (e) {
      setState(() => _errorMessage = 'فشل الاتصال بالخادم');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _navigateToNextScreen() {
    switch (widget.userType) {
      case 'client':
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ClientHomePage()));
        break;
      case 'delivery_driver':
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DeliveryHomePage()));
        break;
      default:
        Navigator.pop(context);
    }
  }

  Future<void> _resendCode() async {
    if (_isResending) return;

    setState(() {
      _isResending = true;
      _countdown = 30;
    });

    // 🔹 استخدام AuthRepository لاحقاً لإعادة إرسال الكود
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      setState(() => _isResending = false);
      _startCountdown();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('تم إعادة إرسال كود التحقق!'), backgroundColor: Colors.green.shade600),
      );
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    for (var c in _codeControllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.deepOrange),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Verify Number", style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.deepOrange.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.deepOrange.withOpacity(0.3), width: 2),
                    ),
                    child: const Icon(Icons.person, size: 40, color: Colors.deepOrange),
                  ),
                  const SizedBox(height: 32),
                  Text("Verify Your Number", style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.grey.shade900)),
                  const SizedBox(height: 12),
                  Text("We've sent a 4-digit code to ${widget.phoneNumber}\nEnter it below to verify your account",
                      style: TextStyle(fontSize: 16, color: Colors.grey.shade600, height: 1.5),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(4, (index) {
                      return SizedBox(
                        width: 60,
                        height: 60,
                        child: TextField(
                          controller: _codeControllers[index],
                          focusNode: _focusNodes[index],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.deepOrange),
                          decoration: InputDecoration(
                            counterText: "",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: _errorMessage != null ? Colors.red : Colors.grey.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.deepOrange, width: 2),
                            ),
                            filled: true,
                            fillColor: _errorMessage != null ? Colors.red.withOpacity(0.05) : Colors.grey.shade50,
                          ),
                          onChanged: (value) => _onCodeChanged(value, index),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  if (_errorMessage != null)
                    Text(_errorMessage!, style: TextStyle(color: Colors.red.shade600, fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: Colors.deepOrange.withOpacity(0.3),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: _isLoading ? null : _verifyCode,
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                            )
                          : const Text("Verify & Continue", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _countdown > 0
                      ? Text("Resend code in $_countdown seconds", style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w500))
                      : TextButton(onPressed: _resendCode, child: const Text("Resend Code", style: TextStyle(color: Colors.deepOrange))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
