class EntriesModel {
  List<EntryData>? data;
  String? message;
  bool? success;

  EntriesModel({this.data, this.message, this.success});

  EntriesModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <EntryData>[];
      json['data'].forEach((v) {
        data!.add(EntryData.fromJson(v));
      });
    }
    message = json['message'];
    success = json['success'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    data['success'] = success;
    return data;
  }
}

class EntryData {
  int? id;
  String? vehicleNumber;
  String? ownerName;
  String? mobile;
  String? chassisNumber;
  String? location;
  bool? key;
  String? inTime;
  String? outTime;
  String? createdAt;
  String? updatedAt;
  String? rcFrontPhoto;
  String? rcBackPhoto;
  String? vehiclePhoto;
  String? idCardFrontPhoto;
  String? idCardBackPhoto;
  String? driverName;
  String? note;
  List<Services>? services;
  String? otherService;

  EntryData(
      {this.id,
        this.vehicleNumber,
        this.ownerName,
        this.mobile,
        this.chassisNumber,
        this.location,
        this.key,
        this.inTime,
        this.outTime,
        this.createdAt,
        this.updatedAt,
        this.rcFrontPhoto,
        this.rcBackPhoto,
        this.vehiclePhoto,
        this.idCardFrontPhoto,
        this.idCardBackPhoto,
        this.driverName,
        this.note,
        this.services,
        this.otherService});

  EntryData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    vehicleNumber = json['vehicleNumber'];
    ownerName = json['ownerName'];
    mobile = json['mobile'];
    chassisNumber = json['chassisNumber'];
    location = json['location'];
    key = json['key'];
    inTime = json['inTime'];
    outTime = json['outTime'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    rcFrontPhoto = json['rcFrontPhoto'];
    rcBackPhoto = json['rcBackPhoto'];
    vehiclePhoto = json['vehiclePhoto'];
    idCardFrontPhoto = json['idCardFrontPhoto'];
    idCardBackPhoto = json['idCardBackPhoto'];
    driverName = json['driverName'];
    note = json['note'];
    if (json['services'] != null) {
      services = <Services>[];
      json['services'].forEach((v) {
        services!.add(Services.fromJson(v));
      });
    }
    otherService = json['otherService'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['vehicleNumber'] = vehicleNumber;
    data['ownerName'] = ownerName;
    data['mobile'] = mobile;
    data['chassisNumber'] = chassisNumber;
    data['location'] = location;
    data['key'] = key;
    data['inTime'] = inTime;
    data['outTime'] = outTime;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['rcFrontPhoto'] = rcFrontPhoto;
    data['rcBackPhoto'] = rcBackPhoto;
    data['vehiclePhoto'] = vehiclePhoto;
    data['idCardFrontPhoto'] = idCardFrontPhoto;
    data['idCardBackPhoto'] = idCardBackPhoto;
    data['driverName'] = driverName;
    data['note'] = note;
    if (services != null) {
      data['services'] = services!.map((v) => v.toJson()).toList();
    }
    data['otherService'] = otherService;
    return data;
  }
}

class Services {
  int? vehicleId;
  String? serviceName;

  Services({this.vehicleId, this.serviceName});

  Services.fromJson(Map<String, dynamic> json) {
    vehicleId = json['vehicleId'];
    serviceName = json['serviceName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['vehicleId'] = vehicleId;
    data['serviceName'] = serviceName;
    return data;
  }
}
