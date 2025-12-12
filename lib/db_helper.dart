// lib/db_helper.dart
import 'package:cloud_firestore/cloud_firestore.dart';

/// Model sederhana untuk laporan
class ReportModel {
  String? id; // id Firestore (nullable saat baru dibuat)
  final String title;
  final String description;
  final String reporterEmail;
  final String photoPath; // path lokal/file uri atau URL (dari image_picker)
  final double latitude;
  final double longitude;
  final String status; // "pending" atau "done"
  final Timestamp createdAt;

  ReportModel({
    this.id,
    required this.title,
    required this.description,
    required this.reporterEmail,
    required this.photoPath,
    required this.latitude,
    required this.longitude,
    this.status = 'pending',
    Timestamp? createdAt,
  }) : createdAt = createdAt ?? Timestamp.now();

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'reporterEmail': reporterEmail,
    'photoPath': photoPath,
    'latitude': latitude,
    'longitude': longitude,
    'status': status,
    'createdAt': createdAt,
  };

  factory ReportModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReportModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      reporterEmail: data['reporterEmail'] ?? '',
      photoPath: data['photoPath'] ?? '',
      latitude: (data['latitude'] ?? 0).toDouble(),
      longitude: (data['longitude'] ?? 0).toDouble(),
      status: data['status'] ?? 'pending',
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }
}

/// Service sederhana untuk Firestore
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collectionName = 'reports';

  // Insert new report
  Future<void> addReport(ReportModel report) async {
    await _firestore.collection(collectionName).add(report.toMap());
  }

  // Stream all reports (Mahasiswa 3 akan pakai ini)
  Stream<List<ReportModel>> streamReports() {
    return _firestore
        .collection(collectionName)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => ReportModel.fromDoc(d)).toList());
  }

  // Update report status / data (Mahasiswa 4)
  Future<void> updateReport(String id, Map<String, dynamic> data) async {
    await _firestore.collection(collectionName).doc(id).update(data);
  }

  // Delete (Mahasiswa 4)
  Future<void> deleteReport(String id) async {
    await _firestore.collection(collectionName).doc(id).delete();
  }
}
