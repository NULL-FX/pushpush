import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushpush/core/widgets/responsive_scaffold.dart';

Widget _host(String location, String label) {
  return MaterialApp(
    theme: ThemeData.dark(),
    home: ResponsiveScaffold(
      location: location,
      child: Center(child: Text(label)),
    ),
  );
}

void main() {
  testWidgets('切页时先卸载旧页面，下一帧才显示新页面', (tester) async {
    await tester.pumpWidget(_host('/home', '旧页面'));
    expect(find.text('旧页面'), findsOneWidget);

    // 换路由：这一帧应当既没有旧页面，也没有新页面。
    await tester.pumpWidget(_host('/garage', '新页面'));
    expect(find.text('旧页面'), findsNothing);
    expect(find.text('新页面'), findsNothing);

    // 下一帧挂载新页面。
    await tester.pump();
    expect(find.text('新页面'), findsOneWidget);
  });
}
