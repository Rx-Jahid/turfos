import '../models/customer_model.dart';

class CustomerRepository {
  final List<CustomerModel> _customers = [
    const CustomerModel(
      id: 'c1',
      name: 'রাকিব হোসেন',
      phone: '01711-XXXXXX',
      totalBookings: 24,
      totalPaid: 61500,
      totalDiscount: 3450,
      discountBookingsCount: 9,
      due: 1300,
      rank: 1,
      isRegular: true,
    ),
    const CustomerModel(
      id: 'c2',
      name: 'সাব্বির আহমেদ',
      phone: '01822-XXXXXX',
      totalBookings: 19,
      totalPaid: 47200,
      totalDiscount: 1500,
      discountBookingsCount: 4,
      due: 1500,
      rank: 2,
      isRegular: true,
    ),
    const CustomerModel(
      id: 'c3',
      name: 'ইমরান খান',
      phone: '01933-XXXXXX',
      totalBookings: 15,
      totalPaid: 36800,
      totalDiscount: 2000,
      discountBookingsCount: 5,
      due: 0,
      rank: 3,
      isRegular: true,
    ),
    const CustomerModel(
      id: 'c4',
      name: 'তানভীর রহমান',
      phone: '01644-XXXXXX',
      totalBookings: 9,
      totalPaid: 22100,
      totalDiscount: 500,
      discountBookingsCount: 2,
      due: 1300,
      rank: 4,
      isRegular: false,
    ),
    const CustomerModel(
      id: 'c5',
      name: 'শাকিল মিয়া',
      phone: '01555-XXXXXX',
      totalBookings: 2,
      totalPaid: 5500,
      totalDiscount: 0,
      discountBookingsCount: 0,
      due: 1500,
      rank: 5,
      isRegular: false,
    ),
  ];

  List<CustomerModel> getCustomers() => List.unmodifiable(_customers);

  CustomerModel? getById(String id) {
    try {
      return _customers.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}
