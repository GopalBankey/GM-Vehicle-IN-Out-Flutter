import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:numberplatefinder/utils/api_urls.dart';
import 'package:numberplatefinder/utils/snackbar_util.dart';
import 'package:numberplatefinder/views/login_screen.dart';

class ApiService {
  static final storage = GetStorage();

  // -------------------- HEADERS --------------------
  static Map<String, String> _headers() {
    String? token = storage.read("accessToken");

    return {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  // -------------------- LOGOUT USER --------------------
  static void logoutUser() {
    storage.remove('accessToken');
    storage.remove('refreshToken');
    storage.remove('isLoggedIn');

    SnackbarUtil.showError("Session Expired", "Please login again");
    Get.offAll(() => LoginScreen());
  }

  // -------------------- REFRESH TOKEN --------------------
  static Future<bool> refreshToken() async {
    try {
      String? refreshToken = storage.read("refreshToken");

      if (refreshToken == null) {
        logoutUser();
        return false;
      }

      final response = await http.post(
        Uri.parse(ApiUrls.refreshToken),
        headers: {"Refresh-Token": refreshToken},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        String newAccess = data["data"]["accessToken"];

        storage.write("accessToken", newAccess);
        return true;
      } else {
        logoutUser();
        return false;
      }
    } catch (e) {
      logoutUser();
      return false;
    }
  }

  // -------------------- GET --------------------
  static Future<dynamic> get(String url) async {
    try {
      final response = await http.get(Uri.parse(url), headers: _headers());

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }

      // TOKEN EXPIRED → REFRESH
      if (response.statusCode == 401 || response.statusCode == 403) {
        bool refreshed = await refreshToken();
        if (refreshed) return get(url);
        logoutUser();
      }

      return null;
    } catch (e) {
      print("GET Error: $e");
      return null;
    }
  }

  // -------------------- POST --------------------
// -------------------- POST --------------------
  static Future<dynamic> post(String url, Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: _headers(),
        body: json.encode(body),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        // decode only when body exists
        return response.body.isNotEmpty ? json.decode(response.body) : {};
      }

      // TOKEN EXPIRED → TRY REFRESH (401 or 403)
      if (response.statusCode == 401 || response.statusCode == 403) {
        bool refreshed = await refreshToken();
        if (refreshed) {
          // Retry with new token
          return post(url, body);
        } else {
          logoutUser();
          return null;
        }
      }

      // Other error — try to decode message safely
      if (response.body.isNotEmpty) {
        final resp = json.decode(response.body);
        SnackbarUtil.showError("Error", resp['message'] ?? 'Something went wrong');
      } else {
        SnackbarUtil.showError("Error", 'Something went wrong');
      }

      return null;
    } catch (e) {
      print("POST Error: $e");
      return null;
    }
  }

  // -------------------- PUT --------------------
  static Future<dynamic> put(String url, Map<String, dynamic> body) async {
    try {
      final response = await http.put(
        Uri.parse(url),
        headers: _headers(),
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        bool refreshed = await refreshToken();
        if (refreshed) return put(url, body);
        logoutUser();
      }

      return null;
    } catch (e) {
      print("PUT Error: $e");
      return null;
    }
  }

  // -------------------- DELETE --------------------
  static Future<dynamic> delete(String url) async {
    try {
      final response = await http.delete(
        Uri.parse(url),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        bool refreshed = await refreshToken();
        if (refreshed) return delete(url);
        logoutUser();
      }

      return null;
    } catch (e) {
      print("DELETE Error: $e");
      return null;
    }
  }

  // -------------------- MULTIPART POST --------------------
  static Future<dynamic> multipartPost({
    required String url,
    required Map<String, dynamic> data,
    File? rcFrontPhoto,
    File? rcBackPhoto,
    File? vehiclePhoto,
    File? idCardFrontPhoto,
    File? idCardBackPhoto,
  }) async {
    Future<dynamic> sendMultipart() async {
      final request = http.MultipartRequest("POST", Uri.parse(url));

      // Add access token
      String? token = storage.read("accessToken");
      if (token != null) {
        request.headers["Authorization"] = "Bearer $token";
      }

      // Attach JSON data
      request.fields["data"] = jsonEncode(data);

      // Attach photos
      if (rcFrontPhoto != null && rcFrontPhoto.path.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath("rcFrontPhoto", rcFrontPhoto.path));
      }   if (rcBackPhoto != null && rcBackPhoto.path.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath("rcBackPhoto", rcBackPhoto.path));
      }
      if (vehiclePhoto != null && vehiclePhoto.path.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath("vehiclePhoto", vehiclePhoto.path));
      }
      if (idCardFrontPhoto != null && idCardFrontPhoto.path.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath("idCardFrontPhoto", idCardFrontPhoto.path));
      }   if (idCardBackPhoto != null && idCardBackPhoto.path.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath("idCardBackPhoto", idCardBackPhoto.path));
      }

      final response = await request.send();
      final respStr = await response.stream.bytesToString();
      final respJson = jsonDecode(respStr);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return respJson;
      }

      // TOKEN EXPIRED → REFRESH
      if (response.statusCode == 401 || response.statusCode == 403) {
        bool refreshed = await refreshToken();
        if (refreshed) return sendMultipart();
        logoutUser();
        return null;
      }

      SnackbarUtil.showError("Error", respJson["message"] ?? "Upload failed");
      return null;
    }

    return sendMultipart();
  }
}
