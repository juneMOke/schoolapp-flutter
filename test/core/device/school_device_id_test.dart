import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/device/device_identity_service.dart';

/// L'id de tablette vu du serveur : un par (installation, école, génération).
void main() {
  const install = '3f8c2a1e-6b7d-4e2f-9a10-0c1d2e3f4a5b';

  test('stable : même installation, même école, même génération', () {
    expect(
      DeviceIdentityService.schoolDeviceId(install, 'school-a'),
      DeviceIdentityService.schoolDeviceId(install, 'school-a'),
    );
  });

  test('une école de plus : un autre id (clé globale côté serveur)', () {
    expect(
      DeviceIdentityService.schoolDeviceId(install, 'school-a'),
      isNot(DeviceIdentityService.schoolDeviceId(install, 'school-b')),
    );
  });

  test('réenrôlement : la génération suivante donne un nouvel id', () {
    expect(
      DeviceIdentityService.schoolDeviceId(install, 'school-a', generation: 1),
      isNot(DeviceIdentityService.schoolDeviceId(install, 'school-a')),
    );
  });

  test('un uuid, pas l id d installation', () {
    final id = DeviceIdentityService.schoolDeviceId(install, 'school-a');
    expect(id, isNot(install));
    expect(
      RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-5[0-9a-f]{3}-').hasMatch(id),
      isTrue,
    );
  });
}
