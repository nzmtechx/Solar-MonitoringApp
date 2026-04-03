class OmTicketModel {
  final String id;
  final String permitNo;
  final String plantId;
  final String type;
  final String title;
  final String description;
  final String actionTaken;
  final String assignedTo;
  final String status;
  final String date;
  final String createdBy;

  OmTicketModel({
    required this.id,
    required this.permitNo,
    required this.plantId,
    required this.type,
    required this.title,
    required this.description,
    required this.actionTaken,
    required this.assignedTo,
    required this.status,
    required this.date,
    required this.createdBy,
  });

  factory OmTicketModel.fromMap(Map<String, dynamic> map, String id) {
    return OmTicketModel(
      id: id,
      permitNo: map['permitNo'] ?? '',
      plantId: map['plantId'] ?? '',
      type: map['type'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      actionTaken: map['actionTaken'] ?? '',
      assignedTo: map['assignedTo'] ?? '',
      status: map['status'] ?? 'Open',
      date: map['date'] ?? '',
      createdBy: map['createdBy'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'permitNo': permitNo,
      'plantId': plantId,
      'type': type,
      'title': title,
      'description': description,
      'actionTaken': actionTaken,
      'assignedTo': assignedTo,
      'status': status,
      'date': date,
      'createdBy': createdBy,
    };
  }
}