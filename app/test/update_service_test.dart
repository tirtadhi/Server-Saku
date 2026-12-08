import 'package:flutter_test/flutter_test.dart';
import 'package:serversaku/services/update_service.dart';

void main() {
  group('UpdateService.isNewer', () {
    setUp(() {
      UpdateService.currentVersion = '1.9.0';
    });

    test('menganggap rilis dengan versi lebih tinggi sebagai baru', () {
      expect(UpdateService.isNewer('v1.9.1'), isTrue);
      expect(UpdateService.isNewer('v1.10.0'), isTrue);
      expect(UpdateService.isNewer('v2.0.0'), isTrue);
    });

    test('menolak versi yang sama atau lebih lama', () {
      expect(UpdateService.isNewer('v1.9.0'), isFalse);
      expect(UpdateService.isNewer('1.9.0+30'), isFalse);
      expect(UpdateService.isNewer('v1.8.4'), isFalse);
      expect(UpdateService.isNewer('v0.9.9'), isFalse);
    });

    test('aman untuk tag dengan kurang dari tiga komponen versi', () {
      expect(UpdateService.isNewer('v2'), isTrue);
      expect(UpdateService.isNewer('v2.0'), isTrue);
      expect(UpdateService.isNewer('v1'), isFalse);
      expect(UpdateService.isNewer('v1.9'), isFalse);
      expect(UpdateService.isNewer(''), isFalse);
    });

    test('menangani awalan v huruf besar dan spasi', () {
      expect(UpdateService.isNewer(' V1.10.0 '), isTrue);
      expect(UpdateService.isNewer('V1.8.0'), isFalse);
    });
  });
}
