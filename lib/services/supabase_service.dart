import 'package:flutter_food_tracker_app/models/food.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

class SupabaseService {
  //*** ก่อนจะทำงานใดๆ อย่าลืมสร้าง instance/object/ตัวแทน ของ Supabase เพื่อที่จะทำงานใดๆ ***
  final supabase = Supabase.instance.client;

  //1. เมธอดอัปโหลดรูปไปยัง Bucket: food_tracker_bk -----------------------------
  Future<String> uploadFileToBucketFood(XFile xFile) async {
    //คำสั่งเปลี่ยนชื่อไฟล์
    final newFileName =
        '${DateTime.now().millisecondsSinceEpoch}_${xFile.name}';

    //คำสั่งอัปโหลดไฟล์
    await supabase.storage.from('food_tracker_bk').uploadBinary(
          newFileName,
          await xFile.readAsBytes(),
          fileOptions: FileOptions(contentType: xFile.mimeType),
        );
    //ส่งกลับที่อยู่ที่ไฟล์บน Supabase ของไฟล์ที่อัปโหลดไปเพื่อเอาไปใช้งาน
    return supabase.storage.from('food_tracker_bk').getPublicUrl(newFileName);
  }

  //2. เมธอดเพิ่มข้อมูลไปยัง Table:food_tracker_tb --------------------------------
  Future<void> insertDataToTableFood(Food food) async {
    await supabase.from('food_tracker_tb').insert(food.toJson());
  }

  //3. เมธอดดึงข้อมูลทั้งหมดจาก Table:food_tracker_tb -----------------------------
  Future<List<Food>> getAllDataFromTableFood() async {
    final response = await supabase.from('food_tracker_tb').select('*');
    return response.map((e) => Food.fromJson(e)).toList();
  }

  //4. เมธอดลบรูปออกจาก Bucket: food_tracker_bk --------------------------------
  Future<void> deleteFileFromBucketFood(String fileName) async {
    await supabase.storage.from('food_tracker_bk').remove([fileName]);
  }

  //5. เมธอดแก้ไขข้อมูลใน Table:food_tracker_tb ----------------------------------
  Future<void> updateDataToTableFood(Food food, String id) async {
    await supabase.from('food_tracker_tb').update(food.toJson()).eq('id', id);
  }

  //6. เมธอดลบข้อมูลออกจาก Table:food_tracker_tb --------------------------------
  Future<void> deleteDataFromTableFood(String id) async {
    await supabase.from('food_tracker_tb').delete().eq('id', id);
  }
}
