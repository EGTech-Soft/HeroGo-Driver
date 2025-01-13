import 'dart:async';
import 'package:sixam_mart_delivery/api/api_client.dart';
import 'package:sixam_mart_delivery/features/auth/domain/models/delivery_man_body_model.dart';
import 'package:sixam_mart_delivery/common/models/response_model.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sixam_mart_delivery/features/auth/domain/services/auth_service_interface.dart';

import '../domain/models/car_type_model.dart';
import '../domain/models/region_cities_model.dart';
import '../domain/models/regions_model.dart';

class AuthController extends GetxController implements GetxService {
  final AuthServiceInterface authServiceInterface;
  AuthController({required this.authServiceInterface}){
    _notification = authServiceInterface.isNotificationActive();
  }

  bool _isActiveRememberMe = false;
  bool get isActiveRememberMe => _isActiveRememberMe;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  bool _notification = true;
  bool get notification => _notification;
  
  XFile? _pickedImage;
  XFile? get pickedImage => _pickedImage;
  
  List<XFile> _pickedIdentities = [];
  List<XFile> get pickedIdentities => _pickedIdentities;

  // final List<String> _identityTypeList = ['passport', 'driving_license', 'nid'];
  // List<String> get identityTypeList => _identityTypeList;
  //
  // int _identityTypeIndex = 0;
  // int get identityTypeIndex => _identityTypeIndex;
  
  final List<String?> _dmTypeList = ['مستقل', 'على اساس الراتب'];
  List<String?> get dmTypeList => _dmTypeList;
  
  int _dmTypeIndex = 0;
  int get dmTypeIndex => _dmTypeIndex;
  
  List<CarTypeModel>? _vehicles;
  List<CarTypeModel>? get vehicles => _vehicles;
  
  List<int?>? _vehicleIds;
  List<int?>? get vehicleIds => _vehicleIds;
  
  int? _vehicleIndex = 0;
  int? get vehicleIndex => _vehicleIndex;
  
  double _dmStatus = 0.4;
  double get dmStatus => _dmStatus;
  
  bool _lengthCheck = false;
  bool get lengthCheck => _lengthCheck;
  
  bool _numberCheck = false;
  bool get numberCheck => _numberCheck;
  
  bool _uppercaseCheck = false;
  bool get uppercaseCheck => _uppercaseCheck;
  
  bool _lowercaseCheck = false;
  bool get lowercaseCheck => _lowercaseCheck;
  
  bool _spatialCheck = false;
  bool get spatialCheck => _spatialCheck;
  
  bool _showPassView = false;
  bool get showPassView => _showPassView;
  
  bool _acceptTerms = true;
  bool get acceptTerms => _acceptTerms;

  bool _notificationLoading = false;
  bool get notificationLoading => _notificationLoading;

  RxString birthDate = ''.obs;
  RxString birthDateSend = ''.obs;

  String? identityId;
  String? regionId;
  String? cityId;
  String? carTypeId;

  Future<ResponseModel> login(String phone, String password) async {
    _isLoading = true;
    update();
    Response response = await authServiceInterface.login(phone, password);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      authServiceInterface.saveUserToken(response.body['token'], response.body['topic']);
      await authServiceInterface.updateToken();
      responseModel = ResponseModel(true, 'successful');
    } else {
      responseModel = ResponseModel(false, response.statusText);
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  Future<void> registerDeliveryMan(DeliveryManBodyModel deliveryManBody) async {
    _isLoading = true;
    update();
    List<MultipartBody> multiParts = authServiceInterface.prepareMultiPartsBody(_pickedImage, _pickedIdentities);
    bool isSuccess = await authServiceInterface.registerDeliveryMan(deliveryManBody, multiParts);
    if (isSuccess) {
      Get.offAllNamed(RouteHelper.getSignInRoute());
      showCustomSnackBar('delivery_man_registration_successful'.tr, isError: false);
    }
    _isLoading = false;
    update();
  }

  Future<void> getVehicleList() async {
    List<CarTypeModel>? vehicles = await authServiceInterface.getVehicleList();
    if (vehicles != null) {
      _vehicles = [];
      _vehicleIds = [];
      _vehicles!.addAll(vehicles);
      // _vehicleIds!.addAll(authServiceInterface.vehicleIds(vehicles));
    }
    update();
  }

  void setVehicleIndex(int? index, bool notify) {
    _vehicleIndex = index;
    if(notify) {
      vehicles![vehicleIndex!];
      carTypeId = vehicles![vehicleIndex!].id.toString();
      update();
    }
  }

  Future<void> updateToken() async {
    await authServiceInterface.updateToken();
  }

  void dmStatusChange(double value, {bool isUpdate = true}){
    _dmStatus = value;
    if(isUpdate) {
      update();
    }
  }

  void toggleTerms() {
    _acceptTerms = !_acceptTerms;
    update();
  }

  void toggleRememberMe() {
    _isActiveRememberMe = !_isActiveRememberMe;
    update();
  }

  bool isLoggedIn() {
    return authServiceInterface.isLoggedIn();
  }

  Future<bool> clearSharedData() async {
    return await authServiceInterface.clearSharedData();
  }

  void saveUserNumberAndPassword(String number, String password, String countryCode) {
    authServiceInterface.saveUserNumberAndPassword(number, password, countryCode);
  }

  String getUserNumber() {
    return authServiceInterface.getUserNumber();
  }

  String getUserCountryCode() {
    return authServiceInterface.getUserCountryCode();
  }

  String getUserPassword() {
    return authServiceInterface.getUserPassword();
  }

  Future<bool> clearUserNumberAndPassword() async {
    return authServiceInterface.clearUserNumberAndPassword();
  }

  String getUserToken() {
    return authServiceInterface.getUserToken();
  }

  Future<bool> setNotificationActive(bool isActive) async {
    _notificationLoading = true;
    update();
    _notification = isActive;
    authServiceInterface.setNotificationActive(isActive);
    _notificationLoading = false;
    update();
    return _notification;
  }

  void setDMTypeIndex(int dmType, bool notify) {
    _dmTypeIndex = dmType;
    if(notify) {
      update();
    }
  }

  // void setIdentityTypeIndex(String? identityType, bool notify) {
  //   int index0 = 0;
  //   for(int index=0; index<_identityTypeList.length; index++) {
  //     if(_identityTypeList[index] == identityType) {
  //       index0 = index;
  //       break;
  //     }
  //   }
  //   _identityTypeIndex = index0;
  //   if(notify) {
  //     update();
  //   }
  // }

  void pickDmImageForRegistration(bool isLogo, bool isRemove) async {
    if(isRemove) {
      _pickedImage = null;
      _pickedIdentities = [];
    }else {
      if (isLogo) {
        _pickedImage = await authServiceInterface.pickImageFromGallery();
      } else {
        XFile? pickedIdentities = await authServiceInterface.pickImageFromGallery();
        if(pickedIdentities != null) {
          _pickedIdentities.add(pickedIdentities);
        }
      }
      update();
    }
  }

  void removeDmImage(){
    _pickedImage = null;
    update();
  }

  void removeIdentityImage(int index) {
    _pickedIdentities.removeAt(index);
    update();
  }

  void showHidePass({bool isUpdate = true}){
    _showPassView = ! _showPassView;
    if(isUpdate) {
      update();
    }
  }

  void validPassCheck(String pass, {bool isUpdate = true}){
    _lengthCheck = false;
    _numberCheck = false;
    _uppercaseCheck = false;
    _lowercaseCheck = false;
    _spatialCheck = false;

    if(pass.length > 7){
      _lengthCheck = true;
    }
    if(pass.contains(RegExp(r'[a-z]'))){
      _lowercaseCheck = true;
    }
    if(pass.contains(RegExp(r'[A-Z]'))){
      _uppercaseCheck = true;
    }
    if(pass.contains(RegExp(r'[ .!@#$&*~^%]'))){
      _spatialCheck = true;
    }
    if(pass.contains(RegExp(r'[\d+]'))){
      _numberCheck = true;
    }
    if(isUpdate) {
      update();
    }
  }

  int? _selectedIdentityTypeIndex = 0;
  int? get selectedIdentityTypeIndex => _selectedIdentityTypeIndex;

  final List<String?> _UserIdentityTypesList = ['هوية وطنية', 'إقامة'] ;
  List<String?> get UserIdentityTypesList => _UserIdentityTypesList;

  Future<void> setIdentityIndex(int? index, {bool canUpdate = true}) async {
    _selectedIdentityTypeIndex = index;
    if(canUpdate){
      UserIdentityTypesList[selectedIdentityTypeIndex!];
      update();
    }
    if(index == 0){
      identityId = 'NV25G1PuOnQ=';
    }
    else{
      identityId = 'oIcaYzeDfQQ=';
    }
  }

  /////Regions

  final List<RegionsModel> _regionslist = [] ;
  List<RegionsModel> get regionslist => _regionslist;

  int? _selectedRegionsIndex = 0;
  int? get selectedRegionsIndex => _selectedRegionsIndex;

  Future<void> getRegionsList() async {
    _selectedRegionsIndex = -1;
    List<RegionsModel>? regions = await authServiceInterface.getRegionsList();
    if (regions != null) {
      // _regionslist = [] ;
      _regionslist.addAll(regions);
    }
    update();
  }

  Future<void> setRegionIndex(int? index, {bool canUpdate = true}) async {
    _selectedRegionsIndex = index;
    if(canUpdate){
      await getRegionCities(regionslist[selectedRegionsIndex!].id);
      regionId = regionslist[selectedRegionsIndex!].id.toString();
      update();
    }
  }

  /////Cities

  final List<RegionCitiesModel> _regionCitiesList = [];
  List<RegionCitiesModel> get regionCitiesList => _regionCitiesList;

  int? _selectedRegionCitiesIndex = 0;
  int? get selectedRegionCitiesIndex => _selectedRegionCitiesIndex;

  Future<void> getRegionCities(String? id) async {
    List<RegionCitiesModel>? cities = await authServiceInterface.getRegionCities(id);
    if (cities != null) {
      // _regionCitiesList = [];
      _regionCitiesList.addAll(cities);
    }
    update();
  }

  Future<void> setRegionCitiesIndex(int? index, {bool canUpdate = true}) async {
    _selectedRegionCitiesIndex = index;
    if(canUpdate){
      regionCitiesList[selectedRegionCitiesIndex!];
      cityId = regionCitiesList[selectedRegionCitiesIndex!].id.toString();
      update();
    }
  }

  void setBirthDate(DateTime date) {
    birthDateSend.value = "${date.year}${date.month}${date.day}";
  }

}