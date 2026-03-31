import 'package:flutter/material.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _heightController = TextEditingController(text: '175');
  final _weightController = TextEditingController(text: '70');
  double? _bmi;
  String _status = '';
  String _statusMessage = '';
  bool _hasResult = false;

  void _calculate() {
    final height = double.tryParse(_heightController.text);
    final weight = double.tryParse(_weightController.text);
    if (height == null || weight == null || height <= 0) return;

    final heightM = height / 100;
    final bmi = weight / (heightM * heightM);

    String status;
    String message;
    if (bmi < 18.5) {
      status = 'Underweight';
      message = 'Your BMI indicates you may be underweight. Consider consulting a nutritionist for a balanced diet plan.';
    } else if (bmi < 25) {
      status = 'Normal Range';
      message = 'Your BMI indicates a healthy balance. Maintaining this atelier-level precision requires consistent movement and mindful consumption.';
    } else if (bmi < 30) {
      status = 'Overweight';
      message = 'Your BMI is slightly above the normal range. Small lifestyle adjustments can help you achieve your ideal balance.';
    } else {
      status = 'Obese';
      message = 'Your BMI indicates obesity. We recommend consulting a healthcare professional for a personalized plan.';
    }

    setState(() {
      _bmi = bmi;
      _status = status;
      _statusMessage = message;
      _hasResult = true;
    });
    FocusScope.of(context).unfocus();
  }

  Color get _statusColor {
    if (_bmi == null) return const Color(0xFF1A6B6B);
    if (_bmi! < 18.5) return Colors.orange;
    if (_bmi! < 25) return const Color(0xFF1A6B6B);
    if (_bmi! < 30) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F6),
      body: SafeArea(
        child: Column(
          children: [
            _AppBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    const Text(
                      'Health\nAtelier.',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A1A1A),
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Refine your physical equilibrium through architectural precision. Use our tailored diagnostic tools to monitor your progress.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF777777),
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 28),
                    _InputSection(
                      label: 'DIMENSIONS',
                      icon: Icons.straighten_outlined,
                      inputLabel: 'Height (cm)',
                      controller: _heightController,
                    ),
                    const SizedBox(height: 16),
                    _InputSection(
                      label: 'MASS',
                      icon: Icons.monitor_weight_outlined,
                      inputLabel: 'Weight (kg)',
                      controller: _weightController,
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: _calculate,
                        icon: const Icon(Icons.calculate_outlined, size: 18),
                        label: const Text(
                          'Calculate Result',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A6B6B),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                    if (_hasResult) ...[
                      const SizedBox(height: 24),
                      _ResultCard(
                        bmi: _bmi!,
                        status: _status,
                        statusMessage: _statusMessage,
                        statusColor: _statusColor,
                      ),
                    ],
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          const Icon(Icons.menu, color: Color(0xFF2C2C2C), size: 22),
          const SizedBox(width: 12),
          const Text(
            'Calculator',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2C2C2C),
            ),
          ),
          const Spacer(),
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFF1A6B6B),
            child: const Icon(Icons.person, color: Colors.white, size: 18),
          ),
        ],
      ),
    );
  }
}

class _InputSection extends StatelessWidget {
  final String label;
  final IconData icon;
  final String inputLabel;
  final TextEditingController controller;

  const _InputSection({
    required this.label,
    required this.icon,
    required this.inputLabel,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF888888),
                letterSpacing: 1.4,
              ),
            ),
            const Spacer(),
            Icon(icon, size: 18, color: const Color(0xFF1A6B6B)),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A1A),
          ),
          decoration: InputDecoration(
            labelText: inputLabel,
            labelStyle: const TextStyle(
              color: Color(0xFFAAAAAA),
              fontSize: 13,
            ),
            filled: true,
            fillColor: const Color(0xFFEEF3F3),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  final double bmi;
  final String status;
  final String statusMessage;
  final Color statusColor;

  const _ResultCard({
    required this.bmi,
    required this.status,
    required this.statusMessage,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CURRENT INDEX',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFFAAAAAA),
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                bmi.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A1A),
                  height: 1,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 8, left: 4),
                child: Text(
                  'kg/m²',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFFAAAAAA),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: statusColor, width: 3),
              ),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'STATUS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFAAAAAA),
                        letterSpacing: 1.2,
                      ),
                    ),
                    Text(
                      status,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Icon(Icons.check_circle, color: statusColor, size: 22),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            statusMessage,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF666666),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Chip(text: 'Target: 18.5 – 24.9'),
              const SizedBox(width: 8),
              _Chip(text: 'Last Check: Today'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  const _Chip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11, color: Color(0xFF777777)),
      ),
    );
  }
}
