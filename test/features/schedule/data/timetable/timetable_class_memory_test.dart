import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_class_memory.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('la dernière classe se retient école par école', () async {
    FlutterSecureStorage.setMockInitialValues({});
    String? school = 'a';
    final memory = TimetableClassMemory(
      const FlutterSecureStorage(),
      schoolId: () => school,
    );
    await memory.write('7a');
    school = 'b';
    expect(await memory.read(), isNull);
    await memory.write('3b');
    school = 'a';
    expect(await memory.read(), '7a');
    school = null;
    await memory.write('perdue');
    expect(await memory.read(), isNull);
    school = 'b';
    expect(await memory.read(), '3b');
  });
}
