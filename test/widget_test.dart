import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_proffesionaltask/main.dart';
import 'package:flutter_application_proffesionaltask/services/auth_service.dart';
import 'package:flutter_application_proffesionaltask/services/task_service.dart';

void main() {
  testWidgets('shows the professional task manager welcome screen', (tester) async {
    await tester.pumpWidget(const ProfessionalTaskApp());

    expect(find.text('Professional Task Manager'), findsOneWidget);
    expect(find.text('Sign in to manage your work and personal tasks'), findsOneWidget);
  });

  testWidgets('accepts injected services for the app shell', (tester) async {
    await tester.pumpWidget(
      ProfessionalTaskApp(
        authService: DemoAuthService(),
        taskService: DemoTaskService(),
      ),
    );

    expect(find.text('Professional Task Manager'), findsOneWidget);
  });
}
