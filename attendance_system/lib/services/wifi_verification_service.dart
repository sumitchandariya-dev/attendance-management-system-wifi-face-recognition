
import 'package:dio/dio.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import '../config/api_config.dart';
import 'api_client.dart';

class WifiVerificationService {
  final Dio _dio = ApiClient.instance.dio;
  final NetworkInfo _networkInfo = NetworkInfo();

  Future<Map<String, String>> getCurrentWifiDetails() async {
    // Android requires location permission to access Wi-Fi SSID.
    final permission = await Permission.locationWhenInUse.request();

    if (!permission.isGranted) {
      if (permission.isPermanentlyDenied) {
        throw Exception(
          'Location permission is permanently denied. '
              'Enable it from Android app settings.',
        );
      }

      throw Exception(
        'Location permission is required to read Wi-Fi details.',
      );
    }

    final ssid = await _networkInfo.getWifiName();
    final deviceIp = await _networkInfo.getWifiIP();
    final gatewayIp = await _networkInfo.getWifiGatewayIP();
    final subnetMask = await _networkInfo.getWifiSubmask();

    // Android may return SSID with quotation marks.
    final cleanSsid = ssid?.replaceAll('"', '').trim();

    if (cleanSsid == null ||
        cleanSsid.isEmpty ||
        cleanSsid == '<unknown ssid>') {
      throw Exception(
        'Could not read the connected Wi-Fi name. '
            'Connect to Wi-Fi and make sure Location is enabled.',
      );
    }

    if (deviceIp == null || deviceIp.trim().isEmpty) {
      throw Exception('Could not retrieve device IP address.');
    }

    if (gatewayIp == null || gatewayIp.trim().isEmpty) {
      throw Exception('Could not retrieve Wi-Fi gateway IP.');
    }

    if (subnetMask == null || subnetMask.trim().isEmpty) {
      throw Exception('Could not retrieve Wi-Fi subnet mask.');
    }

    return {
      'student_wifi_ssid': cleanSsid,
      'device_ip': deviceIp.trim(),
      'gateway_ip': gatewayIp.trim(),
      'subnet_mask': subnetMask.trim(),
    };
  }

  Future<Map<String, dynamic>> verifyCurrentWifi({
    required String sessionId,
  }) async {
    // Automatically retrieve the currently connected Wi-Fi details.
    final wifiDetails = await getCurrentWifiDetails();

    final response = await _dio.post(
      ApiConfig.wifiVerify,
      data: {
        'session_id': sessionId,
        'student_wifi_ssid': wifiDetails['student_wifi_ssid'],
        'device_ip': wifiDetails['device_ip'],
        'gateway_ip': wifiDetails['gateway_ip'],
        'subnet_mask': wifiDetails['subnet_mask'],
      },
    );

    if (response.data is! Map) {
      throw Exception(
        'Invalid response received from Wi-Fi verification API.',
      );
    }

    return {
      ...Map<String, dynamic>.from(response.data as Map),
      'network_details': wifiDetails,
    };
  }
}
