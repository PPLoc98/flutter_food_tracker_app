import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/models/food.dart';
import 'package:flutter_food_tracker_app/services/supabase_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

class UpdateDeleteFoodTrackerUi extends StatefulWidget {
  // รับ Food ที่กดมาจากหน้า list
  final Food food;

  const UpdateDeleteFoodTrackerUi({super.key, required this.food});

  @override
  State<UpdateDeleteFoodTrackerUi> createState() =>
      _UpdateDeleteFoodTrackerUiState();
}

class _UpdateDeleteFoodTrackerUiState extends State<UpdateDeleteFoodTrackerUi> {
  // ---------------- รูปภาพ ----------------------------------------------
  // รูปใหม่ที่ผู้ใช้ถ่าย/เลือก (ถ้าไม่ได้เปลี่ยนรูปจะเป็น null)
  Uint8List? imageBytes;
  XFile? xFile;

  // ที่อยู่รูปเดิมที่อยู่ใน Storage ('' = ไม่เคยมีรูป)
  String oldImageUrl = '';

  Future<void> openCameraAndTakePicture() async {
    final pickImage = await ImagePicker()
        .pickImage(source: ImageSource.camera, imageQuality: 80);
    if (pickImage != null) {
      final bytes = await pickImage.readAsBytes();
      setState(() {
        imageBytes = bytes;
        xFile = pickImage;
      });
    }
  }

  Future<void> openGalleryAndSelectPicture() async {
    final pickImage = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickImage != null) {
      final bytes = await pickImage.readAsBytes();
      setState(() {
        imageBytes = bytes;
        xFile = pickImage;
      });
    }
  }

  // ---------------- ตัวควบคุม TextField -----------------------------------
  TextEditingController foodNameCtrl = TextEditingController();
  TextEditingController foodPriceCtrl = TextEditingController();
  TextEditingController foodPersonCtrl = TextEditingController();
  TextEditingController foodDateCtrl = TextEditingController();

  // ---------------- มื้ออาหารที่เลือก -------------------------------------
  String selectedMeal = '';
  final List<String> meals = ['เช้า', 'กลางวัน', 'เย็น', 'ว่าง'];

  // ---------------- ดึงข้อมูลเดิมมาใส่ในช่อง -------------------------------
  @override
  void initState() {
    super.initState();
    foodNameCtrl.text = widget.food.foodName ?? '';
    foodPriceCtrl.text = widget.food.foodPrice ?? '';
    foodPersonCtrl.text = widget.food.foodPerson?.toString() ?? '';
    foodDateCtrl.text = widget.food.foodDate ?? '';
    selectedMeal = widget.food.foodMeal ?? '';
    oldImageUrl = widget.food.foodImageUrl ?? '';
  }

  @override
  void dispose() {
    foodNameCtrl.dispose();
    foodPriceCtrl.dispose();
    foodPersonCtrl.dispose();
    foodDateCtrl.dispose();
    super.dispose();
  }

  // ดึงชื่อไฟล์ออกจาก URL ของ Storage เพื่อใช้ลบไฟล์
  String getFileNameFromUrl(String url) {
    return Uri.parse(url).pathSegments.last;
  }

  // ---------------- เลือกวันที่จากปฏิทิน ------------------------------------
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

  // ---------------- ช่อง input ที่มี label อยู่ด้านบน -----------------------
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

  // ---------------- ส่วนแสดงรูป ------------------------------------------
  Widget buildImage() {
    final size = MediaQuery.of(context).size.width * 0.3;

    // 1. มีรูปใหม่ที่เพิ่งถ่าย/เลือก
    if (xFile != null) {
      return InkWell(
        onTap: openGalleryAndSelectPicture,
        child: Image.memory(imageBytes!,
            width: size, height: size, fit: BoxFit.cover),
      );
    }
    // 2. ไม่มีรูปใหม่ แต่มีรูปเดิมใน Storage
    if (oldImageUrl.isNotEmpty) {
      return InkWell(
        onTap: openGalleryAndSelectPicture,
        child: Image.network(
          oldImageUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              Icon(Icons.broken_image, size: size, color: Color(0xFFDDDDDD)),
        ),
      );
    }
    // 3. ไม่มีรูปเลย: แสดงไอคอนกล้อง
    return InkWell(
      onTap: openCameraAndTakePicture,
      child: Icon(Icons.add_a_photo, size: size, color: Color(0xFFDDDDDD)),
    );
  }

  // ---------------- บันทึกการแก้ไข ----------------------------------------
  Future<void> saveUpdate() async {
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
      return;
    }

    final person = int.tryParse(foodPersonCtrl.text.trim());
    if (person == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('กรุณากรอกจำนวนคนเป็นตัวเลขจำนวนเต็ม (เช่น 2)'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    try {
      // ใช้รูปเดิมเป็นค่าเริ่มต้น
      String imageUrl = oldImageUrl;

      // ถ้ามีรูปใหม่ ให้อัปโหลดรูปใหม่ก่อน
      if (xFile != null) {
        imageUrl = await SupabaseService().uploadFileToBucketFood(xFile!);
      }

      // แพ็กข้อมูลใหม่
      Food food = Food(
        foodDate: foodDateCtrl.text,
        foodMeal: selectedMeal,
        foodName: foodNameCtrl.text,
        foodPrice: foodPriceCtrl.text,
        foodPerson: person,
        foodImageUrl: imageUrl,
      );

      // อัปเดตข้อมูลลง Table
      await SupabaseService().updateDataToTableFood(food, widget.food.id!);

      // อัปเดตสำเร็จแล้ว ถ้าเปลี่ยนรูปและเคยมีรูปเดิม ให้ลบรูปเดิมออกจาก Storage
      if (xFile != null && oldImageUrl.isNotEmpty) {
        await SupabaseService()
            .deleteFileFromBucketFood(getFileNameFromUrl(oldImageUrl));
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('แก้ไขข้อมูลเสร็จสิ้น'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      debugPrint('แก้ไขไม่ได้: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('แก้ไขไม่ได้: $e'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 8),
        ),
      );
    }
  }

  // ---------------- ลบข้อมูล ---------------------------------------------
  Future<void> deleteData() async {
    // ถามยืนยันก่อนลบ
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('ยืนยันการลบ'),
        content: Text('ต้องการลบข้อมูลนี้ใช่หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('ไม่ลบ'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('ลบ', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      // ลบข้อมูลออกจาก Table
      await SupabaseService().deleteDataFromTableFood(widget.food.id!);

      // ถ้ามีรูปอยู่ใน Storage ให้ลบรูปด้วย
      if (oldImageUrl.isNotEmpty) {
        await SupabaseService()
            .deleteFileFromBucketFood(getFileNameFromUrl(oldImageUrl));
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ลบข้อมูลเสร็จสิ้น'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      debugPrint('ลบไม่ได้: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ลบไม่ได้: $e'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 8),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFFF44336),
        title: Text(
          'Food Tracker (แก้ไข/ลบ)',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 45, right: 45, bottom: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.05),

            // รูปภาพ
            Center(child: buildImage()),
            SizedBox(height: 30),

            // กินอะไร
            buildField(
                'กินอะไร', foodNameCtrl, 'เช่น KFC, Pizza', TextInputType.text),
            SizedBox(height: 20),

            // กินมื้อไหน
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

            // กินไปวันไหน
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

            // ปุ่มบันทึกการแก้ไข
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: saveUpdate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4)),
                ),
                child: Text(
                  'บันทึกการแก้ไข',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
            SizedBox(height: 20),

            // ปุ่มลบข้อมูล
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: deleteData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFF44336),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4)),
                ),
                child: Text(
                  'ลบข้อมูล',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
