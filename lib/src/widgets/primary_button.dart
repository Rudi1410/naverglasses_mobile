import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback onPressed;
  const PrimaryButton({super.key, required this.text, required this.onPressed, this.icon});
  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      icon: Icon(icon ?? Icons.play_arrow_rounded),
      label: Text(text),
      onPressed: onPressed,
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), shape: const StadiumBorder()),
    );
  }
}
