import 'package:get/get.dart';

class DiaryController extends GetxController {
  final refreshCounter = 0.obs;

  void triggerRefresh() => refreshCounter.value++;
}
