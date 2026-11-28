/// Resident-facing labels. Stored identifiers stay unchanged so existing local
/// requests and activity records remain readable after switching languages.
String arabicDigits(Object value) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return value.toString().replaceAllMapped(
    RegExp('[0-9]'),
    (match) => digits[int.parse(match[0]!)],
  );
}

String serviceLabel(String service) => switch (service) {
  'carAssistance' => 'تصليح العربية',
  'plumbing' => 'سبّاك',
  _ => 'خدمة',
};

String addressLabel(int phase, String building) =>
    '${phase == 2 ? 'المرحلة الثانية' : 'المرحلة الأولى'} · عمارة ${arabicDigits(building)}';

String gateLabel(String? gate) => switch (gate) {
  'Gate 1' => 'بوابة ١',
  'Gate 2' => 'بوابة ٢',
  'Gate 4' => 'بوابة ٤',
  'Maintenance gate' => 'بوابة الصيانة',
  null => 'هنحدد بوابة الدخول بعدين',
  _ => 'هنحدد بوابة الدخول بعدين',
};

String activityLabel(String action) => switch (action) {
  'Resident submitted request' => 'الطلب اتحفظ',
  'Resident cancelled request' => 'الطلب اتلغى',
  _ => 'الطلب اتحدّث',
};

String activityTime(DateTime time) {
  final local = time.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour < 12 ? 'ص' : 'م';
  return arabicDigits(
    '${local.day}/${local.month}/${local.year} · $hour:$minute $period',
  );
}

String savedRequestCount(int count) => switch (count) {
  0 => 'لسه مفيش طلبات محفوظة على الموبايل ده',
  1 => 'عندك طلب محفوظ على الموبايل ده',
  2 => 'عندك طلبين محفوظين على الموبايل ده',
  >= 3 && <= 10 => 'عندك ${arabicDigits(count)} طلبات محفوظة على الموبايل ده',
  _ => 'عندك ${arabicDigits(count)} طلب محفوظ على الموبايل ده',
};
