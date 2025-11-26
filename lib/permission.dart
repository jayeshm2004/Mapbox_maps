import 'package:permission_handler/permission_handler.dart';
class LocationPermission{
  Future<bool> getPermission() async{
    var status=await Permission.location.request();
    return status==PermissionStatus.granted;
  }
}