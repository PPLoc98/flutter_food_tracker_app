class Food {
  //สร้างตัวแปรให้เหมือนกับตารางในฐานข้อมูล supabase
  String? id;
  String? foodDate;
  String? foodMeal;
  String? foodName;
  String? foodPrice;
  int? foodPerson;
  String? foodImageUrl;

//สร้าง constructor
  Food({
    this.id,
    this.foodDate,
    this.foodMeal,
    this.foodName,
    this.foodPrice,
    this.foodPerson,
    this.foodImageUrl,
  });

  //แปลงข้อมูลจาก supabase เพื่อมาใช้ใน flutter ฟอเมต > From JSON
  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      id: json['id'] as String?,
      foodDate: json['foodDate'] as String?,
      foodMeal: json['foodMeal'] as String?,
      foodName: json['foodName'] as String?,
      foodPrice: json['foodPrice'] as String?,
      foodPerson: json['foodPerson'] as int?,
      foodImageUrl: json['foodImageUrl'] as String?,
    );
  }

  //แปลงข้อมูลจาก flutter เพื่อไปเก็บใน supabase ฟอเมต > To JSON
  Map<String, dynamic> toJson() {
    return {
      'foodDate': foodDate,
      'foodMeal': foodMeal,
      'foodName': foodName,
      'foodPrice': foodPrice,
      'foodPerson': foodPerson,
      'foodImageUrl': foodImageUrl,
    };
  }
}
