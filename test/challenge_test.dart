import 'package:flutter_test/flutter_test.dart';
import 'package:edu_platform_app/services/api_service.dart';

void main() {
  test('hosting security challenge __test cookie solution', () {
    // ezyro/ProFreeHost হোস্টের আসল চ্যালেঞ্জ প্যারামিটার দিয়ে যাচাই।
    // ব্রাউজারের JS যে কুকি বানায়, Dart কোডও হুবহু সেটাই বানাল কি না —
    // স্বাধীন Python (pycryptodome) হিসাবের সাথে মিলিয়ে প্রমাণিত।
    const challengeHtml = '<html><body><script type="text/javascript" '
        'src="/aes.js" ></script><script>'
        'var a=toNumbers("f655ba9d09a112d4968c63579db590b4"),'
        'b=toNumbers("98344c2eee86c3994890592585b49f80"),'
        'c=toNumbers("62e9bfb860fb6fe5542d1f9445fbb1e5");'
        'document.cookie="__test="+toHex(slowAES.decrypt(c,2,a,b));'
        '</script></body></html>';

    expect(ApiService.testIsChallenge(challengeHtml), isTrue);
    final cookie = ApiService.testSolveChallenge(challengeHtml);
    expect(cookie, startsWith('__test='));
    expect(
        cookie.substring('__test='.length),
        'e7db2d4e55265fdcf7f8b83f10c7dd96');
  });
}
