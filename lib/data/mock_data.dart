import '../models/models.dart';

class MockData {
  static UserProfile userProfile = const UserProfile(
    name: 'Rahma Santika',
    email: 'rahma@email.com',
    phone: '0812 3456 7890',
    address: 'Jl. Contoh No. 12, Kebayoran Baru, Jakarta Selatan',
    petCount: 2,
    visitCount: 12,
    recordCount: 8,
  );

  static List<Pet> pets = [
    const Pet(
      id: 'pet-1',
      name: 'Mochi',
      type: 'Kucing',
      breed: 'Persia',
      age: '2 tahun',
      weight: 3.2,
      condition: 'Sehat',
      microchip: 'CHIP-982104-ID',
      notes: 'Suka makanan basah rasa tuna, agak sensitif terhadap suara keras.',
    ),
    const Pet(
      id: 'pet-2',
      name: 'Chiko',
      type: 'Anjing',
      breed: 'Beagle',
      age: '1 tahun',
      weight: 7.8,
      condition: 'Aktif',
      microchip: 'CHIP-771923-ID',
      notes: 'Vaksin lengkap, ramah terhadap hewan lain.',
    ),
  ];

  static List<Clinic> clinics = [
    const Clinic(
      name: 'Klinik Satwa Sejahtera',
      place: 'Kebayoran Baru · 1,2 km',
      open: 'Buka sampai 20.00',
      services: 'Konsultasi · Vaksinasi',
      tone: 'sage',
      address: 'Jl. Contoh No. 12, Jakarta Selatan',
      phone: '021-555-0182 · chat tersedia',
    ),
    const Clinic(
      name: 'Klinik Hewan PawCare',
      place: 'Tebet · 2,8 km',
      open: 'Buka sampai 21.00',
      services: 'Konsultasi · Grooming',
      tone: 'peach',
      address: 'Jl. Tebet Barat Dalam No. 45, Jakarta Selatan',
      phone: '021-555-0199',
    ),
    const Clinic(
      name: 'VetPlus Pet Clinic',
      place: 'Pancoran · 4,1 km',
      open: 'Buka besok 08.00',
      services: 'Konsultasi · Laboratorium',
      tone: 'lavender',
      address: 'Jl. MT Haryono Kav. 88, Jakarta Selatan',
      phone: '021-555-0210',
    ),
  ];

  static Booking activeBooking = const Booking(
    bookingNumber: 'VTC-120925',
    date: '12 November 2025',
    time: '09.00',
    clinicName: 'Klinik Satwa Sejahtera',
    petName: 'Mochi',
    serviceName: 'Konsultasi Umum',
    status: 'Dikonfirmasi',
    price: 'Rp 100.000',
  );

  static QueueItem activeQueue = const QueueItem(
    queueNumber: 'A01',
    currentlyServing: 'A07',
    estimatedWaitMinutes: 15,
    clinicName: 'Klinik Satwa Sejahtera',
    petName: 'Mochi',
    serviceName: 'Konsultasi Umum',
    date: '12 November 2025',
    time: '09.00',
  );

  static List<MedicalRecord> medicalRecords = [
    const MedicalRecord(
      date: '12 Nov 2025',
      title: 'Pemeriksaan Rutin',
      clinicName: 'Klinik Satwa Sejahtera',
      status: 'Selesai',
      complaints: 'Nafsu makan berkurang dan terlihat lebih pasif sejak dua hari.',
      examination: 'Suhu dan pernapasan normal. Terdapat iritasi ringan pada saluran pencernaan.',
      diagnosis: 'Gangguan pencernaan ringan.',
      treatment: 'Pemeriksaan fisik dan pemberian terapi suportif.',
      instructions: 'Berikan obat setelah makan dan pantau selama 3 hari. Kembali bila kondisi memburuk.',
      doctorName: 'drh. Sari',
    ),
    const MedicalRecord(
      date: '5 Sep 2025',
      title: 'Vaksinasi Rabies',
      clinicName: 'Klinik Hewan PawCare',
      status: 'Selesai',
      complaints: 'Jadwal suntik vaksin tahunan.',
      examination: 'Kondisi fisik prima, berat badan ideal, suhu 38.2°C.',
      diagnosis: 'Hewan sehat, layak vaksin.',
      treatment: 'Pemberian vaksin Rabisin 1 dosis SC.',
      instructions: 'Jangan dimandikan selama 7 hari setelah vaksinasi.',
      doctorName: 'drh. Andi',
    ),
    const MedicalRecord(
      date: '20 Jun 2025',
      title: 'Pemeriksaan Demam',
      clinicName: 'VetPlus Pet Clinic',
      status: 'Selesai',
      complaints: 'Hidung kering dan badan terasa hangat.',
      examination: 'Suhu 39.5°C, hidrasi baik.',
      diagnosis: 'Febris susp. infeksi virus ringan.',
      treatment: 'Injeksi antipiretik dan vitamin.',
      instructions: 'Istirahat cukup dan jaga kehangatan kandang.',
      doctorName: 'drh. Hendra',
    ),
  ];

  static List<Vaccine> vaccines = [
    const Vaccine(
      name: 'Rabies',
      date: '5 Sep 2025',
      clinicName: 'PawCare',
      isCompleted: true,
      nextDueDate: '20 November 2025',
    ),
    const Vaccine(
      name: 'FVRCP Booster',
      date: '14 Mar 2025',
      clinicName: 'Satwa Sejahtera',
      isCompleted: true,
      nextDueDate: '14 Mar 2026',
    ),
  ];

  static List<Prescription> prescriptions = [
    const Prescription(
      name: 'Amoxicillin Drop 15ml',
      dosage: '1x sehari 0.5ml setelah makan',
      instruction: 'Habiskan selama 5 hari berturut-turut',
      clinicName: 'Klinik Satwa Sejahtera',
      status: 'Siap diambil di apotek',
      isReady: true,
    ),
    const Prescription(
      name: 'Tetes Telinga Otic Clean',
      dosage: '2x sehari 2 tetes',
      instruction: 'Gunakan pagi dan malam setelah telinga dibersihkan',
      clinicName: 'PawCare',
      status: 'Selesai',
      isReady: true,
    ),
  ];

  static List<FollowUp> followUps = [
    const FollowUp(
      title: 'Kontrol Saluran Cerna',
      date: '19 November 2025',
      clinicName: 'Klinik Satwa Sejahtera',
      notes: 'Pemeriksaan lanjutan jika nafsu makan belum pulih.',
      isCompleted: false,
    ),
    const FollowUp(
      title: 'Pengecekan Telinga Sembuh',
      date: '12 September 2025',
      clinicName: 'PawCare',
      notes: 'Evaluasi kebersihan liang telinga.',
      isCompleted: true,
    ),
  ];

  static List<PaymentInvoice> invoices = [
    const PaymentInvoice(
      invoiceNumber: 'INV/VTC/1125/0089',
      clinicName: 'Klinik Satwa Sejahtera',
      petName: 'Mochi',
      date: '12 Nov 2025',
      time: '09.30 WIB',
      amount: 'Rp 285.000',
      status: 'Belum dibayar',
      service: 'Konsultasi Umum + Terapi Obat',
      method: 'QRIS',
    ),
    const PaymentInvoice(
      invoiceNumber: 'INV/VTC/0925/0042',
      clinicName: 'Klinik Hewan PawCare',
      petName: 'Mochi',
      date: '5 Sep 2025',
      time: '10.42 WIB',
      amount: 'Rp 250.000',
      status: 'Dibayar',
      service: 'Vaksinasi Rabies',
      method: 'QRIS',
    ),
  ];

  static List<NotificationItem> notifications = [
    const NotificationItem(
      title: 'Janji Temu Dikonfirmasi',
      body: 'Jadwal kunjungan Mochi pada 12 Nov 2025 jam 09.00 di Klinik Satwa Sejahtera sudah terkonfirmasi.',
      time: '10 menit lalu',
      category: 'Booking',
      isRead: false,
    ),
    const NotificationItem(
      title: 'Pengingat Vaksin Rabies',
      body: 'Jadwal vaksinasi rabies tahunan Mochi berikutnya dalam 8 hari.',
      time: '2 jam lalu',
      category: 'Kesehatan',
      isRead: false,
    ),
    const NotificationItem(
      title: 'Tagihan Pembayaran Tersedia',
      body: 'Invoice INV/VTC/1125/0089 sebesar Rp 285.000 siap dibayar via QRIS.',
      time: '1 hari lalu',
      category: 'Pembayaran',
      isRead: true,
    ),
  ];
}
