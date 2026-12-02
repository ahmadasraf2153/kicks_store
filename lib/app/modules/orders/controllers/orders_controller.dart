import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../data/models/order_model.dart';
import '../../../data/services/auth_service.dart';

class OrdersController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final orders = <OrderModel>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;

  final filterTabs = ['Semua', 'Diproses', 'Dikirim', 'Selesai'];
  final selectedTab = 0.obs;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    listenToOrders();
  }

  void listenToOrders() {
    final userId = AuthService.to.currentUserId.value;

    if (userId.isEmpty) {
      isLoading.value = false;
      errorMessage.value = 'Silakan login untuk melihat pesanan.';
      return;
    }

    _subscription = _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen(
          (snapshot) {
            final fetchedOrders = snapshot.docs
                .map((doc) => OrderModel.fromMap(doc.id, doc.data()))
                .toList();

            fetchedOrders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

            orders.assignAll(fetchedOrders);
            isLoading.value = false;
            errorMessage.value = '';
          },
          onError: (error) {
            isLoading.value = false;
            errorMessage.value = 'Gagal memuat riwayat pesanan.';
          },
        );
  }

  void selectTab(int index) {
    selectedTab.value = index;
  }

  List<OrderModel> get filteredOrders {
    if (selectedTab.value == 0) {
      return orders;
    }

    final selectedStatus = filterTabs[selectedTab.value];

    return orders.where((order) => order.status == selectedStatus).toList();
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
