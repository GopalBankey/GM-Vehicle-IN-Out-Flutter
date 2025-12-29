class VehicleDetailModel {
  VehicleDetailData? data;
  String? message;
  bool? success;

  VehicleDetailModel({this.data, this.message, this.success});

  VehicleDetailModel.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? new VehicleDetailData.fromJson(json['data']) : null;
    message = json['message'];
    success = json['success'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['message'] = message;
    data['success'] = success;
    return data;
  }
}

class VehicleDetailData {
  String? vehicleNumber;
  String? ownerName;
  String? mobile;
  String? chassisNumber;
  String? rcFrontPhotoUrl;
  String? rcBackPhotoUrl;
  String? vehiclePhotoUrl;
  String? idCardFrontPhotoUrl;
  String? idCardBackPhotoUrl;
  String? note;

  VehicleDetailData(
      {this.vehicleNumber,
        this.ownerName,
        this.mobile,
        this.chassisNumber,
        this.rcFrontPhotoUrl,
        this.rcBackPhotoUrl,
        this.vehiclePhotoUrl,
        this.idCardFrontPhotoUrl,
        this.idCardBackPhotoUrl,
        this.note
      });

  VehicleDetailData.fromJson(Map<String, dynamic> json) {
    vehicleNumber = json['vehicleNumber'];
    ownerName = json['ownerName'];
    mobile = json['mobile'];
    chassisNumber = json['chassisNumber'];
    rcFrontPhotoUrl = json['rcFrontPhotoUrl'];
    rcBackPhotoUrl = json['rcBackPhotoUrl'];
    vehiclePhotoUrl = json['vehiclePhotoUrl'];
    idCardFrontPhotoUrl = json['idCardFrontPhotoUrl'];
    idCardBackPhotoUrl = json['idCardBackPhotoUrl'];
    note = json['note'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['vehicleNumber'] = vehicleNumber;
    data['ownerName'] = ownerName;
    data['mobile'] = mobile;
    data['chassisNumber'] = chassisNumber;
    data['rcFrontPhotoUrl'] = rcFrontPhotoUrl;
    data['rcBackPhotoUrl'] = rcBackPhotoUrl;
    data['vehiclePhotoUrl'] = vehiclePhotoUrl;
    data['idCardFrontPhotoUrl'] = idCardFrontPhotoUrl;
    data['idCardBackPhotoUrl'] = idCardBackPhotoUrl;
    data['note'] = note;
    return data;
  }
}
