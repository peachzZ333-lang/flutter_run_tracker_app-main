# Run Tracker (flutter_run_tracker_app)

แอปบันทึกข้อมูลการวิ่ง พัฒนาด้วย Flutter และใช้ Supabase เป็น Backend

- **Database:** ตาราง `run_tb` (เพิ่ม / ดู / แก้ไข / ลบ ข้อมูลการวิ่ง)
- **Storage:** bucket `run_bk` (อัปโหลด / ลบ รูปภาพการวิ่ง)

## หน้าจอ

| ไฟล์ | หน้าที่ |
|---|---|
| `lib/views/splash_screen_ui.dart` | หน้าแรก แสดงโลโก้ แล้วไปหน้ารายการ |
| `lib/views/show_all_run_ui.dart` | แสดงข้อมูลการวิ่งทั้งหมดจาก Supabase |
| `lib/views/add_run_ui.dart` | เพิ่มข้อมูลการวิ่ง พร้อมถ่าย/เลือกรูป |
| `lib/views/update_delete_run_ui.dart` | แก้ไข / ลบ ข้อมูลการวิ่ง |

## การตั้งค่าก่อนรัน

URL และ Key ของ Supabase ไม่ได้อยู่ในโค้ด (ไฟล์ `env.json` ไม่ขึ้น GitHub)

1. คัดลอก `env.example.json` เป็น `env.json`
2. ใส่ค่าจาก Supabase Dashboard > ปุ่ม **Connect** > Flutter
   - `SUPABASE_URL`: Project URL
   - `SUPABASE_PUBLISHABLE_KEY`: Publishable key (`sb_publishable_...`)
   - ห้ามใช้ secret key หรือ service_role key

## วิธีรัน

```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

- **VS Code:** กด F5 (ตั้งค่าไว้ใน `.vscode/launch.json` แล้ว)
- **Android Studio:** ใส่ `--dart-define-from-file=env.json` ในช่อง
  *Run > Edit Configurations > Additional run args*

## ทดสอบ

```bash
flutter test
```
