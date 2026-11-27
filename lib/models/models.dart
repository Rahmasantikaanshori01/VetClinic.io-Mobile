class Pet {
  final String id;
  final String name;
  final String type;
  final String breed;
  final String age;
  final double weight;
  final String condition;
  final String? microchip;
  final String? notes;

  const Pet({
    required this.id,
    required this.name,
    required this.type,
    required this.breed,
    required this.age,
    required this.weight,
    required this.condition,
    this.microchip,
    this.notes,
  });
}

class Clinic {
  final String name;
  final String place;
  final String open;
  final String services;
  final String tone;
  final String address;
  final String phone;
  final double rating;

  const Clinic({
    required this.name,
    required this.place,
    required this.open,
    required this.services,
    required this.tone,
    required this.address,
    required this.phone,
    this.rating = 4.9,
  });
}

class Booking {
  final String bookingNumber;
  final String date;
  final String time;
  final String clinicName;
  final String petName;
  final String serviceName;
  final String status;
  final String price;

  const Booking({
    required this.bookingNumber,
    required this.date,
    required this.time,
    required this.clinicName,
    required this.petName,
    required this.serviceName,
    required this.status,
    required this.price,
  });
}

class QueueItem {
  final String queueNumber;
  final String currentlyServing;
  final int estimatedWaitMinutes;
  final String clinicName;
  final String petName;
  final String serviceName;
  final String date;
  final String time;

  const QueueItem({
    required this.queueNumber,
    required this.currentlyServing,
    required this.estimatedWaitMinutes,
    required this.clinicName,
    required this.petName,
    required this.serviceName,
    required this.date,
    required this.time,
  });
}

class MedicalRecord {
  final String date;
  final String title;
  final String clinicName;
  final String status;
  final String complaints;
  final String examination;
  final String diagnosis;
  final String treatment;
  final String instructions;
  final String doctorName;

  const MedicalRecord({
    required this.date,
    required this.title,
    required this.clinicName,
    required this.status,
    required this.complaints,
    required this.examination,
    required this.diagnosis,
    required this.treatment,
    required this.instructions,
    required this.doctorName,
  });
}

class Vaccine {
  final String name;
  final String date;
  final String clinicName;
  final bool isCompleted;
  final String? nextDueDate;

  const Vaccine({
    required this.name,
    required this.date,
    required this.clinicName,
    this.isCompleted = true,
    this.nextDueDate,
  });
}

class Prescription {
  final String name;
  final String dosage;
  final String instruction;
  final String clinicName;
  final String status;
  final bool isReady;

  const Prescription({
    required this.name,
    required this.dosage,
    required this.instruction,
    required this.clinicName,
    required this.status,
    this.isReady = true,
  });
}

class FollowUp {
  final String title;
  final String date;
  final String clinicName;
  final String notes;
  final bool isCompleted;

  const FollowUp({
    required this.title,
    required this.date,
    required this.clinicName,
    required this.notes,
    this.isCompleted = false,
  });
}

class PaymentInvoice {
  final String invoiceNumber;
  final String clinicName;
  final String petName;
  final String date;
  final String time;
  final String amount;
  final String status;
  final String service;
  final String method;

  const PaymentInvoice({
    required this.invoiceNumber,
    required this.clinicName,
    required this.petName,
    required this.date,
    required this.time,
    required this.amount,
    required this.status,
    required this.service,
    required this.method,
  });
}

class NotificationItem {
  final String title;
  final String body;
  final String time;
  final String category;
  final bool isRead;

  const NotificationItem({
    required this.title,
    required this.body,
    required this.time,
    required this.category,
    this.isRead = false,
  });
}

class AIMessage {
  final String content;
  final bool isUser;
  final String timestamp;

  const AIMessage({
    required this.content,
    required this.isUser,
    required this.timestamp,
  });
}

class UserProfile {
  final String name;
  final String email;
  final String phone;
  final String address;
  final int petCount;
  final int visitCount;
  final int recordCount;

  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    this.petCount = 2,
    this.visitCount = 12,
    this.recordCount = 8,
  });
}
