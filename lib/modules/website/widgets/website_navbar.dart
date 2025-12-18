import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';

class WebsiteNavbar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo/Brand
          Row(
            children: [
              Icon(Icons.school, size: 40, color: Colors.blue),
              SizedBox(width: 10),
              Text(
                'School MS',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ],
          ),

          // Navigation Items
          Row(
            children: [
              _buildNavItem('Home', () => Get.toNamed(AppRoutes.WEBSITE_HOME)),
              _buildNavItem('About', () => Get.toNamed(AppRoutes.WEBSITE_ABOUT)),
              _buildNavItem('Gallery', () => Get.toNamed(AppRoutes.WEBSITE_GALLERY)),
              _buildNavItem('News', () => Get.toNamed(AppRoutes.WEBSITE_NEWS)),
              _buildNavItem('Events', () => Get.toNamed(AppRoutes.WEBSITE_EVENTS)),
              _buildNavItem('Contact', () => Get.toNamed(AppRoutes.WEBSITE_CONTACT)),

              // Admin Dropdown
              _buildDropdownMenu(
                'Admin',
                [
                  _DropdownItem('Login as Admin', AppRoutes.ADMIN_LOGIN),
                ],
              ),

              // Parent Dropdown
              _buildDropdownMenu(
                'Parent',
                [
                  _DropdownItem('Login as Parent', AppRoutes.PARENT_LOGIN),
                ],
              ),

              // Staff Dropdown
              _buildDropdownMenu(
                'Staff',
                [
                  _DropdownItem('Login as Staff', AppRoutes.STAFF_LOGIN),
                ],
              ),

              // Result Dropdown (placeholder)
              _buildDropdownMenu(
                'Result',
                [
                  _DropdownItem('Check Result', '/result'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(String title, VoidCallback onTap) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: InkWell(
        onTap: onTap,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownMenu(String title, List<_DropdownItem> items) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: PopupMenuButton<String>(
        child: Row(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            Icon(Icons.arrow_drop_down, color: Colors.black87),
          ],
        ),
        itemBuilder: (context) => items.map((item) {
          return PopupMenuItem<String>(
            value: item.route,
            child: Text(item.title),
            onTap: () {
              Future.delayed(Duration.zero, () => Get.toNamed(item.route));
            },
          );
        }).toList(),
      ),
    );
  }
}

class _DropdownItem {
  final String title;
  final String route;

  _DropdownItem(this.title, this.route);
}