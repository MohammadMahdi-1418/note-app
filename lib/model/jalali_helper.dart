// فایل: utils/jalali_helper.dart

import 'package:persian_datetime_picker/persian_datetime_picker.dart';

class JalaliHelper {
  static const List<String> persianMonths = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  /// از این به بعد برای ذخیره در دیتابیس از این متد استفاده کن
  /// خروجی مثال: 1404/09/08 14:30
  /// این فرمت کاملاً sortable است (حتی با زمان)
  static String toStorage(DateTime dateTime) {
    final jalali = Jalali.fromDateTime(dateTime);
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');

    return '${jalali.year}/${jalali.month.toString().padLeft(2, '0')}/${jalali.day.toString().padLeft(2, '0')} $hour:$minute';
  }

  /// این متد هم داده‌های قدیمی (1404 / 9 / 8) و هم جدید (1404/09/08 14:30) رو درست نمایش می‌ده
  /// خروجی مثال قدیمی: ۸ آذر ۱۴۰۴
  /// خروجی مثال جدید:   ۸ آذر ۱۴۰۴ ۱۴:۳۰
  static String toPretty(String storedJalaliString) {
    try {
      // پاک کردن همه فاصله‌ها و تبدیل اسلش‌های مختلف به یک فرمت
      String cleaned = storedJalaliString
          .replaceAll(' ', '')
          .replaceAll('/', '-');

      List<String> parts = cleaned.split('-');
      if (parts.length < 3) throw Exception('Invalid format');

      int year = int.parse(parts[0]);
      int month = int.parse(parts[1]);
      int day = int.parse(parts[2]);

      // اگر زمان هم ذخیره شده بود (جدیدها)
      String? time;
      if (storedJalaliString.contains(':')) {
        // زمان رو از رشته اصلی استخراج کن (حتی اگر فاصله داشته باشه)
        final timePart = storedJalaliString.trim().split(' ').last;
        if (timePart.contains(':'))
          time = timePart.substring(0, 5); // فقط HH:MM
      }

      final monthName = persianMonths[month - 1];

      return time != null
          ? '$day $monthName $year $time'
          : '$day $monthName $year';
    } catch (e) {
      // اگر به هر دلیلی نشد پارس کنه، همون رشته خام رو برگردون
      return storedJalaliString;
    }
  }
}
