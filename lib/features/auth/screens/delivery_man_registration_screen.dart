import 'dart:io';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:tayer_delivery/features/auth/controllers/auth_controller.dart';
import 'package:tayer_delivery/features/address/controllers/address_controller.dart';
import 'package:tayer_delivery/features/splash/controllers/splash_controller.dart';
import 'package:tayer_delivery/features/auth/domain/models/delivery_man_body_model.dart';
import 'package:tayer_delivery/helper/custom_validator_helper.dart';
import 'package:tayer_delivery/helper/route_helper.dart';
import 'package:tayer_delivery/util/dimensions.dart';
import 'package:tayer_delivery/util/styles.dart';
import 'package:tayer_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:tayer_delivery/common/widgets/custom_button_widget.dart';
import 'package:tayer_delivery/common/widgets/custom_dropdown_widget.dart';
import 'package:tayer_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:tayer_delivery/common/widgets/custom_text_field_widget.dart';
import 'package:tayer_delivery/features/auth/widgets/condition_check_box_widget.dart';
import 'package:tayer_delivery/features/auth/widgets/pass_view_widget.dart';

class DeliveryManRegistrationScreen extends StatefulWidget {
  const DeliveryManRegistrationScreen({super.key});

  @override
  State<DeliveryManRegistrationScreen> createState() =>
      _DeliveryManRegistrationScreenState();
}

class _DeliveryManRegistrationScreenState
    extends State<DeliveryManRegistrationScreen> {
  final TextEditingController _fNameController = TextEditingController();
  final TextEditingController _lNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _idNumberController = TextEditingController();
  // final TextEditingController _identityNumberController = TextEditingController();
  final TextEditingController _vehicleNumberController =
      TextEditingController();
  final TextEditingController _carNumberController = TextEditingController();
  final FocusNode _fNameNode = FocusNode();
  final FocusNode _lNameNode = FocusNode();
  final FocusNode _emailNode = FocusNode();
  final FocusNode _phoneNode = FocusNode();
  final FocusNode _passwordNode = FocusNode();
  final FocusNode _idNumberNode = FocusNode();
  final FocusNode _identityNumberNode = FocusNode();
  final FocusNode _carNumberNode = FocusNode();
  final FocusNode _vehicleNumberNode = FocusNode();
  String? _countryDialCode;

  @override
  void initState() {
    super.initState();

    _countryDialCode = CountryCode.fromCountryCode(
      Get.find<SplashController>().configModel!.country!,
    ).dialCode;
    if (Get.find<AuthController>().showPassView) {
      Get.find<AuthController>().showHidePass(isUpdate: false);
    }
    Get.find<AuthController>().pickDmImageForRegistration(false, true);
    Get.find<AuthController>().dmStatusChange(0.4, isUpdate: false);
    Get.find<AuthController>().validPassCheck('', isUpdate: false);
    Get.find<AuthController>().setDMTypeIndex(0, false);
    Get.find<AddressController>().getZoneList();
    Get.find<AuthController>().getVehicleList();
    // Get.find<AuthController>().requestRegions();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (Get.find<AuthController>().dmStatus != 0.4 && !didPop) {
          Get.find<AuthController>().dmStatusChange(0.4);
        } else {
          Future.delayed(const Duration(milliseconds: 0), () {
            Get.offAllNamed(RouteHelper.getSignInRoute());
          });
        }
      },
      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: 'delivery_man_registration'.tr,
          onBackPressed: () {
            if (Get.find<AuthController>().dmStatus != 0.4) {
              Get.find<AuthController>().dmStatusChange(0.4);
            } else {
              Future.delayed(const Duration(milliseconds: 0), () {
                Get.back();
              });
            }
          },
        ),
        body: GetBuilder<AuthController>(
          builder: (authController) {
            return GetBuilder<AddressController>(
              builder: (addressController) {
                List<int> zoneIndexList = [];
                List<DropdownItem<int>> zoneList = [];
                List<DropdownItem<int>> vehicleList = [];
                List<DropdownItem<int>> dmTypeList = [];

                List<DropdownItem<int>> regions = [];
                List<DropdownItem<int>> userIdentityTypelist = [];
                List<DropdownItem<int>> cities = [];

                for (
                  int index = 0;
                  index < authController.dmTypeList.length;
                  index++
                ) {
                  dmTypeList.add(
                    DropdownItem<int>(
                      value: index,
                      child: SizedBox(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            '${authController.dmTypeList[index]?.tr}',
                          ),
                        ),
                      ),
                    ),
                  );
                }

                for (
                  int index = 0;
                  index < authController.regions.length;
                  index++
                ) {
                  regions.add(
                    DropdownItem<int>(
                      value: index,
                      child: SizedBox(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            '${authController.regions[index].nameAr}',
                          ),
                        ),
                      ),
                    ),
                  );
                }
                for (
                  int index = 0;
                  index < authController.cities.length;
                  index++
                ) {
                  cities.add(
                    DropdownItem<int>(
                      value: index,
                      child: SizedBox(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text('${authController.cities[index].nameAr}'),
                        ),
                      ),
                    ),
                  );
                }

                if (addressController.zoneList != null) {
                  for (
                    int index = 0;
                    index < addressController.zoneList!.length;
                    index++
                  ) {
                    zoneIndexList.add(index);
                    zoneList.add(
                      DropdownItem<int>(
                        value: index,
                        child: SizedBox(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              '${addressController.zoneList![index].name}',
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                }
                if (authController.vehicles != null) {
                  for (
                    int index = 0;
                    index < authController.vehicles!.length;
                    index++
                  ) {
                    vehicleList.add(
                      DropdownItem<int>(
                        value: index + 1,
                        child: SizedBox(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              '${authController.vehicles![index].nameAr}',
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                }

                for (
                  int index = 0;
                  index < authController.UserIdentityTypesList.length;
                  index++
                ) {
                  userIdentityTypelist.add(
                    DropdownItem<int>(
                      value: index,
                      child: SizedBox(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            '${authController.UserIdentityTypesList[index]}',
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeLarge,
                        vertical: Dimensions.paddingSizeSmall,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'complete_registration_process_to_serve_as_delivery_man_in_this_platform'
                                .tr,
                            style: robotoRegular.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: Theme.of(context).hintColor,
                            ),
                          ),

                          const SizedBox(height: Dimensions.paddingSizeSmall),

                          LinearProgressIndicator(
                            backgroundColor: Theme.of(context).disabledColor,
                            minHeight: 2,
                            value: authController.dmStatus,
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(
                          Dimensions.paddingSizeLarge,
                        ),
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Visibility(
                              visible: authController.dmStatus == 0.4,
                              child: Column(
                                children: [
                                  Align(
                                    alignment: Alignment.center,
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            Dimensions.radiusDefault,
                                          ),
                                          child:
                                              authController.pickedImage != null
                                              ? GetPlatform.isWeb
                                                    ? Image.network(
                                                        authController
                                                            .pickedImage!
                                                            .path,
                                                        width: 140,
                                                        height: 140,
                                                        fit: BoxFit.cover,
                                                      )
                                                    : Image.file(
                                                        File(
                                                          authController
                                                              .pickedImage!
                                                              .path,
                                                        ),
                                                        width: 140,
                                                        height: 140,
                                                        fit: BoxFit.cover,
                                                      )
                                              : SizedBox(
                                                  width: 140,
                                                  height: 140,
                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Icon(
                                                        Icons.photo_camera,
                                                        size: 26,
                                                        color: Theme.of(
                                                          context,
                                                        ).disabledColor,
                                                      ),
                                                      const SizedBox(
                                                        height: Dimensions
                                                            .paddingSizeSmall,
                                                      ),

                                                      Text(
                                                        'upload_profile_picture'
                                                            .tr,
                                                        style: robotoMedium
                                                            .copyWith(
                                                              color: Theme.of(
                                                                context,
                                                              ).disabledColor,
                                                              fontSize: Dimensions
                                                                  .fontSizeSmall,
                                                            ),
                                                        textAlign:
                                                            TextAlign.center,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                        ),

                                        Positioned(
                                          bottom: 0,
                                          right: 0,
                                          top: 0,
                                          left: 0,
                                          child: InkWell(
                                            onTap: () => authController
                                                .pickDmImageForRegistration(
                                                  true,
                                                  false,
                                                ),
                                            child: DottedBorder(
                                              color: Theme.of(
                                                context,
                                              ).primaryColor,
                                              strokeWidth: 1,
                                              strokeCap: StrokeCap.butt,
                                              dashPattern: const [5, 5],
                                              padding: const EdgeInsets.all(0),
                                              borderType: BorderType.RRect,
                                              radius: const Radius.circular(
                                                Dimensions.radiusDefault,
                                              ),
                                              child: Visibility(
                                                visible:
                                                    authController
                                                        .pickedImage !=
                                                    null,
                                                child: Center(
                                                  child: Container(),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),

                                        authController.pickedImage != null
                                            ? Positioned(
                                                bottom: -10,
                                                right: -10,
                                                child: InkWell(
                                                  onTap: () => authController
                                                      .removeDmImage(),
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      border: Border.all(
                                                        color: Theme.of(
                                                          context,
                                                        ).cardColor,
                                                        width: 2,
                                                      ),
                                                      shape: BoxShape.circle,
                                                      color: Theme.of(
                                                        context,
                                                      ).colorScheme.error,
                                                    ),
                                                    padding: const EdgeInsets.all(
                                                      Dimensions
                                                          .paddingSizeExtraSmall,
                                                    ),
                                                    child: Icon(
                                                      Icons.remove,
                                                      size: 18,
                                                      color: Theme.of(
                                                        context,
                                                      ).cardColor,
                                                    ),
                                                  ),
                                                ),
                                              )
                                            : const SizedBox(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(
                                    height: Dimensions.paddingSizeExtraLarge,
                                  ),

                                  Row(
                                    children: [
                                      Expanded(
                                        child: CustomTextFieldWidget(
                                          hintText: 'first_name'.tr,
                                          controller: _fNameController,
                                          capitalization:
                                              TextCapitalization.words,
                                          inputType: TextInputType.name,
                                          focusNode: _fNameNode,
                                          nextFocus: _lNameNode,
                                          prefixIcon: Icons.person,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: Dimensions.paddingSizeLarge,
                                      ),

                                      Expanded(
                                        child: CustomTextFieldWidget(
                                          hintText: 'last_name'.tr,
                                          controller: _lNameController,
                                          capitalization:
                                              TextCapitalization.words,
                                          inputType: TextInputType.name,
                                          focusNode: _lNameNode,
                                          nextFocus: _phoneNode,
                                          prefixIcon: Icons.person,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: Dimensions.paddingSizeExtraLarge,
                                  ),

                                  CustomTextFieldWidget(
                                    hintText: 'phone'.tr,
                                    controller: _phoneController,
                                    focusNode: _phoneNode,
                                    nextFocus: _emailNode,
                                    inputType: TextInputType.phone,
                                    isPhone: true,
                                    onCountryChanged:
                                        (CountryCode countryCode) {
                                          _countryDialCode =
                                              countryCode.dialCode;
                                        },
                                    countryDialCode: '+20',
                                    // countryDialCode: _countryDialCode ?? Get.find<LocalizationController>().locale.countryCode,
                                  ),
                                  const SizedBox(
                                    height: Dimensions.paddingSizeExtraLarge,
                                  ),

                                  CustomTextFieldWidget(
                                    hintText: 'email'.tr,
                                    controller: _emailController,
                                    focusNode: _emailNode,
                                    nextFocus: _passwordNode,
                                    inputType: TextInputType.emailAddress,
                                    prefixIcon: Icons.email,
                                  ),
                                  const SizedBox(
                                    height: Dimensions.paddingSizeExtraLarge,
                                  ),

                                  CustomTextFieldWidget(
                                    hintText: 'password'.tr,
                                    controller: _passwordController,
                                    focusNode: _passwordNode,
                                    nextFocus: _identityNumberNode,
                                    inputAction: TextInputAction.done,
                                    inputType: TextInputType.visiblePassword,
                                    isPassword: true,
                                    prefixIcon: Icons.lock,
                                    onChanged: (value) {
                                      if (value != null && value.isNotEmpty) {
                                        if (!authController.showPassView) {
                                          authController.showHidePass();
                                        }
                                        authController.validPassCheck(value);
                                      } else {
                                        if (authController.showPassView) {
                                          authController.showHidePass();
                                        }
                                      }
                                    },
                                  ),

                                  authController.showPassView
                                      ? const PassViewWidget()
                                      : const SizedBox(),
                                ],
                              ),
                            ),

                            Visibility(
                              visible: authController.dmStatus != 0.4,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      //second page
                                      // Expanded(child: Container(
                                      //   decoration: BoxDecoration(
                                      //       borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                      //       color: Theme.of(context).cardColor,
                                      //       border: Border.all(color: Theme.of(context).primaryColor, width: 0.3)
                                      //   ),
                                      //   child: CustomDropdown<int>(
                                      //     onChange: (int? value, int index) {
                                      //       authController.setDMTypeIndex(index, true);
                                      //     },
                                      //     dropdownButtonStyle: DropdownButtonStyle(
                                      //       height: 45,
                                      //       padding: const EdgeInsets.symmetric(
                                      //         vertical: Dimensions.paddingSizeExtraSmall,
                                      //         horizontal: Dimensions.paddingSizeExtraSmall,
                                      //       ),
                                      //       primaryColor: Theme.of(context).textTheme.bodyLarge!.color,
                                      //     ),
                                      //     dropdownStyle: DropdownStyle(
                                      //       elevation: 10,
                                      //       borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                      //       padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                                      //     ),
                                      //     items: dmTypeList,
                                      //     child: const Text('حدد نوع العمل'),
                                      //   ),
                                      // )
                                      // ),
                                      const SizedBox(
                                        width: Dimensions.paddingSizeLarge,
                                      ),

                                      Expanded(
                                        child:
                                            addressController.zoneList != null
                                            ? Container(
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        Dimensions
                                                            .radiusDefault,
                                                      ),
                                                  color: Theme.of(
                                                    context,
                                                  ).cardColor,
                                                  border: Border.all(
                                                    color: Theme.of(
                                                      context,
                                                    ).primaryColor,
                                                    width: 0.3,
                                                  ),
                                                ),
                                                child: CustomDropdown<int>(
                                                  onChange:
                                                      (int? value, int index) {
                                                        addressController
                                                            .setZoneIndex(
                                                              value,
                                                            );
                                                      },
                                                  dropdownButtonStyle: DropdownButtonStyle(
                                                    height: 45,
                                                    padding: const EdgeInsets.symmetric(
                                                      vertical: Dimensions
                                                          .paddingSizeExtraSmall,
                                                      horizontal: Dimensions
                                                          .paddingSizeExtraSmall,
                                                    ),
                                                    primaryColor:
                                                        Theme.of(context)
                                                            .textTheme
                                                            .bodyLarge!
                                                            .color,
                                                  ),
                                                  dropdownStyle: DropdownStyle(
                                                    elevation: 10,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          Dimensions
                                                              .radiusDefault,
                                                        ),
                                                    padding: const EdgeInsets.all(
                                                      Dimensions
                                                          .paddingSizeExtraSmall,
                                                    ),
                                                  ),
                                                  items: zoneList,
                                                  child: const Text(
                                                    'اختر نطاق العمل',
                                                  ),
                                                ),
                                              )
                                            : const Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(
                                    height: Dimensions.paddingSizeExtraLarge,
                                  ),

                                  ///Identity Type
                                  Row(
                                    children: [
                                      // Expanded(child: Container(
                                      //   decoration: BoxDecoration(
                                      //       borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                      //       color: Theme.of(context).cardColor,
                                      //       border: Border.all(color: Theme.of(context).primaryColor, width: 0.3)
                                      //   ),
                                      //   child: CustomDropdown<int>(
                                      //     onChange: (int? value, int index) {
                                      //       authController.setIdentityIndex(index);
                                      //     },
                                      //     // indexZeroNotSelected: true,
                                      //     dropdownButtonStyle: DropdownButtonStyle(
                                      //       height: 45,
                                      //       padding: const EdgeInsets.symmetric(
                                      //         vertical: Dimensions.paddingSizeExtraSmall,
                                      //         horizontal: Dimensions.paddingSizeExtraSmall,
                                      //       ),
                                      //       primaryColor: Theme.of(context).textTheme.bodyLarge!.color,
                                      //     ),
                                      //     dropdownStyle: DropdownStyle(
                                      //       elevation: 10,
                                      //       borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                      //       padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                                      //     ),
                                      //     // items: dmTypeList,
                                      //     items: userIdentityTypelist,
                                      //     child: Text('أختر نوع الهوية'.tr),
                                      //   ),
                                      // )),
                                      const SizedBox(
                                        width: Dimensions.paddingSizeLarge,
                                      ),

                                      ///IdNumber
                                      Expanded(
                                        child: CustomTextFieldWidget(
                                          hintText: 'رقم البطاقة الشخصية'.tr,
                                          // titleText: 'Ex: XXXXXXXXXX',
                                          controller: _idNumberController,
                                          focusNode: _idNumberNode,
                                          inputAction: TextInputAction.done,
                                          // required: true,
                                          // validator: (value) => ValidateCheck.validateEmptyText(value, null),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: Dimensions.paddingSizeExtraLarge,
                                  ),

                                  ///Birthdate
                                  Row(
                                    children: [
                                      Expanded(
                                        child: GestureDetector(
                                          // استبدل GestureDetector بـ InkWell لو كنت تريد تأثير الضغط
                                          onTap: () async {
                                            // افتح الكاليندر واختر التاريخ
                                            DateTime? pickedDate =
                                                await showDatePicker(
                                                  context: context,
                                                  initialDate: DateTime.now(),
                                                  firstDate: DateTime(1900),
                                                  lastDate: DateTime.now(),
                                                );

                                            if (pickedDate != null) {
                                              // تحديث القيمة في الـ Controller
                                              authController.setBirthDate(
                                                pickedDate,
                                              );
                                              authController.birthDate.value =
                                                  "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                                            }
                                          },
                                          child: Container(
                                            height: 45,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: Dimensions
                                                  .paddingSizeExtraSmall,
                                              horizontal: Dimensions
                                                  .paddingSizeExtraSmall,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    Dimensions.radiusDefault,
                                                  ),
                                              color: Theme.of(
                                                context,
                                              ).cardColor,
                                              border: Border.all(
                                                color: Theme.of(
                                                  context,
                                                ).primaryColor,
                                                width: 0.3,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Obx(
                                                  () => Text(
                                                    authController
                                                            .birthDate
                                                            .value
                                                            .isEmpty
                                                        ? 'اختر تاريخ الميلاد'
                                                        : authController
                                                              .birthDate
                                                              .value,
                                                    style: robotoRegular
                                                        .copyWith(
                                                          fontSize: Dimensions
                                                              .fontSizeDefault,
                                                          color:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .bodyLarge!
                                                                  .color,
                                                        ),
                                                  ),
                                                ),
                                                Icon(
                                                  Icons.calendar_today,
                                                  size: 20,
                                                  color: Theme.of(
                                                    context,
                                                  ).primaryColor,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: Dimensions.paddingSizeExtraLarge,
                                  ),

                                  // Row(children: [
                                  //   ///Regions
                                  //   Expanded(child:
                                  //   Container(
                                  //     decoration: BoxDecoration(
                                  //         borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                  //         color: Theme.of(context).cardColor,
                                  //         border: Border.all(color: Theme.of(context).primaryColor, width: 0.3)
                                  //     ),
                                  //     child: CustomDropdown<int>(
                                  //       onChange: (int? value, int index) {
                                  //         authController.onRegionSelect(index);
                                  //       },
                                  //       dropdownButtonStyle: DropdownButtonStyle(
                                  //         height: 45,
                                  //         padding: const EdgeInsets.symmetric(
                                  //           vertical: Dimensions.paddingSizeExtraSmall,
                                  //           horizontal: Dimensions.paddingSizeExtraSmall,
                                  //         ),
                                  //         primaryColor: Theme.of(context).textTheme.bodyLarge!.color,
                                  //       ),
                                  //       dropdownStyle: DropdownStyle(
                                  //         elevation: 10,
                                  //         borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                  //         padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                                  //       ),
                                  //       items: regions,
                                  //       child: const Text('أختر المنطقة'),
                                  //     ),
                                  //   )),

                                  //   const SizedBox(width: Dimensions.paddingSizeLarge),
                                  //   ///City
                                  //   Expanded(child:
                                  //   Container(
                                  //     decoration: BoxDecoration(
                                  //         borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                  //         color: Theme.of(context).cardColor,
                                  //         border: Border.all(color: Theme.of(context).primaryColor, width: 0.3)
                                  //     ),
                                  //     child: CustomDropdown<int>(
                                  //       onChange: (int? value, int index) {
                                  //         authController.onCitySelect(index);
                                  //       },
                                  //       dropdownButtonStyle: DropdownButtonStyle(
                                  //         height: 45,
                                  //         padding: const EdgeInsets.symmetric(
                                  //           vertical: Dimensions.paddingSizeExtraSmall,
                                  //           horizontal: Dimensions.paddingSizeExtraSmall,
                                  //         ),
                                  //         primaryColor: Theme.of(context).textTheme.bodyLarge!.color,
                                  //       ),
                                  //       dropdownStyle: DropdownStyle(
                                  //         elevation: 10,
                                  //         borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                  //         padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                                  //       ),
                                  //       items: cities,
                                  //       child: const Text('أختر المدينة'),
                                  //     ),
                                  //   )),
                                  // ]),
                                  // const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                                  authController.vehicleIds != null
                                      ? Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              Dimensions.radiusDefault,
                                            ),
                                            color: Theme.of(context).cardColor,
                                            border: Border.all(
                                              color: Theme.of(
                                                context,
                                              ).primaryColor,
                                              width: 0.3,
                                            ),
                                          ),
                                          child: CustomDropdown<int>(
                                            onChange: (int? value, int index) {
                                              authController.setVehicleIndex(
                                                value,
                                                true,
                                              );
                                            },
                                            dropdownButtonStyle: DropdownButtonStyle(
                                              height: 45,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: Dimensions
                                                        .paddingSizeExtraSmall,
                                                    horizontal: Dimensions
                                                        .paddingSizeExtraSmall,
                                                  ),
                                              primaryColor: Theme.of(
                                                context,
                                              ).textTheme.bodyLarge!.color,
                                            ),
                                            dropdownStyle: DropdownStyle(
                                              elevation: 10,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    Dimensions.radiusDefault,
                                                  ),
                                              padding: const EdgeInsets.all(
                                                Dimensions
                                                    .paddingSizeExtraSmall,
                                              ),
                                            ),
                                            items: vehicleList,
                                            child: Text('أختر نوع العربة'.tr),
                                          ),
                                        )
                                      : const CircularProgressIndicator(),
                                  const SizedBox(
                                    height: Dimensions.paddingSizeExtraLarge,
                                  ),
                                  //
                                  //                         Container(
                                  //                           decoration: BoxDecoration(
                                  //                             borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                  //                             color: Theme.of(context).cardColor,
                                  //                             border: Border.all(color: Theme.of(context).primaryColor, width: 0.3),
                                  //                           ),
                                  //                           child: CustomDropdown<int>(
                                  //                             onChange: (int? value, int index) {
                                  //                               authController.setIdentityTypeIndex(authController.identityTypeList[index], true);
                                  //                             },
                                  //                             dropdownButtonStyle: DropdownButtonStyle(
                                  //                               height: 45,
                                  //                               padding: const EdgeInsets.symmetric(
                                  //                                 vertical: Dimensions.paddingSizeExtraSmall,
                                  //                                 horizontal: Dimensions.paddingSizeExtraSmall,
                                  //                               ),
                                  //                               primaryColor: Theme.of(context).textTheme.bodyLarge!.color,
                                  //                             ),
                                  //                             dropdownStyle: DropdownStyle(
                                  //                               elevation: 10,
                                  //                               borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                  //                               padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                                  //                             ),
                                  //                             items: identityTypeList,
                                  //                             child: Text(authController.identityTypeList[0].tr),
                                  //                           ),
                                  //                         ),
                                  //                         const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                                  //
                                  // CustomTextFieldWidget(
                                  //   hintText: 'أدخل  رقم العربة',
                                  //   // authController.identityTypeIndex == 0 ? 'Ex: XXXXX-XXXXXXX-X'
                                  //   //     : authController.identityTypeIndex == 1 ? 'L-XXX-XXX-XXX-XXX.' : 'XXX-XXXXX',
                                  //   controller: _carNumberController,
                                  //   focusNode: _carNumberNode,
                                  //   inputAction: TextInputAction.done,
                                  // ),
                                  // const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                                  // CustomTextFieldWidget(
                                  //   hintText: 'Vehicle Sequence Number',
                                  //   // authController.identityTypeIndex == 0 ? 'Ex: XXXXX-XXXXXXX-X'
                                  //   //     : authController.identityTypeIndex == 1 ? 'L-XXX-XXX-XXX-XXX.' : 'XXX-XXXXX',
                                  //   controller: _vehicleNumberController,
                                  //   focusNode: _vehicleNumberNode,
                                  //   inputAction: TextInputAction.done,
                                  // ),
                                  const SizedBox(
                                    height: Dimensions.paddingSizeExtraLarge,
                                  ),

                                  ListView.builder(
                                    scrollDirection: Axis.vertical,
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount:
                                        authController.pickedIdentities.length +
                                        1,
                                    itemBuilder: (context, index) {
                                      XFile? file =
                                          index ==
                                              authController
                                                  .pickedIdentities
                                                  .length
                                          ? null
                                          : authController
                                                .pickedIdentities[index];
                                      if (index ==
                                          authController
                                              .pickedIdentities
                                              .length) {
                                        return InkWell(
                                          onTap: () {
                                            if (authController
                                                    .pickedIdentities
                                                    .length <
                                                2) {
                                              authController
                                                  .pickDmImageForRegistration(
                                                    false,
                                                    false,
                                                  );
                                            } else {
                                              showCustomSnackBar(
                                                'maximum_image_limit_is_2'.tr,
                                              );
                                            }
                                          },
                                          child:
                                              authController
                                                      .pickedIdentities
                                                      .length <
                                                  2
                                              ? DottedBorder(
                                                  color: Theme.of(
                                                    context,
                                                  ).primaryColor,
                                                  strokeWidth: 1,
                                                  strokeCap: StrokeCap.butt,
                                                  dashPattern: const [5, 5],
                                                  padding: const EdgeInsets.all(
                                                    5,
                                                  ),
                                                  borderType: BorderType.RRect,
                                                  radius: const Radius.circular(
                                                    Dimensions.radiusDefault,
                                                  ),
                                                  child: SizedBox(
                                                    height: 120,
                                                    width: double.infinity,
                                                    child: Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Icon(
                                                          Icons.camera_alt,
                                                          color: Theme.of(
                                                            context,
                                                          ).disabledColor,
                                                          size: 38,
                                                        ),
                                                        Text(
                                                          index == 0
                                                              ? 'upload_identity_image'
                                                                    .tr
                                                              : 'upload_identity_image2'
                                                                    .tr,
                                                          style: robotoMedium
                                                              .copyWith(
                                                                color: Theme.of(
                                                                  context,
                                                                ).disabledColor,
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                )
                                              : SizedBox(),
                                        );
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: Dimensions.paddingSizeSmall,
                                        ),
                                        child: DottedBorder(
                                          color: Theme.of(context).primaryColor,
                                          strokeWidth: 1,
                                          strokeCap: StrokeCap.butt,
                                          dashPattern: const [5, 5],
                                          padding: const EdgeInsets.all(5),
                                          borderType: BorderType.RRect,
                                          radius: const Radius.circular(
                                            Dimensions.radiusDefault,
                                          ),
                                          child: Stack(
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      Dimensions.radiusSmall,
                                                    ),
                                                child: GetPlatform.isWeb
                                                    ? Image.network(
                                                        file!.path,
                                                        width: double.infinity,
                                                        height: 120,
                                                        fit: BoxFit.cover,
                                                      )
                                                    : Image.file(
                                                        File(file!.path),
                                                        width: double.infinity,
                                                        height: 120,
                                                        fit: BoxFit.cover,
                                                      ),
                                              ),
                                              Positioned(
                                                right: 0,
                                                top: 0,
                                                child: InkWell(
                                                  onTap: () => authController
                                                      .removeIdentityImage(
                                                        index,
                                                      ),
                                                  child: const Padding(
                                                    padding: EdgeInsets.all(
                                                      Dimensions
                                                          .paddingSizeSmall,
                                                    ),
                                                    child: Icon(
                                                      Icons.delete_forever,
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(
                                    height: Dimensions.paddingSizeSmall,
                                  ),

                                  ConditionCheckBoxWidget(
                                    authController: authController,
                                    fromSignUp: true,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    !authController.isLoading
                        ? CustomButtonWidget(
                            buttonText: authController.dmStatus == 0.4
                                ? 'next'.tr
                                : 'submit'.tr,
                            margin: const EdgeInsets.all(
                              Dimensions.paddingSizeSmall,
                            ),
                            height: 50,
                            onPressed: !authController.acceptTerms
                                ? null
                                : () async {
                                    if (authController.dmStatus == 0.4) {
                                      String fName = _fNameController.text
                                          .trim();
                                      String lName = _lNameController.text
                                          .trim();
                                      String email = _emailController.text
                                          .trim();
                                      String phone = _phoneController.text
                                          .trim();
                                      String password = _passwordController.text
                                          .trim();
                                      String numberWithCountryCode =
                                          _countryDialCode! + phone;
                                      bool isValid = GetPlatform.isAndroid
                                          ? false
                                          : true;

                                      try {
                                        PhoneNumber phoneNumber =
                                            PhoneNumber.parse(
                                              numberWithCountryCode,
                                            );
                                        numberWithCountryCode =
                                            phoneNumber.international;
                                        isValid = phoneNumber.isValid();
                                      } catch (e) {
                                        debugPrint(
                                          'Number is not valid ${e.toString()}',
                                        );
                                      }

                                      if (fName.isEmpty) {
                                        showCustomSnackBar(
                                          'enter_delivery_man_first_name'.tr,
                                        );
                                      } else if (lName.isEmpty) {
                                        showCustomSnackBar(
                                          'enter_delivery_man_last_name'.tr,
                                        );
                                      } else if (authController.pickedImage ==
                                          null) {
                                        showCustomSnackBar(
                                          'pick_delivery_man_profile_image'.tr,
                                        );
                                      } else if (email.isEmpty) {
                                        showCustomSnackBar(
                                          'enter_delivery_man_email_address'.tr,
                                        );
                                      } else if (!GetUtils.isEmail(email)) {
                                        showCustomSnackBar(
                                          'enter_a_valid_email_address'.tr,
                                        );
                                      } else if (phone.isEmpty) {
                                        showCustomSnackBar(
                                          'enter_delivery_man_phone_number'.tr,
                                        );
                                      } else if (!isValid) {
                                        showCustomSnackBar(
                                          'enter_a_valid_phone_number'.tr,
                                        );
                                      } else if (password.isEmpty) {
                                        showCustomSnackBar(
                                          'enter_password_for_delivery_man'.tr,
                                        );
                                      } else if (password.length < 8
                                      // !authController.spatialCheck || !authController.lowercaseCheck || !authController.uppercaseCheck || !authController.numberCheck || !authController.lengthCheck
                                      ) {
                                        showCustomSnackBar(
                                          'provide_valid_password'.tr,
                                        );
                                      } else {
                                        authController.dmStatusChange(0.8);
                                      }
                                    } else {
                                      _addDeliveryMan(
                                        authController,
                                        addressController,
                                      );
                                    }
                                  },
                          )
                        : const Center(child: CircularProgressIndicator()),

                    SizedBox(height: 80),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _addDeliveryMan(
    AuthController authController,
    AddressController addressController,
  ) async {
    String fName = _fNameController.text.trim();
    String lName = _lNameController.text.trim();
    String email = _emailController.text.trim();
    String phone = _phoneController.text.trim();
    String password = _passwordController.text.trim();
    // String identityNumber = _identityNumberController.text.trim();

    String idNumber = _idNumberController.text.trim();
    String carNumber = _carNumberController.text.trim();
    String vehicleSequenceNumber = _vehicleNumberController.text.trim();

    String numberWithCountryCode = _countryDialCode! + phone;
    PhoneValid phoneValid = await CustomValidatorHelper.isPhoneValid(
      numberWithCountryCode,
    );
    numberWithCountryCode = phoneValid.phone;

    // if(identityNumber.isEmpty) {
    //   showCustomSnackBar('enter_delivery_man_identity_number'.tr);
    // }else
    if (authController.pickedImage == null) {
      showCustomSnackBar('upload_delivery_man_image'.tr);
    } else if (!phoneValid.isValid) {
      showCustomSnackBar('invalid_phone_number'.tr);
      // }else if(authController.vehicleIndex!-1 == -1) {
      //   showCustomSnackBar('please_select_vehicle_for_the_deliveryman'.tr);
    } else if (authController.pickedIdentities.isEmpty) {
      showCustomSnackBar('please_upload_identity_image'.tr);
    } else {
      authController.registerDeliveryMan(
        DeliveryManBodyModel(
          fName: fName,
          lName: lName,
          password: password,
          phone: numberWithCountryCode,
          email: email,
          earning: '0',
          zoneId: addressController
              .zoneList![addressController.selectedZoneIndex!]
              .id
              .toString(), //authController.dmTypeIndex == 0 ? '1' :
          vehicleId: authController
              .vehicles![authController.vehicleIndex! - 1]
              .id
              .toString(),
          identityTypeId: "",
          idNumber: idNumber,
          dateOfBirth: authController.birthDateSend.toString(),
          regionId: "", //authController.regionId,
          cityId: "", //authController.cityId,
          carTypeId: "", //authController.carTypeId,
          carNumber: "",
          vehicleSequenceNumber: "",
        ),
      );
    }
  }
}
