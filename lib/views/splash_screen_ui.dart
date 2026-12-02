import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/views/show_all_foodJ_tracker_ui.dart';

class SplashScreenUi extends StatefulWidget {
  const SplashScreenUi({super.key});

  @override
  State<SplashScreenUi> createState() => _SplashScreenUiState();
}

class _SplashScreenUiState extends State<SplashScreenUi> {
    @override
  void initState() {
    //Delay หน้าจอ 3 วิ แล้วเปิดไป ShowAllFoodjTrackerUi() แบบย้อนกลับไม่ได้
    Future.delayed(
      //เวลา
      Duration(seconds: 3),
      //ครบเวลาแล้ว....
      () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ShowAllFoodjTrackerUi(),
          ),
        );
      },
    );
    super.initState();
  } 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 253, 59, 1),
      body: Stack(
        children: [
          // ชั้นแรก รูปโลโก้ ชื่อแอป และโปรเกส
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/fast-food.png',
                  width: MediaQuery.of(context).size.width * 0.5,
                  height: MediaQuery.of(context).size.width * 0.5,
                  fit: BoxFit.cover,
                ),
                SizedBox(
                  height: 15,
                ),
                Text(
                  'FOOD TRACKER',
                  style: TextStyle(
                    color: const Color.fromARGB(255, 245, 209, 5),
                    fontWeight: FontWeight.bold,
                    fontSize: MediaQuery.of(context).size.height * 0.035,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                SizedBox(
                  height: 25,
                ),
                CircularProgressIndicator(
                  color: const Color.fromARGB(255, 245, 209, 5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}