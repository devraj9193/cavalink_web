class ClubAgeGroupsModel {
  bool? status;
  String? message;
  Data? data;

  ClubAgeGroupsModel({this.status, this.message, this.data});

  ClubAgeGroupsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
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
  List<ClubAgeGroups>? agegroups;

  Data({this.agegroups});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['agegroups'] != null) {
      agegroups = <ClubAgeGroups>[];
      json['agegroups'].forEach((v) {
        agegroups!.add(ClubAgeGroups.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (agegroups != null) {
      data['agegroups'] = agegroups!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ClubAgeGroups {
  int? ageGroupId;
  String? ageGroupName;

  ClubAgeGroups({this.ageGroupId, this.ageGroupName});

  ClubAgeGroups.fromJson(Map<String, dynamic> json) {
    ageGroupId = json['age_group_id'];
    ageGroupName = json['age_group_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['age_group_id'] = ageGroupId;
    data['age_group_name'] = ageGroupName;
    return data;
  }
}
