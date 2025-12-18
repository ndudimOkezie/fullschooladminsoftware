import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widgets/website_navbar.dart';

class AboutPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          WebsiteNavbar(),
          Expanded(
            child: Center(
              child: Text('About Us Page - Coming Soon',
                  style: TextStyle(fontSize: 24)),
            ),
          ),
        ],
      ),
    );
  }
}