class ClubFencesModel {
  bool? status;
  String? message;
  Data? data;

  ClubFencesModel({this.status, this.message, this.data});

  ClubFencesModel.fromJson(Map<String, dynamic> json) {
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
  List<ClubFences>? fences;

  Data({this.fences});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['fences'] != null) {
      fences = <ClubFences>[];
      json['fences'].forEach((v) {
        fences!.add(ClubFences.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (fences != null) {
      data['fences'] = fences!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ClubFences {
  int? id;
  String? fenceNumber;

  ClubFences({this.id, this.fenceNumber});

  ClubFences.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fenceNumber = json['fence_number'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fence_number'] = fenceNumber;
    return data;
  }
}
