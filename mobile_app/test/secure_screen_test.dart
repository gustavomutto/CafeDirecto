// H-08 (M9): las pantallas sensibles activan FLAG_SECURE y lo quitan al cerrarse.
import 'package:cafedirecto/core/security/secure_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <Object?>[];

  setUp(() {
    calls.clear();
    SecureScreen.resetForTest();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(SecureScreen.channel, (call) async {
      calls.add('${call.method}:${call.arguments}');
      return null;
    });
  });

  testWidgets('una pantalla sensible activa la protección y la quita al cerrarse', (tester) async {
    await tester.pumpWidget(const SecureArea(child: SizedBox()));
    expect(SecureScreen.active, isTrue);
    expect(calls, ['setSecure:true']);

    await tester.pumpWidget(const SizedBox());
    expect(SecureScreen.active, isFalse);
    expect(calls, ['setSecure:true', 'setSecure:false']);
  });

  testWidgets('con dos pantallas abiertas, la protección sigue hasta cerrar la última', (tester) async {
    await tester.pumpWidget(const SecureArea(child: SecureArea(child: SizedBox())));
    expect(calls, ['setSecure:true']);

    await tester.pumpWidget(const SecureArea(child: SizedBox()));
    expect(SecureScreen.active, isTrue);
    expect(calls, ['setSecure:true']);

    await tester.pumpWidget(const SizedBox());
    expect(calls, ['setSecure:true', 'setSecure:false']);
  });

  test('un diálogo protegido quita la protección aunque falle', () async {
    await expectLater(SecureScreen.during<void>(() async => throw StateError('x')), throwsStateError);
    expect(SecureScreen.active, isFalse);
    expect(calls, ['setSecure:true', 'setSecure:false']);
  });
}
