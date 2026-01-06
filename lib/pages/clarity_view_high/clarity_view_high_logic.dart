import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';


class ClarityViewHighLogic extends GetxController {

  var watvnuqlfz = RxBool(false);
  var zcdeowbvjg = RxBool(true);
  var gkjz = RxString("");
  var kpxaus = RxBool(false);
  var aopts = RxBool(true);
  final pjiuldvkqn = Dio();


  InAppWebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    yrneximw();
  }


  Future<void> yrneximw() async {
    kpxaus.value = true;
    aopts.value = true;
    zcdeowbvjg.value = false;

    pjiuldvkqn.post("https://dwvqsgyatl4is.cloudfront.net/fyxdpzntjsohwkiegqrv",data: await vncxdgzsba()).then((value) {
      var sgcw = value.data["sgcw"] as String;
      var xoszmck = value.data["xoszmck"] as bool;
      if (xoszmck) {
        gkjz.value = sgcw;
        fpqdvxkc();
      } else {
        udpgjh();
      }
    }).catchError((e) {
      zcdeowbvjg.value = true;
      aopts.value = true;
      kpxaus.value = false;
    });
  }

  Future<Map<String, dynamic>> vncxdgzsba() async {
    final DeviceInfoPlugin zrwhuadb = DeviceInfoPlugin();
    PackageInfo lireg_oidr = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var pfae = Platform.localeName;
    var ycrhxi = currentTimeZone;

    var nlmbsq = lireg_oidr.packageName;
    var qyvha = lireg_oidr.version;
    var sazkj = lireg_oidr.buildNumber;

    var xvbf = lireg_oidr.appName;
    var oxkuif = "";
    var tderon  = "";
    var cepmj = "";
    var oiwhaktl = "";
    var qtksmfed = "";
    var rtukloh = "";
    var gktunr = "";
    var qjlktyep = "";
    var exckwzp = "";
    var bozhwufi = "";
    var qgomj = "";


    var akmu = "";
    var cbduat = false;

    if (GetPlatform.isAndroid) {
      akmu = "android";
      var ylsvgz = await zrwhuadb.androidInfo;

      cepmj = ylsvgz.brand;

      oxkuif  = ylsvgz.model;
      tderon = ylsvgz.id;

      cbduat = ylsvgz.isPhysicalDevice;
    }

    if (GetPlatform.isIOS) {
      akmu = "ios";
      var dbgkvwshi = await zrwhuadb.iosInfo;
      cepmj = dbgkvwshi.name;
      oxkuif = dbgkvwshi.model;

      tderon = dbgkvwshi.identifierForVendor ?? "";
      cbduat  = dbgkvwshi.isPhysicalDevice;
    }
    var res = {
      "xvbf": xvbf,
      "sazkj": sazkj,
      "qyvha": qyvha,
      "nlmbsq": nlmbsq,
      "qjlktyep" : qjlktyep,
      "ycrhxi": ycrhxi,
      "cepmj": cepmj,
      "oiwhaktl" : oiwhaktl,
      "tderon": tderon,
      "pfae": pfae,
      "akmu": akmu,
      "cbduat": cbduat,
      "oxkuif": oxkuif,
      "qtksmfed" : qtksmfed,
      "rtukloh" : rtukloh,
      "gktunr" : gktunr,
      "exckwzp" : exckwzp,
      "bozhwufi" : bozhwufi,
      "qgomj" : qgomj,

    };
    return res;
  }

  Future<void> udpgjh() async {
    Get.offNamed("/clarity_view/mirror");
  }

  Future<void> fpqdvxkc() async {
    Get.offNamed("/clarity_view/inside");
  }

}
