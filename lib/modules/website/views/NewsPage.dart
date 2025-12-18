import 'package:school_management_system/modules/website/widgets/website_navbar.dart';
import 'package:flutter/material.dart';

class NewsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          WebsiteNavbar(),
          Expanded(
            child: Center(
              child: Text('News Page - Coming Soon',
                  style: TextStyle(fontSize: 24)),
            ),
          ),
        ],
      ),
    );
  }
}
