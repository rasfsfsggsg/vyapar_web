import 'package:flutter/material.dart';

class SettingTile extends StatelessWidget {
  final String title;
  final bool value;
  final bool showSwitch;
  final VoidCallback? onTap;

  const SettingTile({
    required this.title,
    this.value = false,
    this.showSwitch = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      trailing: showSwitch
          ? Switch(
        value: value,
        onChanged: (val) {},
      )
          : Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}