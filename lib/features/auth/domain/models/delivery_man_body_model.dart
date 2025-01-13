class DeliveryManBodyModel {
  String? fName;
  String? lName;
  String? phone;
  String? email;
  String? password;
  // String? identityType;    //
  // String? identityNumber;  //
  String? earning;
  String? zoneId;
  String? vehicleId;

  String? identityTypeId;
  String? idNumber;
  String? dateOfBirth;
  String? regionId;
  String? cityId;
  String? carTypeId;
  String? carNumber;
  String? vehicleSequenceNumber;

  DeliveryManBodyModel({
    this.fName,
    this.lName,
    this.phone,
    this.email,
    this.password,
    // this.identityType,
    // this.identityNumber,
    this.earning,
    this.zoneId,
    this.vehicleId,

    this.identityTypeId,
    this.idNumber,
    this.dateOfBirth,
    this.regionId,
    this.cityId,
    this.carTypeId,
    this.carNumber,
    this.vehicleSequenceNumber,
  });

  DeliveryManBodyModel.fromJson(Map<String, dynamic> json) {
    fName = json['f_name'];
    lName = json['l_name'];
    phone = json['phone'];
    email = json['email'];
    password = json['password'];
    // identityType = json['identity_type'];
    // identityNumber = json['identity_number'];
    earning = json['earning'];
    zoneId = json['zone_id'];
    vehicleId = json['vehicle_id'];

    identityTypeId = json['identityTypeId'];
    idNumber = json['idNumber'];
    dateOfBirth = json['dateOfBirth'];
    regionId = json['regionId'];
    cityId = json['cityId'];
    carTypeId = json['carTypeId'];
    carNumber = json['carNumber'];
    vehicleSequenceNumber = json['vehicleSequenceNumber'];
  }

  Map<String, String> toJson() {
    final Map<String, String> data = <String, String>{};
    data['f_name'] = fName!;
    data['l_name'] = lName!;
    data['phone'] = phone!;
    data['email'] = email!;
    data['password'] = password!;
    // data['identity_type'] = identityType!;
    // data['identity_number'] = identityNumber!;
    data['earning'] = earning!;
    data['zone_id'] = zoneId!;
    data['vehicle_id'] = vehicleId!;

    data['identityTypeId'] = identityTypeId!;
    data['idNumber'] = idNumber!;
    data['dateOfBirth'] = dateOfBirth!;
    data['regionId'] = regionId!;
    data['cityId'] = cityId!;
    data['carTypeId'] = carTypeId!;
    data['carNumber'] = carNumber!;
    data['vehicleSequenceNumber'] = vehicleSequenceNumber!;

    return data;
  }
}