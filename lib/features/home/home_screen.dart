import 'package:flutter/material.dart';
import 'package:get/state_manager.dart';
import 'package:video_call/features/home/home_controller.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Video Call App')),
      body: Center(
        child: Obx(() {
          if (controller.isPermissionGranted.value == false) {
            return ElevatedButton(
              onPressed: () {
                controller.setupVideoCall();
              },
              child: const Text('Setup Video Call'),
            );
          }
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  joinRoom(context);
                },
                child: const Text('Join Room'),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  createRoom(context);
                },
                child: const Text('Create Room'),
              ),
            ],
          );
        }),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add)),
        ],
      ),
    );
  }

  void createRoom(BuildContext context) {
    // Create Dialog Box Where have 2 input filed name and room id and a create button
    showDialog(
      context: context,
      builder: (context) {
        return GetBuilder<HomeController>(
          builder: (controller) {
            return AlertDialog(
              title: const Text('Create Room'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller.roomIDController,
                    decoration: const InputDecoration(hintText: 'Room ID'),
                  ),
                  TextField(
                    controller: controller.uuidController,
                    decoration: const InputDecoration(hintText: 'UUID'),
                  ),
                  TextField(
                    controller: controller.roomNameController,
                    decoration: const InputDecoration(hintText: 'Name'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),
                Obx(
                  () => controller.isLoading.value
                      ? const CircularProgressIndicator()
                      : TextButton(
                          onPressed: () async {
                            await controller.createRoom(
                              controller.roomNameController.text,
                              controller.roomIDController.text,
                              controller.uuidController.text,
                            );

                            // controller.setupVideoCall();
                          },
                          child: const Text('Create'),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void joinRoom(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return GetBuilder<HomeController>(
          builder: (controller) {
            return AlertDialog(
              title: const Text('Join Room'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller.roomIDController,
                    decoration: const InputDecoration(hintText: 'Room ID'),
                  ),
                  TextField(
                    controller: controller.uuidController,
                    decoration: const InputDecoration(hintText: 'UUID'),
                  ),
                  TextField(
                    controller: controller.roomNameController,
                    decoration: const InputDecoration(hintText: 'Name'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),
                Obx(
                  () => controller.isLoading.value
                      ? const CircularProgressIndicator()
                      : TextButton(
                          onPressed: () async {
                            await controller.joinRoom(
                              controller.roomIDController.text,
                              controller.roomNameController.text,
                              controller.uuidController.text,
                            );
                          },
                          child: const Text('Join'),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
