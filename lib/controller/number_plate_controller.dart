import 'dart:async';
import 'dart:io';
import 'package:easy_image_viewer/easy_image_viewer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:numberplatefinder/models/entries_model.dart';
import 'package:numberplatefinder/models/services_model.dart';
import 'package:numberplatefinder/models/vehicle_detail_model.dart';
import 'package:numberplatefinder/services.dart';
import 'package:numberplatefinder/utils/api_urls.dart';
import 'package:numberplatefinder/utils/snackbar_util.dart';
import 'package:open_file/open_file.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as sync;

class NumberPlateController extends GetxController {
  FocusNode searchNode = FocusNode();
  var isLoading = false.obs;
  Rx<File>? imageFile = Rx<File>(File(''));
  Rx<File?> rcFrontPhoto = Rx<File?>(null);
  Rx<File?> rcBackPhoto = Rx<File?>(null);
  Rx<File?> vehiclePhoto = Rx<File?>(null);
  Rx<File?> idCardFrontPhoto = Rx<File?>(null);
  Rx<File?> idCardBackPhoto = Rx<File?>(null);

  List<String> numberPlates = [];
  var entries = <EntryData>[].obs;
  var searchEntriesList = <EntryData>[].obs;
  TextEditingController numberPlateController = TextEditingController();
  TextEditingController locationController = TextEditingController();
  TextEditingController ownerNameController = TextEditingController();
  TextEditingController mobileNumberController = TextEditingController();
  TextEditingController chassisNumberController = TextEditingController();
  TextEditingController driverNameController = TextEditingController();
  TextEditingController noteController = TextEditingController();

  RxString rcFrontPhotoUrl = "".obs;
  RxString rcBackPhotoUrl = "".obs;
  RxString vehiclePhotoUrl = "".obs;
  RxString idCardFrontPhotoUrl = "".obs;
  RxString idCardBackPhotoUrl = "".obs;

  var currentTime = DateTime.now().obs;

  List<String> items = ['Yes', 'No'];

  var selectedValue = Rxn<String>();


  RxList<ServiceData> servicesList = <ServiceData>[].obs;
  RxList<ServiceData> selectedServices = <ServiceData>[].obs;
  var isServiceLoading = false.obs;


  // 👇 For "Other"
  RxBool isOtherSelected = false.obs;
  TextEditingController otherServiceController = TextEditingController();

  // Helper
  bool containsOther(List<ServiceData> list) {
    return list.any((e) => e.serviceName == 'Other');
  }


  @override
  Future<void> onInit() async {
    await getEntries();
    fetchAllServices();

    Timer.periodic(Duration(seconds: 1), (timer) {
      currentTime.value = DateTime.now();
    });
    // TODO: implement onInit
    super.onInit();
  }

  final List<RegExp> numberPlatePatterns = [
    // Support for newer 5-digit ending number plates
    RegExp(r'^[A-Z]{2}[0-9]{1,2}[A-Z]{1,4}[0-9]{5}$'),

    // Standard (No spaces or special chars): GJ01AB1234
    RegExp(r'^[A-Z]{2}[0-9]{1,2}[A-Z]{1,4}[0-9]{3,4}$'),

    // Standard (No spaces or special chars): GJ01AB1234
    RegExp(r'^[A-Z]{2}[0-9]{1,2}[A-Z]{1,4}[0-9]{3,4}$'),

    // With spaces: GJ 01 AB 1234
    RegExp(r'^[A-Z]{2}\s?[0-9]{1,2}\s?[A-Z]{1,4}\s?[0-9]{3,4}$'),
    RegExp(r'^[A-Z]{2}?[0-9]{1,2}\s?[A-Z]{1,4}\s?[0-9]{3,4}$'),
    RegExp(r'^[A-Z]{2}\s?[0-9]{1,2}?[A-Z]{1,4}\s?[0-9]{3,4}$'),
    RegExp(r'^[A-Z]{2}\s?[0-9]{1,2}\s?[A-Z]{1,4}?[0-9]{3,4}$'),

    // With hyphens: GJ-01-AB-1234
    RegExp(r'^[A-Z]{2}-[0-9]{1,2}-[A-Z]{1,4}-[0-9]{3,4}$'),

    // Bike short format: GJ1AB1234 or GJ01AB123
    RegExp(r'^[A-Z]{2}[0-9]{1,2}[A-Z]{1,4}[0-9]{2,4}$'),
    RegExp(r'^[A-Z]{2}?[0-9]{1,2}\s?[A-Z]{1,4}\s?[0-9]{2,4}$'),
    RegExp(r'^[A-Z]{2}\s?[0-9]{1,2}?[A-Z]{1,4}\s?[0-9]{2,4}$'),
    RegExp(r'^[A-Z]{2}\s?[0-9]{1,2}\s?[A-Z]{1,4}?[0-9]{2,4}$'),

    // Temporary plates: TEMP123456 or TR1234
    RegExp(r'^(TEMP|TR)[0-9]{3,6}$'),

    // Govt vehicles: GJ01G1234
    RegExp(r'^[A-Z]{2}[0-9]{1,2}G[0-9]{3,4}$'),

    // Diplomatic: 22CD1234
    RegExp(r'^22CD[0-9]{4}$'),

    // Diplomatic: 22BH1234A
    RegExp(r'^22[A-Z]{2}[0-9]{3,4}[A-Z]?$'),

    // Military: 123456A or 12345A
    RegExp(r'^[0-9]{5,6}[A-Z]$'),

    // Old-style two-wheeler: GJ01M1234 (single middle letter)
    RegExp(r'^[A-Z]{2}[0-9]{1,2}[A-Z]{1}[0-9]{3,4}$'),
  ];

  // Future<void> pickImage() async {
  //   final picked = await ImagePicker().pickImage(source: ImageSource.camera);
  //   if (picked != null) {
  //     imageFile?.value = File(picked.path);
  //     numberPlates.clear();
  //     update();
  //     await scanForNumberPlates(imageFile!.value);
  //   }
  // }

  void viewPhoto(BuildContext context, image) {
    showImageViewer(
      context,
      Image.network(image).image,
      swipeDismissible: true,
      doubleTapZoomable: true,
    );
  }

  Future<void> pickImage(String type) async {
    print('bsdlkafjak;lsdf');
    final picked = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 20,
    );

    if (picked == null) return;

    File img = File(picked.path);

    if (type == 'numberplate') {
      imageFile?.value = img;
      numberPlates.clear();
      update();
      await scanForNumberPlates(imageFile!.value);
    } else if (type == "rcf") {
      rcFrontPhoto.value = img;
    } else if (type == "rcb") {
      rcBackPhoto.value = img;
    }  else if (type == "vehicle") {
      vehiclePhoto.value = img;
    } else if (type == "idcardf") {
      idCardFrontPhoto.value = img;
    } else if (type == "idcardb") {
      idCardBackPhoto.value = img;
    }

    update(); // if using GetBuilder
  }

  Future<void> scanForNumberPlates(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final recognizedText = await textRecognizer.processImage(inputImage);

    List<String> allLines = [];
    String? firstValidPlate;

    // Step 1: Process individual lines
    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        String rawText = line.text.toUpperCase().replaceAll(
          RegExp(r'[^A-Z0-9]'),
          '',
        );
        String cleaned = replaceZerosWithQ(rawText.replaceAll('IND', ''));

        allLines.add(cleaned);

        for (final pattern in numberPlatePatterns) {
          if (pattern.hasMatch(cleaned)) {
            firstValidPlate = cleaned;
            break;
          }
        }
        if (firstValidPlate != null) break;
      }
      if (firstValidPlate != null) break;
    }

    // Step 2: Combine lines only if no match found yet
    if (firstValidPlate == null && allLines.length > 1) {
      for (int i = 0; i < allLines.length - 1; i++) {
        String combined2 = replaceZerosWithQ(allLines[i] + allLines[i + 1]);
        print('2-----$combined2');
        for (final pattern in numberPlatePatterns) {
          if (pattern.hasMatch(combined2)) {
            firstValidPlate = combined2;
            break;
          }
        }
        if (firstValidPlate != null) break;

        if (i + 2 < allLines.length) {
          String combined3 = replaceZerosWithQ(
            allLines[i] + allLines[i + 1] + allLines[i + 2],
          );
          print('3-----$combined3');
          for (final pattern in numberPlatePatterns) {
            if (pattern.hasMatch(combined3)) {
              firstValidPlate = combined3;
              break;
            }
          }
          if (firstValidPlate != null) break;
        }
      }
    }

    // Step 3: Use the first valid detected plate
    if (firstValidPlate != null) {
      numberPlates = [firstValidPlate];
      numberPlateController.text = firstValidPlate;

      //  Auto-load details from backend
      await fetchVehicleDetails(firstValidPlate);
    } else {
      SnackbarUtil.showError(
        'Error',
        'Unable to scan vehicle number please enter manually or try again',
        seconds: 4,
      );
    }

    update();
    await textRecognizer.close();
  }

  String replaceZerosWithQ(String input) {
    if (input.length != 10) return input;

    List<String> chars = input.split('');
    final indicesToCheck = [0, 1, 4, 5];
    final indicesToCheck1 = [2, 3, 6, 7, 8, 9];

    for (int i in indicesToCheck) {
      if (chars[i] == '0') {
        chars[i] = 'Q';
      } else if (chars[i] == '1') {
        chars[i] = 'I';
      } else if (chars[i] == '2') {
        chars[i] = 'Z';
      } else if (chars[i] == '8') {
        chars[i] = 'B';
      }
    }
    for (int i in indicesToCheck1) {
      if (chars[i] == 'Z') {
        chars[i] = '4';
      } else if (chars[i] == 'O') {
        chars[i] = '0';
      }
    }

    return chars.join('');
  }

  Future<void> outEntry(String numberPlate) async {
    try {
      isLoading.value = true;

      final getData = await ApiService.post(
        ApiUrls.outEntry + numberPlate.trim(),
        {},
      );

      if (getData != null) {
        SnackbarUtil.showSuccess('Success', 'Vehicle OUT Successfully');

        await getEntries();
      } else {
        await getEntries();
      }
    } catch (e) {
      if (kDebugMode) {
        print("Exception: $e");
      }
    } finally {
      isLoading.value = false;
    }
  }




  Future<void> fetchVehicleDetails(String vehicleNumber) async {
    try {
      final response = await ApiService.get(
        ApiUrls.vehicleDetails + vehicleNumber.trim(),
      );

      if (response != null &&
          response["success"] == true &&
          response["data"] != null) {
        var data = response["data"];
        VehicleDetailData vehicleDetailData = VehicleDetailData.fromJson(data);

        ownerNameController.text = vehicleDetailData.ownerName ?? "";
        mobileNumberController.text = vehicleDetailData.mobile ?? "";
        chassisNumberController.text = vehicleDetailData.chassisNumber ?? "";
        rcFrontPhotoUrl.value = vehicleDetailData.rcFrontPhotoUrl ?? "";
        rcBackPhotoUrl.value = vehicleDetailData.rcBackPhotoUrl ?? "";
        vehiclePhotoUrl.value = vehicleDetailData.vehiclePhotoUrl ?? "";
        idCardFrontPhotoUrl.value = vehicleDetailData.idCardFrontPhotoUrl ?? "";
        idCardBackPhotoUrl.value = vehicleDetailData.idCardBackPhotoUrl ?? "";
        driverNameController.clear();
      }
    } catch (e) {
      if (kDebugMode) {
        print("Vehicle details fetch error: $e");
      }
    }
  }

  Future<void> fetchAllServices() async {
    try {
      isServiceLoading.value = true;

      final response = await ApiService.get(ApiUrls.allServices);

      if (response != null &&
          response["success"] == true &&
          response["data"] != null) {

        ServicesModel servicesModel = ServicesModel.fromJson(response);

        servicesList.clear();
        servicesList.assignAll(servicesModel.data ?? []);

// ✅ Add "Other" as last option (avoid duplicates)
        if (!servicesList.any((e) => e.serviceName == 'Other')) {
          servicesList.add(
            ServiceData(
              vehicleId: -1, // unique fake id
              serviceName: 'Other',
            ),
          );
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Services fetch error: $e");
      }
    } finally {
      isServiceLoading.value = false;
    }
  }


  Future<void> addEntry() async {
    try {
      isLoading.value = true;

      final body = {
        "vehicleNumber": numberPlateController.text.trim(),
        "location": locationController.text.trim(),
        "key": selectedValue.value?.toLowerCase() == 'yes',
        "ownerName": ownerNameController.text.trim(),
        "mobile": mobileNumberController.text.trim(),
        "chassisNumber": chassisNumberController.text.trim(),
        "driverName": driverNameController.text.trim(),
        "note": noteController.text.trim(),

        // ✅ SERVICES
        "serviceIds": getSelectedServiceIds(),

        // ✅ OTHER SERVICE (only when selected)
        "otherService": isOtherSelected.value
            ? otherServiceController.text.trim()
            : null,
      };

      final response = await ApiService.multipartPost(
        url: ApiUrls.inEntry,
        data: body,
        rcFrontPhoto: rcFrontPhoto.value,
        rcBackPhoto: rcBackPhoto.value,
        vehiclePhoto: vehiclePhoto.value,
        idCardFrontPhoto: idCardFrontPhoto.value,
        idCardBackPhoto: idCardBackPhoto.value,
      );

      if (response != null) {
        // ===============================
        // CLEAR FORM
        // ===============================
        numberPlateController.clear();
        locationController.clear();
        ownerNameController.clear();
        mobileNumberController.clear();
        chassisNumberController.clear();
        driverNameController.clear();
        noteController.clear();
        otherServiceController.clear();

        selectedValue.value = null;
        selectedServices.clear();
        isOtherSelected.value = false;

        rcFrontPhoto.value = null;
        rcBackPhoto.value = null;
        vehiclePhoto.value = null;
        idCardFrontPhoto.value = null;
        idCardBackPhoto.value = null;

        rcFrontPhotoUrl.value = "";
        rcBackPhotoUrl.value = "";
        vehiclePhotoUrl.value = "";
        idCardFrontPhotoUrl.value = "";
        idCardBackPhotoUrl.value = "";
        selectedServices.clear();


        SnackbarUtil.showSuccess(
          'Success',
          'Vehicle IN Successfully',
        );

        Navigator.pop(Get.context!);

        await getEntries();
      }
    } catch (e) {
      if (kDebugMode) {
        print("addEntry Exception: $e");
      }
      SnackbarUtil.showError(
        'Error',
        'Failed to add vehicle entry',
      );
    } finally {
      isLoading.value = false;
    }
  }

  List<int> getSelectedServiceIds() {
    final ids = selectedServices
        .where((e) => e.vehicleId != null)
        .map((e) => e.vehicleId!)
        .toList();

    // Add -1 for "Other"
    if (isOtherSelected.value) {
      ids.add(-1);
    }

    return ids;
  }


  Future<void> getEntries() async {
    try {
      isLoading(true);
      final getData = await ApiService.get(ApiUrls.entries);
      if (getData != null) {
        entries.value = EntriesModel.fromJson(getData).data ?? [];
        searchEntriesList.clear();
        searchEntriesList.addAll(entries);
      }
    } catch (e) {
      if (kDebugMode) {
        print("Exception: $e");
      }
    } finally {
      isLoading(false);
    }
  }

  //local search
  Future<void> searchEntries(String numberPlate) async {
    try {
      searchEntriesList = <EntryData>[].obs;

      isLoading.value = true;
      if (numberPlate.isNotEmpty) {
        for (var element in entries) {
          if (element.vehicleNumber?.contains(numberPlate.toUpperCase()) ??
              false) {
            searchEntriesList.add(element);
          }
        }
      } else {
        searchEntriesList.clear();
        searchEntriesList.addAll(entries);
      }
    } catch (e) {
      if (kDebugMode) {
        print("Exception: $e");
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> exportEntriesToExcel() async {
    var storagePermission = await Permission.storage.request();
    var manageStoragePermission =
        await Permission.manageExternalStorage.request();

    if (storagePermission.isGranted || manageStoragePermission.isGranted) {
      final workbook = sync.Workbook();
      final sheet = workbook.worksheets[0];
      sheet.name = 'Vehicle Entries';

      // Set column widths
      sheet.setColumnWidthInPixels(1, 50); // ID
      sheet.setColumnWidthInPixels(2, 100); // Vehicle Number
      sheet.setColumnWidthInPixels(3, 150); // In Time
      sheet.setColumnWidthInPixels(4, 150); // Out Time
      sheet.setColumnWidthInPixels(5, 150); // location
      sheet.setColumnWidthInPixels(6, 50); // key
      sheet.setColumnWidthInPixels(7, 150);
      sheet.setColumnWidthInPixels(8, 150);
      sheet.setColumnWidthInPixels(9, 150);

      // Add headers
      // Get header cells
      final cellStyle = workbook.styles.add('headerStyle');
      cellStyle.bold = true;

      // Set header text with bold style
      sheet.getRangeByName('A1').cellStyle = cellStyle;
      sheet.getRangeByName('A1').setText('ID');

      sheet.getRangeByName('B1').cellStyle = cellStyle;
      sheet.getRangeByName('B1').setText('Vehicle Number');

      sheet.getRangeByName('C1').cellStyle = cellStyle;
      sheet.getRangeByName('C1').setText('In Time');

      sheet.getRangeByName('D1').cellStyle = cellStyle;
      sheet.getRangeByName('D1').setText('Out Time');

      sheet.getRangeByName('E1').cellStyle = cellStyle;
      sheet.getRangeByName('E1').setText('Location');

      sheet.getRangeByName('F1').cellStyle = cellStyle;
      sheet.getRangeByName('F1').setText('Key');

      sheet.getRangeByName('G1').cellStyle = cellStyle;
      sheet.getRangeByName('G1').setText('Owner Name');

      sheet.getRangeByName('H1').cellStyle = cellStyle;
      sheet.getRangeByName('H1').setText('Mobile Number');

      sheet.getRangeByName('I1').cellStyle = cellStyle;
      sheet.getRangeByName('I1').setText('Chassis Number');

      // Add data rows
      int rowIndex = 2;
      for (var entry in entries) {
        sheet.getRangeByName('A$rowIndex').setText(entry.id?.toString() ?? '');
        sheet.getRangeByName('B$rowIndex').setText(entry.vehicleNumber ?? '');
        sheet
            .getRangeByName('C$rowIndex')
            .setText(
              DateFormat(
                'dd-MM-yyyy HH:mm:ss',
              ).format(DateTime.parse(entry.inTime ?? '')),
            );
        sheet
            .getRangeByName('D$rowIndex')
            .setText(
              entry.outTime == null
                  ? ''
                  : DateFormat(
                    'dd-MM-yyyy HH:mm:ss',
                  ).format(DateTime.parse(entry.outTime ?? '')),
            );
        sheet
            .getRangeByName('E$rowIndex')
            .setText(
              (entry.location == '0' || entry.location == null)
                  ? ''
                  : entry.location,
            );
        sheet
            .getRangeByName('F$rowIndex')
            .setText(entry.key == null || entry.key == false ? 'No' : 'Yes');
        sheet.getRangeByName('G$rowIndex').setText(entry.ownerName ?? '');
        sheet.getRangeByName('H$rowIndex').setText(entry.mobile ?? '');
        sheet.getRangeByName('I$rowIndex').setText(entry.chassisNumber ?? '');

        rowIndex++;
      }

      // Save file
      final List<int> bytes = workbook.saveAsStream();
      workbook.dispose();

      final fileName =
          'Vehicle_Entries_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx';
      final directory = Directory('/storage/emulated/0/Download');
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);

      print('Excel saved to: ${file.path}');
      SnackbarUtil.showInfo('Saved', "Excel saved to ${file.path}");

      OpenFile.open(file.path);
    } else {
      print('Storage permission not granted.');
      openAppSettings();
    }
  }
}
