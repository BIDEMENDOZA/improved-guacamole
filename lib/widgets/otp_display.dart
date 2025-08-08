import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';

class OTPDisplay extends StatelessWidget {
  const OTPDisplay({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AppController>();

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text(
              'One-Time Password',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Obx(() {
              return GestureDetector(
                onTap: () => _copyToClipboard(context, controller.currentOTP.value),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        controller.currentOTP.value.isNotEmpty
                            ? _formatOTP(controller.currentOTP.value)
                            : '------',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Courier',
                          letterSpacing: 4,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.copy,
                        color: Colors.blue.shade600,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            Obx(() {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.timer,
                    color: _getTimerColor(controller.remainingSeconds.value),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Refreshes in ${controller.remainingSeconds.value}s',
                    style: TextStyle(
                      color: _getTimerColor(controller.remainingSeconds.value),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 8),
            Obx(() {
              return LinearProgressIndicator(
                value: controller.remainingSeconds.value / 30,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _getTimerColor(controller.remainingSeconds.value),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  String _formatOTP(String otp) {
    if (otp.length != 6) return otp;
    return '${otp.substring(0, 3)} ${otp.substring(3)}';
  }

  Color _getTimerColor(int seconds) {
    if (seconds > 20) return Colors.green;
    if (seconds > 10) return Colors.orange;
    return Colors.red;
  }

  void _copyToClipboard(BuildContext context, String otp) {
    if (otp.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: otp));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('OTP copied to clipboard'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}