

class CarTypeModel {
  int? id;
  String? nameAr;
  String? nameEn;

  CarTypeModel({
    this.id,
    this.nameAr,
    this.nameEn
  });

  CarTypeModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nameAr = json['type'];
    nameEn = json['nameEn'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['type'] = nameAr;
    data['nameEn'] = nameEn;
    return data;
  }

}