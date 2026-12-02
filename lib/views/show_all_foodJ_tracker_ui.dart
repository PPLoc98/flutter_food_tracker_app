import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/models/food.dart';
import 'package:flutter_food_tracker_app/services/supabase_service.dart';
import 'package:flutter_food_tracker_app/views/add_food_tracker_ui.dart';
import 'package:flutter_food_tracker_app/views/update_delete_food_tracker_ui.dart';

class ShowAllFoodjTrackerUi extends StatefulWidget {
  const ShowAllFoodjTrackerUi({super.key});

  @override
  State<ShowAllFoodjTrackerUi> createState() => _ShowAllFoodjTrackerUiState();
}

class _ShowAllFoodjTrackerUiState extends State<ShowAllFoodjTrackerUi> {
  late Future<List<Food>> runFuture;

  @override
  void initState() {
    super.initState();
    runFuture = SupabaseService().getAllDataFromTableFood();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ส่วนของ appBar
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 253, 59, 1),
        title: Text(
          'Food Tracker',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      // ส่วนของ floatingActionButton (ปุ่มเพิ่มข้อมูล)
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddFoodTrackerUi(),
            ),
          ).then((_) {
            // กลับมาหน้านี้แล้ว โหลดข้อมูลใหม่
            setState(() {
              runFuture = SupabaseService().getAllDataFromTableFood();
            });
          });
        },
        child: Icon(
          Icons.add,
          color: Colors.white,
        ),
        backgroundColor: const Color.fromARGB(255, 253, 59, 1),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      // ส่วนของ body
      body: Center(
        child: Column(
          // ส่วนของ logo
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.05,
            ),
            Image.asset(
              'assets/images/fast-food.png',
              width: MediaQuery.of(context).size.width * 0.35,
              height: MediaQuery.of(context).size.width * 0.35,
              fit: BoxFit.cover,
            ),
            // ส่วนของ FutureBuilder เพื่อดึงข้อมูลจาก Supabase
            Expanded(
              child: FutureBuilder<List<Food>>(
                future: runFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                        child: Text('โหลดข้อมูลไม่สำเร็จ: ${snapshot.error}'));
                  }
                  final foods = snapshot.data ?? [];
                  if (foods.isEmpty) {
                    return Center(child: Text('ยังไม่มีข้อมูลอาหาร'));
                  }
                  return ListView.builder(
                    padding: EdgeInsets.fromLTRB(20, 20, 20,
                        90), // 90 ด้านล่างกันปุ่ม + บังรายการสุดท้าย
                    itemCount: foods.length,
                    itemBuilder: (context, index) {
                      final food = foods[index];
                      return Container(
                        margin: EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          // แถวคู่เขียวอ่อน แถวคี่เทาอ่อน
                          color: index.isEven
                              ? Color(0xFFE8F5E9)
                              : Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListTile(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    UpdateDeleteFoodTrackerUi(food: food),
                              ),
                            ).then((_) {
                              setState(() {
                                runFuture =
                                    SupabaseService().getAllDataFromTableFood();
                              });
                            });
                          },
                          leading: food.foodImageUrl == null ||
                                  food.foodImageUrl!.isEmpty
                              ? Image.asset('assets/images/fast-food.png',
                                  width: 45, height: 45)
                              : Image.network(food.foodImageUrl!,
                                  width: 45, height: 45, fit: BoxFit.cover),
                          title: Text('กิน: ${food.foodName}'),
                          subtitle: Text(
                              'วันที่: ${food.foodDate} มื้อ: ${food.foodMeal}'),
                          trailing:
                              Icon(Icons.arrow_forward_ios, color: Colors.red),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
