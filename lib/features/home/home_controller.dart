import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_call/app_routes.dart';
import 'package:video_call/service/meeting_service.dart';

class HomeController extends GetxController {
  RxBool isLoading = false.obs;
  RxBool isPermissionGranted = false.obs;
  late MeetingService service;
  final TextEditingController uuidController = TextEditingController();
  final TextEditingController roomNameController = TextEditingController();
  final TextEditingController roomIDController = TextEditingController();

  @override
  void onInit() {
    service = Get.put(MeetingService());
    setupVideoCall(isFromInit: true);
    super.onInit();
  }

  Future<void> setupVideoCall({isFromInit = false}) async {
    isLoading.value = true;

    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();

    if (cameraStatus.isGranted && micStatus.isGranted) {
      if (!isFromInit) {
        Get.snackbar(
          'Permission',
          'Permissions granted successfully',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
      isPermissionGranted.value = true;
    } else {
      isPermissionGranted.value = false;
      if (!isFromInit) {
        Get.snackbar(
          'Permission Required',
          'Camera and microphone permissions are required for video calling',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
    isLoading.value = false;
  }

  Future<void> createRoom(String name, String roomId, String uid) async {
    if (name.trim().isEmpty || roomId.trim().isEmpty || uid.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill all fields',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    Get.back();
    _clearControllers();

    Get.toNamed(
      Routes.callScreen,
      arguments: {
        'name': name.trim(),
        'isCreator': true,
        'roomId': roomId.trim(),
        'uid': uid.trim(),
      },
    );
  }

  Future<void> joinRoom(String roomId, String name, String uid) async {
    if (name.trim().isEmpty || roomId.trim().isEmpty || uid.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill all fields',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;

    try {
      final roomExists = await service.isExistRoom(roomId.trim());
      if (!roomExists) {
        Get.back();
        Get.snackbar(
          'Room Not Found',
          'The room with ID "$roomId" does not exist',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        isLoading.value = false;
        return;
      }

      Get.back();
      _clearControllers();

      Get.toNamed(
        Routes.callScreen,
        arguments: {
          'name': name.trim(),
          'roomId': roomId.trim(),
          'isCreator': false,
          'uid': uid.trim(),
        },
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to join room: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _clearControllers() {
    roomIDController.clear();
    roomNameController.clear();
    uuidController.clear();
  }

  @override
  void onClose() {
    roomIDController.dispose();
    roomNameController.dispose();
    uuidController.dispose();
    super.onClose();
  }
}
