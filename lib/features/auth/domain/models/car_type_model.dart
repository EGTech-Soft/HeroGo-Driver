

class CarTypeModel {
  String? id;
  String? nameAr;
  String? nameEn;

  CarTypeModel({
    this.id,
    this.nameAr,
    this.nameEn
  });

  CarTypeModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nameAr = json['nameAr'];
    nameEn = json['nameEn'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['nameAr'] = nameAr;
    data['nameEn'] = nameEn;
    return data;
  }

}