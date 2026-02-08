# Flutter Map Location App

แอปแสดงแผนที่และตำแหน่งผู้ใช้สำหรับ Android/iOS พัฒนาด้วย Flutter

## Features

- แสดงตำแหน่งผู้ใช้บนแผนที่
- แสดงวงกลมความแม่นยำ (Accuracy Circle) รอบตำแหน่ง
- เปลี่ยน Map Layer ได้ 4 แบบ

## Screenshots

| 1 | 2 | 3 |
|----------|-----------------|-----------|
| ![map](assets/Screenshot%202569-02-09%20at%2003.09.36.png) | ![layers](assets/Screenshot%202569-02-09%20at%2003.09.52.png) | ![dark](assets/Screenshot%202569-02-09%20at%2003.10.03.png) |

| 4 |
|-----------------|
| ![accuracy](assets/Screenshot%202569-02-09%20at%2003.11.42.png) |

## Map Layers

| Layer | ลักษณะ |
|-------|--------|
| CartoDB Voyager | แผนที่สีสันสดใส |
| CartoDB Positron | แผนที่โทนสว่าง |
| CartoDB Dark | แผนที่โทนมืด |

## Getting Started

```bash
# ติดตั้ง dependencies
flutter pub get

# รันแอป
flutter run
```

## Dependencies

- `flutter_map` - แสดงแผนที่
- `geolocator` - เข้าถึงตำแหน่ง GPS
- `latlong2` - จัดการพิกัด

## Notes

- ต้องเปิด Location Permission ก่อนใช้งาน
- iOS Simulator อาจไม่รองรับ GPS ต้องทดสอบบนอุปกรณ์จริง

## License

MIT
