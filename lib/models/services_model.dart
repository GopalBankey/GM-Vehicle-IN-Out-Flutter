class ServicesModel {
  List<ServiceData>? data;
  String? message;
  bool? success;

  ServicesModel({this.data, this.message, this.success});

  ServicesModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <ServiceData>[];
      json['data'].forEach((v) {
        data!.add(ServiceData.fromJson(v));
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

class ServiceData {
  int? vehicleId;
  String? serviceName;

  ServiceData({this.vehicleId, this.serviceName});

  ServiceData.fromJson(Map<String, dynamic> json) {
    vehicleId = json['vehicleId'];
    serviceName = json['serviceName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['vehicleId'] = vehicleId;
    data['serviceName'] = serviceName;
    return data;
  }

  @override
  String toString() => serviceName ?? '';


  // 🔴 REQUIRED for dropdown_search
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ServiceData && other.vehicleId == vehicleId;

  @override
  int get hashCode => vehicleId.hashCode;
}
