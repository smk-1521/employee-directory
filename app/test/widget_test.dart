import 'package:employee_directory/core/theme.dart';
import 'package:employee_directory/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  BoxDecoration cardDecorationFor(WidgetTester tester, String name) {
    final card = find.ancestor(
      of: find.text(name),
      matching: find.byWidgetPredicate(
        (w) => w is Container && w.decoration is BoxDecoration && w.padding == const EdgeInsets.all(14),
      ),
    );
    return tester.widget<Container>(card.first).decoration! as BoxDecoration;
  }

  testWidgets('only highlighted employees are green with a 5+ yrs badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      EmployeeDirectoryApp(repository: FakeEmployeeRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('Karthik Reddy'), findsOneWidget);
    expect(find.text('Vikram Singh'), findsOneWidget);

    // Exactly one badge, for the one highlighted employee.
    expect(find.text('5+ yrs'), findsOneWidget);

    expect(cardDecorationFor(tester, 'Aarav Sharma').color, AppColors.highlightFill);
    expect(cardDecorationFor(tester, 'Karthik Reddy').color, isNot(AppColors.highlightFill));
    expect(cardDecorationFor(tester, 'Vikram Singh').color, isNot(AppColors.highlightFill));
  });

  testWidgets('the 5+ years chip filters the list', (tester) async {
    await tester.pumpWidget(
      EmployeeDirectoryApp(repository: FakeEmployeeRepository()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, '5+ years'));
    await tester.pumpAndSettle();

    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('Karthik Reddy'), findsNothing);
  });

  testWidgets('error state has a working Retry', (tester) async {
    final repository = FakeEmployeeRepository()..fail = true;
    await tester.pumpWidget(EmployeeDirectoryApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('Could not load employees'), findsOneWidget);

    repository.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Aarav Sharma'), findsOneWidget);
  });
}
