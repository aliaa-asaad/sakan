import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import '../../../core/app_config.dart';
import 'applicant_model.dart';

class ApplicantRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _col =>
      _db.collection(AppConfig.applicantsCollection);

  // --- Lazy loading with pagination ---
  Future<(List<ApplicantModel>, DocumentSnapshot?)> getApplicants({
    DocumentSnapshot? startAfter,
    String? gender,
    String? status,
    String? search,
    int limit = AppConfig.pageSize,
  }) async {
    Query query = _col.orderBy('createdAt', descending: true);

    if (gender != null && gender != 'all') {
      query = query.where('gender', isEqualTo: gender);
    }
    if (status != null && status != 'all') {
      query = query.where('status', isEqualTo: status);
    }

    query = query.limit(limit);
    if (startAfter != null) query = query.startAfterDocument(startAfter);

    final snap = await query.get();
    final docs = snap.docs.map((d) => ApplicantModel.fromFirestore(d)).toList();

    // Client-side name search (Firestore limitation)
    final filtered = search != null && search.isNotEmpty
        ? docs.where((a) => a.fullName.contains(search)).toList()
        : docs;

    final lastDoc = snap.docs.isNotEmpty ? snap.docs.last : null;
    return (filtered, lastDoc);
  }

  // --- Track by code ---
  Future<ApplicantModel?> getByTrackingCode(String code) async {
    final snap = await _col
        .where('trackingCode', isEqualTo: code.toUpperCase())
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return ApplicantModel.fromFirestore(snap.docs.first);
  }

  // --- Create ---
  Future<String> createApplicant(ApplicantModel applicant) async {
    final ref = await _col.add(applicant.toMap());
    return applicant.trackingCode;
  }

  // --- Update ---
  Future<void> updateApplicant(
      String id, Map<String, dynamic> data) async {
    await _col.doc(id).update(data);
  }

  // --- Delete ---
  Future<void> deleteApplicant(String id) async {
    await _col.doc(id).delete();
  }

  // --- Stats ---
  Future<Map<String, int>> getDashboardStats() async {
    final snap = await _col.get();
    int total = snap.docs.length;
    int male = 0, female = 0, pending = 0, reviewing = 0, matched = 0;

    for (final doc in snap.docs) {
      final d = doc.data() as Map<String, dynamic>;
      if (d['gender'] == 'male') male++;
      if (d['gender'] == 'female') female++;
      if (d['status'] == 'pending') pending++;
      if (d['status'] == 'reviewing') reviewing++;
      if (d['status'] == 'matched') matched++;
    }

    return {
      'total': total,
      'male': male,
      'female': female,
      'pending': pending,
      'reviewing': reviewing,
      'matched': matched,
    };
  }

  // --- Stats by city ---
  Future<Map<String, int>> getStatsByCity() async {
    final snap = await _col.get();
    final Map<String, int> cities = {};
    for (final doc in snap.docs) {
      final city = (doc.data() as Map)['city'] as String? ?? 'أخرى';
      cities[city] = (cities[city] ?? 0) + 1;
    }
    final sorted = Map.fromEntries(
      cities.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
    return sorted;
  }

  // --- CSV Import (WriteBatch) ---
  Stream<(int, int)> importFromCsv(String csvData,
      {void Function(int done, int total)? onProgress}) async* {
    final rows = const CsvToListConverter(eol: '\n').convert(csvData);
    if (rows.isEmpty) return;

    final headers = rows.first.map((h) => h.toString().trim()).toList();
    final dataRows = rows.skip(1).toList();
    final total = dataRows.length;
    int done = 0;

    // Process in batches of 499
    for (int i = 0; i < dataRows.length; i += AppConfig.batchSize) {
      final batch = _db.batch();
      final chunk = dataRows.sublist(
        i,
        (i + AppConfig.batchSize).clamp(0, dataRows.length),
      );

      for (final row in chunk) {
        final Map<String, dynamic> map = {};
        for (int j = 0; j < headers.length && j < row.length; j++) {
          map[headers[j]] = row[j].toString().trim();
        }

        // Map CSV columns to model fields
        final applicant = {
          'trackingCode': map['tracking_code'] ??
              map['trackingCode'] ??
              ApplicantModel.generateTrackingCode(),
          'gender': map['gender'] ?? 'male',
          'fullName': map['full_name'] ?? map['fullName'] ?? '',
          'age': int.tryParse(map['age']?.toString() ?? '0') ?? 0,
          'city': map['city'] ?? '',
          'nationality': map['nationality'] ?? 'سعودي',
          'educationLevel': map['education_level'] ?? map['educationLevel'] ?? '',
          'occupation': map['occupation'] ?? '',
          'maritalStatus': map['marital_status'] ?? map['maritalStatus'] ?? 'أعزب',
          'hasChildren': map['has_children'] == 'true' || map['has_children'] == '1',
          'phoneNumber': map['phone_number'] ?? map['phoneNumber'] ?? '',
          'aboutMe': map['about_me'] ?? map['aboutMe'],
          'partnerPreferences': map['partner_preferences'] ?? map['partnerPreferences'],
          'status': map['status'] ?? 'pending',
          'adminNotes': null,
          'createdAt': FieldValue.serverTimestamp(),
        };

        final ref = _col.doc();
        batch.set(ref, applicant);
        done++;
      }

      await batch.commit();
      yield (done, total);
    }
  }

  // --- CSV Export ---
  Future<String> exportToCsv({String? gender, String? status}) async {
    Query query = _col.orderBy('createdAt', descending: true);
    if (gender != null && gender != 'all') {
      query = query.where('gender', isEqualTo: gender);
    }
    if (status != null && status != 'all') {
      query = query.where('status', isEqualTo: status);
    }

    final snap = await query.get();
    final applicants = snap.docs.map(ApplicantModel.fromFirestore).toList();

    final headers = [
      'tracking_code', 'gender', 'full_name', 'age', 'city',
      'nationality', 'education_level', 'occupation', 'marital_status',
      'has_children', 'phone_number', 'status', 'created_at',
    ];

    final rows = applicants.map((a) => [
      a.trackingCode, a.gender, a.fullName, a.age, a.city,
      a.nationality, a.educationLevel, a.occupation, a.maritalStatus,
      a.hasChildren.toString(), a.phoneNumber, a.status,
      a.createdAt.toIso8601String(),
    ]).toList();

    return const ListToCsvConverter().convert([headers, ...rows]);
  }
}
