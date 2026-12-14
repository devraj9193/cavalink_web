import 'club_models/events_model.dart';

class DashboardModel {
  bool? status;
  String? message;
  Data? data;

  DashboardModel({this.status, this.message, this.data});

  DashboardModel.fromJson(Map<String, dynamic> json) {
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
  MyEvents? myEvents;
  Notifications? notifications;

  Data({this.myEvents, this.notifications});

  Data.fromJson(Map<String, dynamic> json) {
    myEvents = json['my_events'] != null
        ? MyEvents.fromJson(json['my_events'])
        : null;
    notifications = json['notifications'] != null
        ? Notifications.fromJson(json['notifications'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (myEvents != null) {
      data['my_events'] = myEvents!.toJson();
    }
    if (notifications != null) {
      data['notifications'] = notifications!.toJson();
    }
    return data;
  }
}

class Notifications {
  List<Alerts>? alerts;
  List<Alerts>? guidelines;
  List<Alerts>? news;

  Notifications({this.alerts, this.guidelines, this.news});

  Notifications.fromJson(Map<String, dynamic> json) {
    if (json['alerts'] != null) {
      alerts = <Alerts>[];
      json['alerts'].forEach((v) {
        alerts!.add(Alerts.fromJson(v));
      });
    }
    if (json['guidelines'] != null) {
      guidelines = <Alerts>[];
      json['guidelines'].forEach((v) {
        guidelines!.add(Alerts.fromJson(v));
      });
    }
    if (json['news'] != null) {
      news = <Alerts>[];
      json['news'].forEach((v) {
        news!.add(Alerts.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (alerts != null) {
      data['alerts'] = alerts!.map((v) => v.toJson()).toList();
    }
    if (guidelines != null) {
      data['guidelines'] = guidelines!.map((v) => v.toJson()).toList();
    }
    if (news != null) {
      data['news'] = news!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Alerts {
  int? id;
  String? thumbnail;
  String? title;
  String? type;
  String? comments;
  String? createdAt;
  String? updatedAt;

  Alerts(
      {this.id,
        this.thumbnail,
        this.title,
        this.type,
        this.comments,
        this.createdAt,
        this.updatedAt});

  Alerts.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    thumbnail = json['thumbnail'].toString();
    title = json['title'].toString();
    type = json['type'].toString();
    comments = json['comments'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['thumbnail'] = thumbnail;
    data['title'] = title;
    data['type'] = type;
    data['comments'] = comments;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
