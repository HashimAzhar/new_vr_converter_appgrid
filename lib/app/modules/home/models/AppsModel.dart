import 'dart:io';

class AppsModel {
  String? ad;
  String? link;

  AppsModel({
    this.ad,
    this.link,
  });

  AppsModel.fromJson(Map<String, dynamic> json) {
    ad = json['Ad'];
    link = Platform.isAndroid ? json['Link'] : json['Linkios'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['Ad'] = ad;
    if (Platform.isAndroid) {
      data['Link'] = link;
    } else {
      data["Linkios"] = link;
    }

    return data;
  }
}
