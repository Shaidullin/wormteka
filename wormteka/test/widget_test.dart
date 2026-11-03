import 'package:flutter_test/flutter_test.dart';
import 'package:wormteka/main.dart'; // Убедитесь, что имя пакета совпадает (если проект назывался иначе, поменяйте wormteka)

void main() {
  testWidgets('App starts without crashing', (WidgetTester tester) async {
    // Запускаем наше приложение
    await tester.pumpWidget(const WormtekaApp());

    // Даем время на загрузку (проверка shared_preferences)
    await tester.pumpAndSettle();

    // Проверяем, что приложение успешно запустилось
    expect(find.byType(WormtekaApp), findsOneWidget);
  });
}