import 'package:get/get.dart';
import 'package:school_management_system/modules/admin/views/admin_dashboard.dart';
import 'package:school_management_system/modules/auth/views/admin_login_page.dart';
import 'package:school_management_system/modules/auth/views/parent_login_page.dart';
import 'package:school_management_system/modules/auth/views/staff_login_page.dart';
import 'package:school_management_system/modules/calendar/views/calendar_page.dart';
import 'package:school_management_system/modules/fees/views/PaymentHistory.dart';
import 'package:school_management_system/modules/fees/views/PaymentPage.dart';
import 'package:school_management_system/modules/fees/views/fees_dashboard.dart';
import 'package:school_management_system/modules/inventory/views/add_item_page.dart';
import 'package:school_management_system/modules/inventory/views/expenses_page.dart';
import 'package:school_management_system/modules/inventory/views/inventory_dashboard.dart';
import 'package:school_management_system/modules/inventory/views/stock_levels_page.dart';
import 'package:school_management_system/modules/parent/views/ParentDashboard.dart';
import 'package:school_management_system/modules/payroll/views/GeneratePayrollPage.dart';
import 'package:school_management_system/modules/payroll/views/payroll_dashboard.dart';
import 'package:school_management_system/modules/settings/views/SettingsPage.dart';
import 'package:school_management_system/modules/staff/views/StaffDashboard.dart';
import 'package:school_management_system/modules/staff/views/StaffListPage.dart';
import 'package:school_management_system/modules/website/views/AdmissionsPage.dart';
import 'package:school_management_system/modules/website/views/ContactPage.dart';
import 'package:school_management_system/modules/website/views/EventsPage.dart';
import 'package:school_management_system/modules/website/views/NewsPage.dart';
import 'package:school_management_system/modules/website/views/about_page.dart';
import 'package:school_management_system/modules/website/views/gallery_page.dart';
import 'package:school_management_system/modules/website/views/website_home_page.dart';
import 'app_routes.dart';


class AppPages {
  static final routes = [
    // ==================== WEBSITE ROUTES ====================
    GetPage(
      name: AppRoutes.WEBSITE_HOME,
      page: () => WebsiteHomePage(),
    ),
    GetPage(
      name: AppRoutes.WEBSITE_ABOUT,
      page: () => AboutPage(),
    ),
    GetPage(
      name: AppRoutes.WEBSITE_GALLERY,
      page: () => GalleryPage(),
    ),
    GetPage(
      name: AppRoutes.WEBSITE_NEWS,
      page: () => NewsPage(),
    ),
    GetPage(
      name: AppRoutes.WEBSITE_EVENTS,
      page: () => EventsPage(),
    ),
    GetPage(
      name: AppRoutes.WEBSITE_CONTACT,
      page: () => ContactPage(),
    ),
    GetPage(
      name: AppRoutes.WEBSITE_ADMISSIONS,
      page: () => AdmissionsPage(),
    ),

    // ==================== AUTH ROUTES ====================
    GetPage(
      name: AppRoutes.ADMIN_LOGIN,
      page: () => AdminLoginPage(),
    ),
    GetPage(
      name: AppRoutes.PARENT_LOGIN,
      page: () => ParentLoginPage(),
    ),
    GetPage(
      name: AppRoutes.STAFF_LOGIN,
      page: () => StaffLoginPage(),
    ),

    // ==================== DASHBOARD ROUTES ====================
    GetPage(
      name: AppRoutes.ADMIN_DASHBOARD,
      page: () => AdminDashboard(),
    ),
    GetPage(
      name: AppRoutes.PARENT_DASHBOARD,
      page: () => ParentDashboard(),
    ),
    GetPage(
      name: AppRoutes.STAFF_DASHBOARD,
      page: () => StaffDashboard(),
    ),

    // ==================== INVENTORY ROUTES ====================
    GetPage(
      name: AppRoutes.INVENTORY_DASHBOARD,
      page: () => InventoryDashboard(),
    ),
    GetPage(
      name: AppRoutes.INVENTORY_ADD,
      page: () => AddItemPage(),
    ),
    GetPage(
      name: AppRoutes.INVENTORY_STOCK,
      page: () => StockPage(),
    ),
    GetPage(
      name: AppRoutes.INVENTORY_EXPENSES,
      page: () => ExpensesPage(),
    ),

    // ==================== PAYROLL ROUTES ====================
    GetPage(
      name: AppRoutes.PAYROLL_DASHBOARD,
      page: () => PayrollDashboard(),
    ),
    GetPage(
      name: AppRoutes.PAYROLL_STAFF_LIST,
      page: () => StaffListPage(),
    ),
    GetPage(
      name: AppRoutes.PAYROLL_GENERATE,
      page: () => GeneratePayrollPage(),
    ),

    // ==================== FEES ROUTES ====================
    GetPage(
      name: AppRoutes.FEES_DASHBOARD,
      page: () => FeesDashboard(),
    ),
    GetPage(
      name: AppRoutes.FEES_PAYMENT,
      page: () => PaymentPage(),
    ),
    GetPage(
      name: AppRoutes.FEES_HISTORY,
      page: () => PaymentHistoryPage(),
    ),

    // ==================== CALENDAR ROUTES ====================
    GetPage(
      name: AppRoutes.CALENDAR,
      page: () => CalendarPage(),
    ),

    // ==================== SETTINGS ROUTES ====================
    GetPage(
      name: AppRoutes.SETTINGS,
      page: () => SettingsPage(),
    ),

  ];
}