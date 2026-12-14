class ClubRidersModel {
  bool? status;
  String? message;
  Data? data;

  ClubRidersModel({this.status, this.message, this.data});

  ClubRidersModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'].toString();
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  List<ClubRider>? rider;

  Data({this.rider});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['rider'] != null) {
      rider = <ClubRider>[];
      json['rider'].forEach((v) {
        rider!.add(ClubRider.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (rider != null) {
      data['rider'] = rider!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ClubRider {
  int? clubId;
  int? riderId;
  String? name;
  String? efiId;
  String? dateOfBirth;
  String? gender;

  ClubRider(
      {this.clubId,
        this.riderId,
        this.name,
        this.efiId,
        this.dateOfBirth,
        this.gender});

  ClubRider.fromJson(Map<String, dynamic> json) {
    clubId = json['club_id'];
    riderId = json['rider_id'];
    name = json['name'].toString();
    efiId = json['efi_id'].toString();
    dateOfBirth = json['date_of_birth'].toString();
    gender = json['gender'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['club_id'] = clubId;
    data['rider_id'] = riderId;
    data['name'] = name;
    data['efi_id'] = efiId;
    data['date_of_birth'] = dateOfBirth;
    data['gender'] = gender;
    return data;
  }
}
