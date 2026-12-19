import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_run_tracker_app/main.dart';
import 'package:flutter_run_tracker_app/services/run_service.dart';
import 'package:flutter_run_tracker_app/widgets/run_logo.dart';

import 'fakes/in_memory_run_service.dart';

void main() {
  testWidgets('ทุกเส้นทางการเปลี่ยนหน้าตามแบบ', (tester) async {
    // ขนาดจอเท่ามือถือทั่วไป (360x780)
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // ใช้ข้อมูลในหน่วยความจำแทน Supabase
    RunService.instance = InMemoryRunService();

    Future<void> tapText(String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    Future<void> fillForm(String where, String person, String distance) async {
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), where);
      await tester.enterText(fields.at(1), person);
      await tester.enterText(fields.at(2), distance);
    }

    const addTitle = 'Run Tracker (เพิ่ม)';
    const editTitle = 'Run Tracker (แก้ไข/ลบ)';

    await tester.pumpWidget(const RunTrackerApp());

    // ---------- Splash ----------
    expect(find.text('RUN TRACKER', findRichText: true), findsOneWidget);
    expect(tester.getCenter(find.byType(RunLogo)).dx, closeTo(180, 1));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // ---------- Splash -> หน้ารายการ (ยังไม่มีข้อมูล) ----------
    expect(find.text('วิ่งกันเถอะ'), findsOneWidget);
    expect(tester.getCenter(find.byType(RunLogo)).dx, closeTo(180, 1));
    expect(find.byType(ListTile), findsNothing);
    // ใช้ pushReplacement จึงย้อนกลับไปหน้า Splash ไม่ได้
    expect(find.byType(BackButton), findsNothing);

    // ---------- รายการ(ว่าง) -> เพิ่ม -> ปุ่มย้อนกลับ (ไม่บันทึก) ----------
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text(addTitle), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('วิ่งกันเถอะ'), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);

    // ---------- หน้าเพิ่ม: คำอธิบายในช่องซ่อนเมื่อคลิก ----------
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    const whereHint = 'เช่น สวนลุมพินี, สนามกีฬากลางจังหวัด';
    const personHint = 'เช่น เพื่อน, ครอบครัว, คนเดียว';
    expect(find.text(whereHint), findsOneWidget);
    await tester.tap(find.byType(TextFormField).at(0));
    await tester.pump();
    expect(find.text(whereHint), findsNothing); // ช่องที่คลิกซ่อนคำอธิบาย
    expect(find.text(personHint), findsOneWidget); // ช่องอื่นยังแสดง
    await tester.tap(find.byType(TextFormField).at(1));
    await tester.pump();
    expect(find.text(whereHint), findsOneWidget); // ออกจากช่องแล้วกลับมาแสดง
    expect(find.text(personHint), findsNothing);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    // ---------- หน้าเพิ่ม: validate และปุ่มยกเลิกล้างข้อมูล ----------
    await tapText('บันทึกการวิ่ง');
    expect(find.text('กรุณาป้อนสถานที่วิ่ง'), findsOneWidget);
    expect(find.text('กรุณาป้อนระยะทาง'), findsOneWidget);

    await fillForm('สวนลุมพินี', 'เพื่อน', 'abc');
    await tapText('บันทึกการวิ่ง');
    expect(find.text('ระยะทางต้องเป็นตัวเลข'), findsOneWidget);

    await tapText('ยกเลิก');
    expect(find.text(addTitle), findsOneWidget); // ยังอยู่หน้าเดิม
    expect(find.text('สวนลุมพินี'), findsNothing); // ข้อมูลถูกล้าง
    expect(find.text('ระยะทางต้องเป็นตัวเลข'), findsNothing);

    // ---------- หน้าเพิ่ม -> บันทึก -> กลับหน้ารายการ (มีข้อมูล) ----------
    await fillForm('สวนลุมพินี', 'เพื่อน', '5.2');
    await tapText('บันทึกการวิ่ง');
    expect(find.text('วิ่งที่: สวนลุมพินี'), findsOneWidget);

    // ---------- รายการ(มีข้อมูล) -> เพิ่ม อีกรายการ ----------
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await fillForm('บางแสน', 'ครอบครัว', '3');
    await tapText('บันทึกการวิ่ง');
    expect(find.byType(ListTile), findsNWidgets(2));

    // ---------- รายการ -> แก้ไข/ลบ -> ย้อนกลับ (ไม่แก้) ----------
    await tapText('วิ่งที่: สวนลุมพินี');
    expect(find.text(editTitle), findsOneWidget);
    // ข้อมูลเดิมถูกเติมในฟอร์ม และไม่มีรูปจึงแสดงโลโก้
    expect(find.text('สวนลุมพินี'), findsOneWidget);
    expect(find.text('5.2'), findsOneWidget);
    expect(find.byType(RunLogo), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('วิ่งที่: สวนลุมพินี'), findsOneWidget);

    // ---------- แก้ไข -> บันทึกแก้ไข -> กลับหน้ารายการ ----------
    await tapText('วิ่งที่: สวนลุมพินี');
    await tester.enterText(find.byType(TextFormField).at(0), 'สวนเบญจกิติ');
    await tapText('บันทึกแก้ไข');
    expect(find.text('วิ่งที่: สวนเบญจกิติ'), findsOneWidget);
    expect(find.text('วิ่งที่: สวนลุมพินี'), findsNothing);

    // ---------- แก้ไข -> ลบ -> กดยกเลิกในกล่องยืนยัน (ไม่ลบ) ----------
    await tapText('วิ่งที่: สวนเบญจกิติ');
    await tapText('ลบข้อมูล');
    await tester.tap(find.widgetWithText(TextButton, 'ยกเลิก'));
    await tester.pumpAndSettle();
    expect(find.text(editTitle), findsOneWidget);

    // ---------- แก้ไข -> ลบ -> ยืนยัน -> กลับหน้ารายการ ----------
    await tapText('ลบข้อมูล');
    await tester.tap(find.widgetWithText(TextButton, 'ลบ'));
    await tester.pumpAndSettle();
    expect(find.text('วิ่งกันเถอะ'), findsOneWidget);
    expect(find.text('วิ่งที่: สวนเบญจกิติ'), findsNothing);
    expect(find.byType(ListTile), findsOneWidget);

    // ---------- ดึงลงเพื่อโหลดใหม่ ----------
    await tester.fling(find.text('วิ่งกันเถอะ'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(find.text('วิ่งที่: บางแสน'), findsOneWidget);
  });
}
