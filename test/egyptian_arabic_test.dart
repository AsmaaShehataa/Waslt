import 'package:flutter_test/flutter_test.dart';
import 'package:waslt/core/egyptian_arabic.dart';

void main() {
  test(
    'stored legacy identifiers are shown in Arabic without changing data',
    () {
      expect(serviceLabel('carAssistance'), 'تصليح العربية');
      expect(serviceLabel('plumbing'), 'سبّاك');
      expect(gateLabel('Gate 4'), 'بوابة ٤');
      expect(gateLabel('Maintenance gate'), 'بوابة الصيانة');
      expect(addressLabel(1, '70'), 'المرحلة الأولى · عمارة ٧٠');
      expect(activityLabel('Resident submitted request'), 'الطلب اتحفظ');
      expect(activityLabel('Resident cancelled request'), 'الطلب اتلغى');
    },
  );

  test('dates use local time, Arabic digits and a 12-hour clock', () {
    expect(activityTime(DateTime(2026, 11, 28, 0, 5)), '٢٨/١١/٢٠٢٦ · ١٢:٠٥ ص');
    expect(activityTime(DateTime(2026, 11, 28, 13, 9)), '٢٨/١١/٢٠٢٦ · ١:٠٩ م');
    expect(arabicDigits('237 / ٢٣٧'), '٢٣٧ / ٢٣٧');
  });

  test('request counts use natural Egyptian Arabic', () {
    expect(savedRequestCount(0), 'لسه مفيش طلبات محفوظة على الموبايل ده');
    expect(savedRequestCount(1), 'عندك طلب محفوظ على الموبايل ده');
    expect(savedRequestCount(2), 'عندك طلبين محفوظين على الموبايل ده');
    expect(savedRequestCount(3), 'عندك ٣ طلبات محفوظة على الموبايل ده');
    expect(savedRequestCount(11), 'عندك ١١ طلب محفوظ على الموبايل ده');
  });
}
