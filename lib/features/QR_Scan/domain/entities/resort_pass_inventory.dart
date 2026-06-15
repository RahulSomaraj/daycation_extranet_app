class ResortPassInventory {
  const ResortPassInventory({
    required this.count,
    required this.items,
  });

  final int count;
  final List<ResortPassItem> items;
}

class ResortPassItem {
  const ResortPassItem({
    required this.id,
    required this.passCode,
    required this.passNumber,
    required this.status,
  });

  final int id;
  final String passCode;
  final int passNumber;
  final String status;
}
