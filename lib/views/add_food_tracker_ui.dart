import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/models/food.dart';
import 'package:flutter_food_tracker_app/services/supabase_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

class AddFoodTrackerUi extends StatefulWidget {
  const AddFoodTrackerUi({super.key});

  @override
  State<AddFoodTrackerUi> createState() => _AddFoodTrackerUiState();
}

class _AddFoodTrackerUiState extends State<AddFoodTrackerUi> {
  // ส่วนของตัวแปรและ method สำหรับจัดการรูปภาพที่เลือกจากกล้องและคลังภาพ
  // ตัวแปรเก็บไฟล์รูปภาพที่เลือกจากกล้องหรือ Gallery
  Uint8List? imageBytes;
  XFile? xFile;

  //สร้าง method สำหรับเปิดกล้องเพื่อถ่ายรูป
  Future<void> openCameraAndTakePicture() async {
    //เปิดกล้องเพื่อถ่ายรูปและกำหนดคุณภาพของรูปภาพเป็น 80%
    final pickImage = await ImagePicker()
        .pickImage(source: ImageSource.camera, imageQuality: 80);

    //เอารูปที่ถ่ายไปกำหนดให้กับตัวแปรด้านบน แต่ต้องตรวจสอบก่อนว่าเขาถ่ายไหม
    if (pickImage != null) {
      final bytes = await pickImage.readAsBytes();
      setState(() {
        imageBytes = bytes;
        xFile = pickImage;
      });
    }
  }

  //สร้าง method สำหรับเปิดคลังภาพเพื่อเลือกรูปภาพ
  Future<void> openGalleryAndSelectPicture() async {
    final pickImage = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 80);

    //ตรวจสอบว่าผู้ใช้ได้เลือกภาพหรือไม่
    if (pickImage != null) {
      final bytes = await pickImage.readAsBytes();
      setState(() {
        imageBytes = bytes;
        xFile = pickImage;
      });
    }
  }

  // -------- ตัวควบคุม TextField ----------------------------------------
  TextEditingController foodNameCtrl = TextEditingController();
  TextEditingController foodPriceCtrl = TextEditingController();
  TextEditingController foodPersonCtrl = TextEditingController();
  TextEditingController foodDateCtrl = TextEditingController();

  // -------- มื้ออาหารที่เลือก ('' = ยังไม่ได้เลือก) ------------------------
  String selectedMeal = '';
  final List<String> meals = ['เช้า', 'กลางวัน', 'เย็น', 'ว่าง'];

  // -------- ล้างข้อมูลทั้งหมด (ใช้กับปุ่มยกเลิก) --------------------------
  void clearAll() {
    setState(() {
      foodNameCtrl.clear();
      foodPriceCtrl.clear();
      foodPersonCtrl.clear();
      foodDateCtrl.clear();
      selectedMeal = '';
      xFile = null;
      imageBytes = null;
    });
  }

  // -------- เลือกวันที่จากปฏิทิน ---------------------------------------
  Future<void> pickDate() async {
    final now = DateTime.now();
    DateTime initial = DateTime.tryParse(foodDateCtrl.text) ?? now;
    if (initial.isAfter(now)) initial = now; // กันกรณีข้อมูลเดิมเป็นอนาคต

    final d = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: now, // เลือกได้ถึงวันนี้ ห้ามเลือกอนาคต
    );
    if (d != null) {
      foodDateCtrl.text =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }
  }

  // -------- ช่อง input ที่มี label อยู่ด้านบนตามมอคอัพ -----------------------
  Widget buildField(String label, TextEditingController ctrl, String hint,
      TextInputType type) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: type,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: EdgeInsets.all(14),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ส่วนของ appBar
      appBar: AppBar(
        backgroundColor: Color(0xFFF44336),
        title: Text(
          'Food Tracker (เพิ่ม)',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      // ส่วนของ body
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 45, right: 45, bottom: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.05,
            ),
            //icon เพิ่มรูปภาพ
            Center(
              child: xFile == null
                  // ยังไม่ได้เลือกรูป: แสดงไอคอนกล้อง กดแล้วเปิดกล้อง
                  ? InkWell(
                      onTap: () {
                        openCameraAndTakePicture();
                      },
                      child: Icon(
                        Icons.add_a_photo,
                        size: MediaQuery.of(context).size.width * 0.3,
                        color: Color(0xFFDDDDDD),
                      ),
                    )
                  // เลือกรูปแล้ว: แสดงรูป กดแล้วเปิดคลังภาพเพื่อเปลี่ยนรูป
                  : InkWell(
                      onTap: () {
                        openGalleryAndSelectPicture();
                      },
                      child: Image.memory(
                        imageBytes!,
                        width: MediaQuery.of(context).size.width * 0.45,
                        height: MediaQuery.of(context).size.width * 0.45,
                        fit: BoxFit.cover,
                      ),
                    ),
            ),
            SizedBox(height: 30),

            // กินอะไร
            buildField(
                'กินอะไร', foodNameCtrl, 'เช่น KFC, Pizza', TextInputType.text),
            SizedBox(height: 20),

            // กินมื้อไหน: เลือกได้อันเดียว อันที่เลือกเป็นสีเขียว อันอื่นเป็นสีเทา
            Text('กินมื้อไหน'),
            SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: meals.map((m) {
                return ChoiceChip(
                  label: Text(m, style: TextStyle(color: Colors.white)),
                  selected: selectedMeal == m,
                  showCheckmark: false,
                  selectedColor: Colors.green,
                  backgroundColor: Colors.grey,
                  shape: StadiumBorder(),
                  onSelected: (_) => setState(() => selectedMeal = m),
                );
              }).toList(),
            ),
            SizedBox(height: 20),

            // กินไปเท่าไหร่
            buildField('กินไปเท่าไหร่', foodPriceCtrl, 'เช่น 299.50',
                TextInputType.numberWithOptions(decimal: true)),
            SizedBox(height: 20),

            // กินกับกี่คน
            buildField(
                'กินกับกี่คน', foodPersonCtrl, 'เช่น 3', TextInputType.number),
            SizedBox(height: 20),

            // กินไปวันไหน: แล้วเปิดปฏิทิน
            Text('กินไปวันไหน'),
            SizedBox(height: 6),
            TextField(
              controller: foodDateCtrl,
              readOnly: true,
              onTap: pickDate,
              decoration: InputDecoration(
                hintText: 'เช่น 2026-01-31',
                suffixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: EdgeInsets.all(14),
              ),
            ),
            SizedBox(height: 25),

            //ปุ่มบันทึก
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () async {
                  // Validate UI
                  if (foodNameCtrl.text.isEmpty ||
                      selectedMeal.isEmpty ||
                      foodPriceCtrl.text.isEmpty ||
                      foodPersonCtrl.text.isEmpty ||
                      foodDateCtrl.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('กรุณาป้อนข้อมูลให้ครบ...'),
                        backgroundColor: Colors.red,
                        duration: Duration(seconds: 2),
                      ),
                    );
                    return; //*** อย่าลืมใส่ return นะ
                  }

                  // เช็กว่าจำนวนคนเป็นตัวเลขจำนวนเต็มที่ถูกต้องไหม
                  final person = int.tryParse(foodPersonCtrl.text.trim());
                  if (person == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'กรุณากรอกจำนวนคนเป็นตัวเลขจำนวนเต็ม (เช่น 2)'),
                        backgroundColor: Colors.red,
                        duration: Duration(seconds: 2),
                      ),
                    );
                    return;
                  }
                  // upload ไฟล์ไป Bucket และบันทึกข้อมูลลง Table
                  // เริ่มจากอัปโหลดก่อน
                  // ตรวจสอบก่อนว่าเขาได้ถ่ายหรือเลือกรูปไหม
                  // สร้างตัวแปรเพื่อเก็บที่อยู่รูปกรณีมีการอัปโหลด

                  // อัปโหลดรูปไป Bucket (ถ้ามีการถ่ายหรือเลือกรูป)
                  String imageUrl = '';
                  if (xFile != null) {
                    imageUrl =
                        await SupabaseService().uploadFileToBucketFood(xFile!);
                  }

                  // แพ็กข้อมูลผ่าน Constructor ของ Food โมเดล
                  Food food = Food(
                    foodDate: foodDateCtrl.text,
                    foodMeal: selectedMeal, // เช้า / กลางวัน / เย็น / ว่าง
                    foodName: foodNameCtrl.text,
                    foodPrice: foodPriceCtrl.text,
                    foodPerson: person,
                    foodImageUrl: imageUrl,
                  );

                  // ส่งข้อมูลที่แพ็กไว้ไปบันทึกลง Table
                  await SupabaseService().insertDataToTableFood(food);

                  // บันทึกเสร็จเรียบร้อยแล้ว แสดงข้อความแจ้งนิ๊ดหนึ่ง ณ ที่นี้ใช้ SnackBar
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('บันทึกข้อมูลเสร็จสิ้น'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );

                  // บันทึกเสร็จแล้วกลับไปหน้าหลัก
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4)),
                ),
                child: Text(
                  'บันทึก',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),

            //ปุ่มยกเลิก: เคลียร์ข้อมูลที่ป้อนและที่เลือก
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () {
                  clearAll();
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFF44336),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4)),
                ),
                child: Text(
                  'ยกเลิก',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
