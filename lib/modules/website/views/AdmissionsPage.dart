import 'package:flutter/material.dart';
import 'package:school_management_system/modules/website/widgets/website_navbar.dart';

class AdmissionsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          WebsiteNavbar(),
          Expanded(
            child: Center(
              child: Text('Admissions Page - Coming Soon',
                  style: TextStyle(fontSize: 24)),
            ),
          ),
        ],
      ),
    );
  }
}