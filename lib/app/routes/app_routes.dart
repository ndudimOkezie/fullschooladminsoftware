class AppRoutes {
  // ==================== WEBSITE ROUTES ====================
  static const WEBSITE_HOME = '/';
  static const WEBSITE_ABOUT = '/about';
  static const WEBSITE_GALLERY = '/gallery';
  static const WEBSITE_NEWS = '/news';
  static const WEBSITE_EVENTS = '/events';
  static const WEBSITE_CONTACT = '/contact';
  static const WEBSITE_ADMISSIONS = '/admissions';
  static const WEBSITE_PRINCIPALS_MESSAGE = '/principals-message';

  // ==================== AUTH ROUTES ====================
  static const ADMIN_LOGIN = '/admin/login';
  static const PARENT_LOGIN = '/parent/login';
  static const STAFF_LOGIN = '/staff/login';

  // ==================== DASHBOARD ROUTES ====================
  static const ADMIN_DASHBOARD = '/admin/dashboard';
  static const PARENT_DASHBOARD = '/parent/dashboard';
  static const STAFF_DASHBOARD = '/staff/dashboard';

  // ==================== INVENTORY ROUTES ====================
  static const INVENTORY_DASHBOARD = '/admin/inventory';
  static const INVENTORY_ADD = '/admin/inventory/add';
  static const INVENTORY_EDIT = '/admin/inventory/edit';
  static const INVENTORY_DETAILS = '/admin/inventory/details';
  static const INVENTORY_STOCK = '/admin/inventory/stock';
  static const INVENTORY_EXPENSES = '/admin/inventory/expenses';
  static const INVENTORY_ADD_EXPENSE = '/admin/inventory/expenses/add';
  static const INVENTORY_CATEGORIES = '/admin/inventory/categories';

  // ==================== PAYROLL ROUTES ====================
  static const PAYROLL_DASHBOARD = '/admin/payroll';
  static const PAYROLL_STAFF_LIST = '/admin/payroll/staff';
  static const PAYROLL_ADD_STAFF = '/admin/payroll/staff/add';
  static const PAYROLL_EDIT_STAFF = '/admin/payroll/staff/edit';
  static const PAYROLL_STAFF_DETAILS = '/admin/payroll/staff/details';
  static const PAYROLL_GENERATE = '/admin/payroll/generate';
  static const PAYROLL_SALARY_STRUCTURE = '/admin/payroll/salary';
  static const PAYROLL_PAYMENT_HISTORY = '/admin/payroll/payments';
  static const PAYROLL_REPORTS = '/admin/payroll/reports';

  // ==================== FEES ROUTES ====================
  static const FEES_DASHBOARD = '/admin/fees';
  static const FEES_PAYMENT = '/admin/fees/payment';
  static const FEES_HISTORY = '/admin/fees/history';
  static const FEES_DEBT_TRACKING = '/admin/fees/debt';
  static const FEES_STRUCTURE = '/admin/fees/structure';
  static const FEES_GENERATE = '/admin/fees/generate';
  static const FEES_STUDENT_DETAILS = '/admin/fees/student';
  static const FEES_REPORTS = '/admin/fees/reports';

  // ==================== CALENDAR ROUTES ====================
  static const CALENDAR = '/calendar';
  static const CALENDAR_ADD_EVENT = '/calendar/add';
  static const CALENDAR_EDIT_EVENT = '/calendar/edit';

  // ==================== SETTINGS ROUTES ====================
  static const SETTINGS = '/settings';
  static const SETTINGS_PROFILE = '/settings/profile';
  static const SETTINGS_SECURITY = '/settings/security';
  static const SETTINGS_NOTIFICATIONS = '/settings/notifications';


  // ==================== REPORTS & ANALYTICS ====================
  static const REPORTS = '/admin/reports';
  static const ANALYTICS = '/admin/analytics';
}