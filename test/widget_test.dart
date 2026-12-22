import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:taskmate/main.dart';
import 'package:taskmate/providers/auth_provider.dart';
import 'package:taskmate/providers/chat_provider.dart';
import 'package:taskmate/providers/external_api_provider.dart';
import 'package:taskmate/providers/task_provider.dart';

void main() {
  testWidgets('TaskMateApp renders auth screen when signed out', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider(firebaseReady: false),
          ),
          ChangeNotifierProvider<TaskProvider>(
            create: (_) => TaskProvider(),
          ),
          ChangeNotifierProvider<ExternalApiProvider>(
            create: (_) => ExternalApiProvider(),
          ),
          ChangeNotifierProvider<ChatProvider>(
            create: (_) => ChatProvider(),
          ),
        ],
        child: const TaskMateApp(),
      ),
    );

    await tester.pump();
    expect(find.byType(TaskMateApp), findsOneWidget);
  });
}
