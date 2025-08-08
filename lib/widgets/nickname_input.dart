import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';

class NicknameInput extends StatefulWidget {
  const NicknameInput({Key? key}) : super(key: key);

  @override
  State<NicknameInput> createState() => _NicknameInputState();
}

class _NicknameInputState extends State<NicknameInput> {
  late TextEditingController _controller;
  final controller = Get.find<AppController>();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: controller.nickname.value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trainer Nickname',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Enter your nickname',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.check),
                  onPressed: _updateNickname,
                ),
              ),
              onSubmitted: (_) => _updateNickname(),
              maxLength: 20,
            ),
            const SizedBox(height: 8),
            Obx(() => Text(
              'Current: ${controller.nickname.value}',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            )),
          ],
        ),
      ),
    );
  }

  void _updateNickname() {
    final newNickname = _controller.text.trim();
    if (newNickname.isNotEmpty && newNickname != controller.nickname.value) {
      controller.updateNickname(newNickname);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Nickname updated to: $newNickname'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}