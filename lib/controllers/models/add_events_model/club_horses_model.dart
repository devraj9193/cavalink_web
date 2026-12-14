class ClubHorsesModel {
  bool? status;
  String? message;
  Data? data;

  ClubHorsesModel({this.status, this.message, this.data});

  ClubHorsesModel.fromJson(Map<String, dynamic> json) {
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
  List<ClubHorses>? horses;

  Data({this.horses});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['horses'] != null) {
      horses = <ClubHorses>[];
      json['horses'].forEach((v) {
        horses!.add(ClubHorses.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (horses != null) {
      data['horses'] = horses!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ClubHorses {
  int? clubId;
  int? horseId;
  String? name;
  String? efiId;
  String? dateOfBirth;
  String? gender;
  String? color;

  ClubHorses(
      {this.clubId,
        this.horseId,
        this.name,
        this.efiId,
        this.dateOfBirth,
        this.gender,
        this.color});

  ClubHorses.fromJson(Map<String, dynamic> json) {
    clubId = json['club_id'];
    horseId = json['horse_id'];
    name = json['name'].toString();
    efiId = json['efi_id'].toString();
    dateOfBirth = json['date_of_birth'].toString();
    gender = json['gender'].toString();
    color = json['color'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['club_id'] = clubId;
    data['horse_id'] = horseId;
    data['name'] = name;
    data['efi_id'] = efiId;
    data['date_of_birth'] = dateOfBirth;
    data['gender'] = gender;
    data['color'] = color;
    return data;
  }
}
