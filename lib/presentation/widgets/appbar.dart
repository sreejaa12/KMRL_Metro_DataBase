import 'package:flutter/material.dart';

// 1. Add "implements PreferredSizeWidget"
class AppbarCustom extends StatelessWidget implements PreferredSizeWidget {
  const AppbarCustom({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      title: Row(
        children: [
          Image.asset(
            "assets/images/metrologo.png", // replace with your logo
            height: 30,
          ),
          const SizedBox(width: 8),
          const Text(
            "KMRL Connect",
            style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_none, color: Colors.black),
        ),
      ],
    );
  }

  // 2. Add this getter
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  // kToolbarHeight is the default, standard height of an AppBar
}