import 'package:intl/intl.dart';

class AppConstants {
  // App Info
  static const String appName = 'URJA 2026';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'College Festival Management App';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String eventsCollection = 'events';
  static const String notificationsCollection = 'notifications';
  
  // User Roles
  static const String roleStudent = 'student';
  static const String roleFaculty = 'faculty';
  static const String roleAdmin = 'admin';
  
  // Event Categories
  static const String categorySports = 'sports';
  
  // Notification Types
  static const String notificationEventReminder = 'event_reminder';
  static const String notificationEventUpdate = 'event_update';
  static const String notificationRegistrationConfirm = 'registration_confirm';
  
  // SharedPreferences Keys
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyEventReminders = 'event_reminders';
  static const String keyDarkMode = 'dark_mode';
  static const String keyLanguage = 'language';
  
  // Default Values
  static const int defaultEventCapacity = 100;
  static const int maxEventTitleLength = 100;
  static const int maxEventDescriptionLength = 1000;
  static const int reminderHoursBeforeEvent = 2;
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
  
  // Animation Durations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration splashDuration = Duration(seconds: 3);
  
  // Image Settings
  static const double maxImageSizeMB = 5.0;
  static const int imageQuality = 80;
}

class AppUtils {
  // Date Formatting
  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }
  
  static String formatTime(DateTime time) {
    return DateFormat('hh:mm a').format(time);
  }
  
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy • hh:mm a').format(dateTime);
  }
  
  static String formatDateRange(DateTime start, DateTime end) {
    if (start.day == end.day && start.month == end.month && start.year == end.year) {
      return '${formatDate(start)} • ${formatTime(start)} - ${formatTime(end)}';
    } else {
      return '${formatDateTime(start)} - ${formatDateTime(end)}';
    }
  }
  
  // Validation
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
  
  static bool isValidPassword(String password) {
    return password.length >= AppConstants.minPasswordLength;
  }
  
  static bool isValidName(String name) {
    return name.isNotEmpty && name.length <= AppConstants.maxNameLength;
  }
  
  // String Utils
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
  
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
  
  // Category Utils
  static String getCategoryDisplayName(String category) {
    switch (category) {
      case AppConstants.categorySports:
        return 'Sports';
      default:
        return capitalize(category);
    }
  }
  
  // Time Utils
  static bool isEventUpcoming(DateTime eventDate) {
    return eventDate.isAfter(DateTime.now());
  }
  
  static bool isEventToday(DateTime eventDate) {
    final now = DateTime.now();
    return eventDate.year == now.year &&
           eventDate.month == now.month &&
           eventDate.day == now.day;
  }
  
  static bool isEventLive(DateTime startDate, DateTime endDate) {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }
  
  static String getEventStatus(DateTime startDate, DateTime endDate) {
    final now = DateTime.now();
    
    if (now.isBefore(startDate)) {
      return 'Upcoming';
    } else if (now.isAfter(startDate) && now.isBefore(endDate)) {
      return 'Live';
    } else {
      return 'Completed';
    }
  }
  
  static Duration getTimeUntilEvent(DateTime eventDate) {
    return eventDate.difference(DateTime.now());
  }
  
  static String getTimeUntilEventString(DateTime eventDate) {
    final duration = getTimeUntilEvent(eventDate);
    
    if (duration.isNegative) return 'Event has passed';
    
    if (duration.inDays > 0) {
      return '${duration.inDays} day${duration.inDays == 1 ? '' : 's'} to go';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} hour${duration.inHours == 1 ? '' : 's'} to go';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes} minute${duration.inMinutes == 1 ? '' : 's'} to go';
    } else {
      return 'Starting soon';
    }
  }
}
