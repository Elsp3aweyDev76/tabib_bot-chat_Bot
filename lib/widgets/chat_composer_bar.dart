import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class ChatComposerBar extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final List<String> suggestions;
  final ValueChanged<String> onSendText;
  final VoidCallback onSubmitInput;

  const ChatComposerBar({
    super.key,
    required this.controller,
    required this.hintText,
    required this.suggestions,
    required this.onSendText,
    required this.onSubmitInput,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: suggestions.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => ActionChip(
              label: Text(suggestions[i]),
              onPressed: () => onSendText(suggestions[i]),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  onSubmitted: (_) => onSubmitInput(),
                  decoration: InputDecoration(
                    hintText: hintText,
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: ClinicColors.primaryTeal,
                child: IconButton(
                  onPressed: onSubmitInput,
                  icon: const Icon(
                    Icons.send_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
