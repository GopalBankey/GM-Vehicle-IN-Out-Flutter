import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:easy_image_viewer/easy_image_viewer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:numberplatefinder/customs/common_button.dart';
import 'package:numberplatefinder/customs/custom_app_bar.dart';
import 'package:numberplatefinder/models/services_model.dart';
import 'package:numberplatefinder/utils/app_colors.dart';
import 'package:numberplatefinder/utils/snackbar_util.dart';
import '../controller/number_plate_controller.dart';

class NumberPlateScanner extends StatelessWidget {
  NumberPlateScanner({super.key});

  final NumberPlateController controller = Get.find<NumberPlateController>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) async {
        if (didPop) {
          controller.numberPlateController.clear();
          controller.locationController.clear();
          controller.imageFile = Rx<File>(File(''));
          controller.selectedValue = Rxn<String>();
          controller.ownerNameController.clear();
          controller.mobileNumberController.clear();
          controller.chassisNumberController.clear();
          controller.rcFrontPhoto.value = null;
          controller.rcBackPhoto.value = null;
          controller.vehiclePhoto.value = null;
          controller.idCardFrontPhoto.value = null;
          controller.idCardBackPhoto.value = null;
          controller.rcFrontPhotoUrl.value = "";
          controller.rcBackPhotoUrl.value = "";
          controller.vehiclePhotoUrl.value = "";
          controller.idCardFrontPhotoUrl.value = "";
          controller.idCardBackPhotoUrl.value = "";
          controller.driverNameController.clear();
          controller.noteController.clear();
          controller.selectedServices.clear();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: CustomAppBar(
          title: 'Add Vehicle Details',
          actions: [
            IconButton(
              onPressed: () {
                controller.pickImage('numberplate');
              },
              icon: Icon(Icons.document_scanner_outlined),
            ),
          ],
        ),
        floatingActionButton: Obx(() {
          return controller.isLoading.value
              ? CircularProgressIndicator()
              : CommonButton(
                width: 300,
                height: 50,
                text: 'Submit Vehicle',
                onTap: () async {
                  final plate =
                      controller.numberPlateController.text
                          .trim()
                          .toUpperCase();

                  // Check empty
                  if (plate.isEmpty) {
                    SnackbarUtil.showError(
                      'Error',
                      'Please enter the vehicle number',
                    );
                    return;
                  } else if (controller.ownerNameController.text.isEmpty) {
                    SnackbarUtil.showError(
                      'Error',
                      'Please enter the owner name',
                    );
                    return;
                  } else if (controller.mobileNumberController.text.isEmpty) {
                    SnackbarUtil.showError(
                      'Error',
                      'Please enter the mobile number',
                    );
                    return;
                  } else if (controller.mobileNumberController.text.length !=
                      10) {
                    SnackbarUtil.showError(
                      'Error',
                      'Please enter valid mobile number',
                    );
                    return;
                  } else if (controller.chassisNumberController.text.isEmpty) {
                    SnackbarUtil.showError(
                      'Error',
                      'Please enter the chassis number',
                    );
                    return;
                  } else if (controller.noteController.text.isEmpty) {
                    SnackbarUtil.showError('Error', 'Please enter the note');
                    return;
                  } else if (controller.selectedValue.value == null) {
                    SnackbarUtil.showError('Error', 'Please select the key');
                    return;
                  }
                  else if(controller.selectedServices.isEmpty) {
                    SnackbarUtil.showError(
                        'Error', 'Please select the services');
                    return;
                  }
                  else if(controller.isOtherSelected.value  && controller.otherServiceController.text.isEmpty)
                    {
                      SnackbarUtil.showError(
                          'Error', 'Please enter the other service');

                    }


                  else if (controller.rcFrontPhoto.value == null &&
                      controller.rcFrontPhotoUrl.value == "") {
                    SnackbarUtil.showError(
                      'Error',
                      'Please upload rc front photo',
                    );
                    return;
                  } else if (controller.rcBackPhoto.value == null &&
                      controller.rcBackPhotoUrl.value == "") {
                    SnackbarUtil.showError(
                      'Error',
                      'Please upload rc back photo',
                    );
                    return;
                  } else if (controller.vehiclePhoto.value == null &&
                      controller.vehiclePhotoUrl.value == "") {
                    SnackbarUtil.showError(
                      'Error',
                      'Please upload vehicle photo',
                    );
                    return;
                  } else if (controller.idCardFrontPhoto.value == null &&
                      controller.idCardFrontPhotoUrl.value == "") {
                    SnackbarUtil.showError(
                      'Error',
                      'Please upload id card front photo',
                    );
                    return;
                  } else if (controller.idCardBackPhoto.value == null &&
                      controller.idCardBackPhotoUrl.value == "") {
                    SnackbarUtil.showError(
                      'Error',
                      'Please upload id card back photo',
                    );
                    return;
                  }

                  // Check format
                  final isValid = controller.numberPlatePatterns.any(
                    (pattern) => pattern.hasMatch(plate),
                  );

                  if (!isValid) {
                    SnackbarUtil.showError(
                      'Error',
                      'Please enter a valid vehicle number',
                    );

                    return;
                  }

                  // Call API
                  await controller.addEntry();
                },
              );
        }),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        body: GetBuilder<NumberPlateController>(
          builder: (_) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Scan & Save Vehicle',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(() {
                    final now = controller.currentTime.value;
                    return Text(
                      'Date: ${DateFormat('EEE, dd MMM yyyy hh:mm:ss a').format(now)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    );
                  }),

                  const SizedBox(height: 30),

                  /// Vehicle Number Input
                  TextFormField(
                    controller: controller.numberPlateController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      fillColor: Colors.white,
                      filled: true,
                      hintText: 'Vehicle Number',
                      prefixIcon: Icon(
                        Icons.motorcycle,
                        color: AppColors.primary,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(Icons.search, color: AppColors.primary),
                        onPressed: () {
                          controller.fetchVehicleDetails(
                            controller.numberPlateController.text
                                .trim()
                                .toUpperCase(),
                          );
                        },
                      ),
                    ),
                  ),

                  SizedBox(height: 10),

                  TextFormField(
                    controller: controller.ownerNameController,
                    decoration: InputDecoration(
                      fillColor: Colors.white,
                      filled: true,
                      hintText: 'Owner Name',
                      prefixIcon: Icon(Icons.person, color: AppColors.primary),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  TextFormField(
                    controller: controller.driverNameController,
                    decoration: InputDecoration(
                      fillColor: Colors.white,
                      filled: true,
                      hintText: 'Driver Name',
                      prefixIcon: Icon(Icons.person, color: AppColors.primary),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  TextFormField(
                    maxLength: 10,
                    controller: controller.mobileNumberController,
                    keyboardType: TextInputType.number,

                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      counterText: '',
                      fillColor: Colors.white,
                      filled: true,
                      hintText: 'Mobile Number',
                      prefixIcon: Icon(Icons.phone, color: AppColors.primary),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  TextFormField(
                    controller: controller.chassisNumberController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      fillColor: Colors.white,
                      filled: true,
                      hintText: 'Chassis Number',
                      prefixIcon: Icon(Icons.numbers, color: AppColors.primary),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  TextFormField(
                    controller: controller.noteController,
                    // textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      fillColor: Colors.white,
                      filled: true,
                      hintText: 'Note',
                      prefixIcon: Icon(
                        Icons.note_alt,
                        color: AppColors.primary,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),


                  Obx(() {
                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.key, color: AppColors.primary),
                              SizedBox(width: 12),
                              Text('Key', style: TextStyle(fontSize: 16)),
                            ],
                          ),
                          SizedBox(width: 50),
                          Flexible(
                            child: Row(
                              children: [
                                Flexible(
                                  child: RadioListTile<String>(
                                    value: 'Yes',
                                    groupValue: controller.selectedValue.value,
                                    title: Text(
                                      'Yes',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                    activeColor: AppColors.primary,
                                    onChanged: (value) {
                                      if (value != null) {
                                        controller.selectedValue.value = value;
                                      }
                                    },
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                                Flexible(
                                  child: RadioListTile<String>(
                                    value: 'No',
                                    groupValue: controller.selectedValue.value,
                                    title: Text(
                                      'No',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                    activeColor: AppColors.primary,
                                    onChanged: (value) {
                                      if (value != null) {
                                        controller.selectedValue.value = value;
                                      }
                                    },
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 10),

                  Obx(() {
                  if (controller.isServiceLoading.value) {
                    return const CircularProgressIndicator();
                  }

                  return DropdownSearch<ServiceData>.multiSelection(

                    // REQUIRED in v6 for custom objects
                    compareFn: (ServiceData a, ServiceData b) =>
                    a.vehicleId == b.vehicleId,

                    // REQUIRED: items must be a function
                    items: (String filter, LoadProps? props) {
                      if (filter.isEmpty) {
                        return controller.servicesList.toList();
                      }

                      return controller.servicesList
                          .where((e) =>
                          (e.serviceName ?? '')
                              .toLowerCase()
                              .contains(filter.toLowerCase()))
                          .toList();
                    },

                    selectedItems: controller.selectedServices,

                    itemAsString: (item) => item.serviceName ?? "",

                    decoratorProps: DropDownDecoratorProps(
                      decoration: InputDecoration(
                        fillColor: Colors.white,
                        filled: true,
                        hintText: 'Select Services',
                        prefixIcon: Icon(
                          Icons.miscellaneous_services,
                          color: AppColors.primary,
                        ),
                        border: OutlineInputBorder(

                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    popupProps: PopupPropsMultiSelection.dialog(
                      showSearchBox: true,
                      showSelectedItems: true,

                      //  Decrease dialog height
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.6,
                      ),

                      //  Dialog border radius = 10
                      dialogProps: DialogProps(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),

                      //  Padding from top of search box
                      searchFieldProps: TextFieldProps(
                        padding: const EdgeInsets.only(
                          top: 12,
                          left: 12,
                          right: 12,
                          bottom: 8,
                        ),
                        decoration: InputDecoration(
                          fillColor: Colors.white,
                          filled: true,
                          hintText: 'Search Services',
                          prefixIcon: Icon(
                            Icons.miscellaneous_services,
                            color: AppColors.primary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: AppColors.primary,width: 2),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: AppColors.primary,width: 2),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: AppColors.primary,width: 2),
                          ),

                        ),
                      ),
                    ),



                    onChanged: (List<ServiceData> value) {
                      controller.selectedServices.value = value;

                      // ✅ Detect "Other"
                      controller.isOtherSelected.value =
                          controller.containsOther(value);

                      // Optional: clear text if unchecked
                      if (!controller.isOtherSelected.value) {
                        controller.otherServiceController.clear();
                      }
                    },

                  );
                }),



                  Obx(() {
                    if (!controller.isOtherSelected.value) {
                      return const SizedBox();
                    }

                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: TextFormField(
                        controller: controller.otherServiceController,
                        decoration: InputDecoration(
                          fillColor: Colors.white,
                          filled: true,
                          hintText: 'Other',
                          prefixIcon: Icon(
                            Icons.edit_note,
                            color: AppColors.primary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        validator: (value) {
                          if (controller.isOtherSelected.value &&
                              (value == null || value.isEmpty)) {
                            return "Please enter other service";
                          }
                          return null;
                        },
                      ),
                    );
                  }),



                const SizedBox(height: 24),

                  /// Image Preview
                  Obx(() {
                    return controller.imageFile?.value.path != ''
                        ? Stack(
                          clipBehavior: Clip.none,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                controller.imageFile!.value,
                                height: 200,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              right: -5,
                              top: -10,
                              child: GestureDetector(
                                onTap: () {
                                  controller.imageFile?.value = File('');
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.close,
                                    color: Colors.red,
                                    size: 30,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                        : SizedBox();

                    // GestureDetector(
                    //       onTap: () {
                    //         controller.pickImage();
                    //       },
                    //       child: DottedBorder(
                    //         options: RoundedRectDottedBorderOptions(
                    //           radius: Radius.circular(20),
                    //           dashPattern: [5],
                    //           color: Colors.black,
                    //         ),
                    //         child: Container(
                    //           height: 200,
                    //           width: double.infinity,
                    //           // decoration: BoxDecoration(
                    //           //   borderRadius: BorderRadius.circular(12),
                    //           //   border: Border.all(color: Colors.black,width: 1.5),
                    //           // ),
                    //           alignment: Alignment.center,
                    //           child: Column(
                    //             mainAxisAlignment: MainAxisAlignment.center,
                    //             children: [
                    //               Icon(
                    //                 Icons.add_photo_alternate_rounded,
                    //                 size: 35,
                    //                 color: AppColors.primary,
                    //               ),
                    //               Text(
                    //                 'No Image Selected',
                    //                 style: TextStyle(
                    //                   fontWeight: FontWeight.w500,
                    //                 ),
                    //               ),
                    //             ],
                    //           ),
                    //         ),
                    //       ),
                    //     );
                  }),

                  imagePickerWidget(
                    label: "RC Front Photo",
                    file: controller.rcFrontPhoto,
                    url: controller.rcFrontPhotoUrl,
                    onPick: () => controller.pickImage("rcf"),
                    onRemove: () {
                      controller.rcFrontPhoto.value = null;
                      controller.rcFrontPhotoUrl.value = "";
                    },
                    onView: () {
                      if (controller.rcFrontPhotoUrl.value.isNotEmpty) {
                        viewPhoto(context, controller.rcFrontPhotoUrl.value);
                      } else if (controller.rcFrontPhoto.value != null) {
                        viewPhoto(context, controller.rcFrontPhoto.value!.path);
                      }
                    },
                  ),

                  SizedBox(height: 20),
                  imagePickerWidget(
                    label: "RC Back Photo",
                    file: controller.rcBackPhoto,
                    url: controller.rcBackPhotoUrl,
                    onPick: () => controller.pickImage("rcb"),
                    onRemove: () {
                      controller.rcBackPhoto.value = null;
                      controller.rcBackPhotoUrl.value = "";
                    },
                    onView: () {
                      if (controller.rcBackPhotoUrl.value.isNotEmpty) {
                        viewPhoto(context, controller.rcBackPhotoUrl.value);
                      } else if (controller.rcBackPhoto.value != null) {
                        viewPhoto(context, controller.rcBackPhoto.value!.path);
                      }
                    },
                  ),

                  SizedBox(height: 20),

                  imagePickerWidget(
                    label: "Vehicle Photo",
                    file: controller.vehiclePhoto,
                    url: controller.vehiclePhotoUrl,
                    onPick: () => controller.pickImage("vehicle"),
                    onRemove: () {
                      controller.vehiclePhoto.value = null;
                      controller.vehiclePhotoUrl.value = "";
                    },
                    onView: () {
                      if (controller.vehiclePhotoUrl.value.isNotEmpty) {
                        viewPhoto(context, controller.vehiclePhotoUrl.value);
                      } else if (controller.vehiclePhoto.value != null) {
                        viewPhoto(context, controller.vehiclePhoto.value!.path);
                      }
                    },
                  ),

                  SizedBox(height: 20),

                  imagePickerWidget(
                    label: "ID Card Front Photo",
                    file: controller.idCardFrontPhoto,
                    url: controller.idCardFrontPhotoUrl,
                    onPick: () => controller.pickImage("idcardf"),
                    onRemove: () {
                      controller.idCardFrontPhoto.value = null;
                      controller.idCardFrontPhotoUrl.value = "";
                    },
                    onView: () {
                      if (controller.idCardFrontPhotoUrl.value.isNotEmpty) {
                        viewPhoto(
                          context,
                          controller.idCardFrontPhotoUrl.value,
                        );
                      } else if (controller.idCardFrontPhoto.value != null) {
                        viewPhoto(
                          context,
                          controller.idCardFrontPhoto.value!.path,
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 20),
                  imagePickerWidget(
                    label: "ID Card Back Photo",
                    file: controller.idCardBackPhoto,
                    url: controller.idCardBackPhotoUrl,
                    onPick: () => controller.pickImage("idcardb"),
                    onRemove: () {
                      controller.idCardBackPhoto.value = null;
                      controller.idCardBackPhotoUrl.value = "";
                    },
                    onView: () {
                      if (controller.idCardBackPhotoUrl.value.isNotEmpty) {
                        viewPhoto(context, controller.idCardBackPhotoUrl.value);
                      } else if (controller.idCardBackPhoto.value != null) {
                        viewPhoto(
                          context,
                          controller.idCardBackPhoto.value!.path,
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 70),

                  /// Submit Button
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget imagePickerWidget({
    required String label,
    required Rx<File?> file,
    required RxString url,
    required VoidCallback onPick,
    required VoidCallback onRemove,
    required VoidCallback onView,
  }) {
    return Obx(() {
      final hasLocal = file.value != null && file.value!.path.isNotEmpty;
      final hasNetwork = url.value.isNotEmpty;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),

          // ---------- LOCAL IMAGE ----------
          if (hasLocal)
            Stack(
              clipBehavior: Clip.none,
              children: [
                GestureDetector(
                  onTap: onView,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      file.value!,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: -10,
                  right: -10,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: onRemove,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      radius: 18,
                      child: Icon(Icons.close, color: Colors.red),
                    ),
                  ),
                ),
              ],
            )
          // ---------- NETWORK IMAGE ----------
          else if (hasNetwork)
            Stack(
              clipBehavior: Clip.none,
              children: [
                GestureDetector(
                  onTap: onView,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      url.value,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: -10,
                  right: -10,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: onRemove,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      radius: 18,
                      child: Icon(Icons.close, color: Colors.red),
                    ),
                  ),
                ),
              ],
            )
          // ---------- ADD IMAGE ----------
          else
            GestureDetector(
              onTap: onPick,
              child: DottedBorder(
                options: RoundedRectDottedBorderOptions(
                  dashPattern: [8, 4],
                  strokeWidth: 1.8,
                  radius: Radius.circular(12),
                  color: Colors.grey,
                  padding: EdgeInsets.all(8),
                ),
                child: Container(
                  height: 180,
                  width: double.infinity,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_rounded,
                        color: AppColors.primary,
                        size: 35,
                      ),
                      SizedBox(height: 6),
                      Text(
                        "Select Image",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }

  void viewPhoto(BuildContext context, String image, {bool isNetwork = true}) {
    showImageViewer(
      context,
      isNetwork ? Image.network(image).image : Image.file(File(image)).image,
      swipeDismissible: true,
      doubleTapZoomable: true,
    );
  }
}
