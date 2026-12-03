int? _asInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

int _asIntOrZero(dynamic value) => _asInt(value) ?? 0;

double? _asDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

bool _asBool(dynamic value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is String) {
    final lower = value.toLowerCase();
    if (lower == 'true') return true;
    if (lower == 'false') return false;
  }
  return fallback;
}

String? _asString(dynamic value) {
  if (value == null) return null;
  final s = value.toString();
  return s.isEmpty ? null : s;
}

DateTime? _asDateTime(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

List<String> _asStringList(dynamic value) {
  if (value is List) {
    return value.where((e) => e != null).map((e) => e.toString()).toList();
  }
  return const [];
}

class AdminApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;

  const AdminApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;

  @override
  String toString() {
    if (fieldErrors.isNotEmpty) {
      return '$message (${fieldErrors.values.join(', ')})';
    }
    return message;
  }
}

enum AdminLoadStatus { loading, empty, ready, error }

class AdminViewState<T> {
  final AdminLoadStatus status;
  final T? data;
  final String? errorMessage;
  final bool isUnauthorized;
  final bool isForbidden;

  const AdminViewState._({
    required this.status,
    this.data,
    this.errorMessage,
    this.isUnauthorized = false,
    this.isForbidden = false,
  });

  factory AdminViewState.loading() =>
      const AdminViewState._(status: AdminLoadStatus.loading);

  factory AdminViewState.empty() =>
      const AdminViewState._(status: AdminLoadStatus.empty);

  factory AdminViewState.ready(T data) =>
      AdminViewState._(status: AdminLoadStatus.ready, data: data);

  factory AdminViewState.error(
    String message, {
    bool isUnauthorized = false,
    bool isForbidden = false,
  }) =>
      AdminViewState._(
        status: AdminLoadStatus.error,
        errorMessage: message,
        isUnauthorized: isUnauthorized,
        isForbidden: isForbidden,
      );
}

class PagedResult<T> {
  final List<T> items;
  final int page;
  final int pageSize;
  final int totalItems;
  final int totalPages;

  const PagedResult({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.totalPages,
  });

  bool get isEmpty => items.isEmpty;
  bool get hasNext => page < totalPages;
  bool get hasPrevious => page > 1;
}

class AdminStats {
  final int totalFarmers;
  final int totalAdvisers;
  final int approvedFarmers;
  final int approvedAdvisers;
  final int pendingFarmers;
  final int pendingAdvisers;

  const AdminStats({
    required this.totalFarmers,
    required this.totalAdvisers,
    required this.approvedFarmers,
    required this.approvedAdvisers,
    required this.pendingFarmers,
    required this.pendingAdvisers,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      totalFarmers: _asIntOrZero(json['totalFarmers']),
      totalAdvisers: _asIntOrZero(json['totalAdvisers']),
      approvedFarmers: _asIntOrZero(json['approvedFarmers']),
      approvedAdvisers: _asIntOrZero(json['approvedAdvisers']),
      pendingFarmers: _asIntOrZero(json['pendingFarmers']),
      pendingAdvisers: _asIntOrZero(json['pendingAdvisers']),
    );
  }

  Map<String, dynamic> toJson() => {
        'totalFarmers': totalFarmers,
        'totalAdvisers': totalAdvisers,
        'approvedFarmers': approvedFarmers,
        'approvedAdvisers': approvedAdvisers,
        'pendingFarmers': pendingFarmers,
        'pendingAdvisers': pendingAdvisers,
      };
}

class AdminUser {
  final int id;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? address;
  final String role;
  final bool approved;
  final double? landArea;
  final String? experience;
  final String? specialization;
  final String? groupName;
  final double? latitude;
  final double? longitude;
  final String? profilePicture;
  final String? nid;
  final String? division;
  final String? district;
  final String? upazila;
  final String? village;
  final String? presentAddress;
  final String? bloodGroup;
  final DateTime? createdAt;

  const AdminUser({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
    this.address,
    required this.role,
    required this.approved,
    this.landArea,
    this.experience,
    this.specialization,
    this.groupName,
    this.latitude,
    this.longitude,
    this.profilePicture,
    this.nid,
    this.division,
    this.district,
    this.upazila,
    this.village,
    this.presentAddress,
    this.bloodGroup,
    this.createdAt,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: _asIntOrZero(json['id']),
      name: _asString(json['name']) ?? _asString(json['username']) ?? '',
      email: _asString(json['email']) ?? '',
      phoneNumber: _asString(json['phoneNumber']),
      address: _asString(json['address']),
      role: (_asString(json['role']) ?? 'FARMER').toUpperCase(),
      approved: _asBool(json['approved']),
      landArea: _asDouble(json['landArea']),
      experience: _asString(json['experience']),
      specialization: _asString(json['specialization']),
      groupName: _asString(json['groupName']),
      latitude: _asDouble(json['latitude']),
      longitude: _asDouble(json['longitude']),
      profilePicture: _asString(json['profilePicture']),
      nid: _asString(json['nid']),
      division: _asString(json['division']),
      district: _asString(json['district']),
      upazila: _asString(json['upazila']),
      village: _asString(json['village']),
      presentAddress: _asString(json['presentAddress']),
      bloodGroup: _asString(json['bloodGroup']),
      createdAt: _asDateTime(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phoneNumber': phoneNumber,
        'address': address,
        'role': role,
        'approved': approved,
        'landArea': landArea,
        'experience': experience,
        'specialization': specialization,
        'groupName': groupName,
        'latitude': latitude,
        'longitude': longitude,
        'profilePicture': profilePicture,
        'nid': nid,
        'division': division,
        'district': district,
        'upazila': upazila,
        'village': village,
        'presentAddress': presentAddress,
        'bloodGroup': bloodGroup,
        'createdAt': createdAt?.toIso8601String(),
      };
}

class AdminCreateUserRequest {
  final String name;
  final String email;
  final String password;
  final String? phoneNumber;
  final String? address;
  final String? division;
  final String? district;
  final String? upazila;
  final String? village;
  final String role;
  final double? landArea;
  final String? experience;
  final String? specialization;
  final String? groupName;
  final double? latitude;
  final double? longitude;

  const AdminCreateUserRequest({
    required this.name,
    required this.email,
    required this.password,
    this.phoneNumber,
    this.address,
    this.division,
    this.district,
    this.upazila,
    this.village,
    this.role = 'FARMER',
    this.landArea,
    this.experience,
    this.specialization,
    this.groupName,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
      'role': role.toUpperCase(),
    };
    void putIfNotEmpty(String key, String? value) {
      if (value != null && value.trim().isNotEmpty) {
        map[key] = value.trim();
      }
    }

    putIfNotEmpty('phoneNumber', phoneNumber);
    putIfNotEmpty('address', address);
    putIfNotEmpty('division', division);
    putIfNotEmpty('district', district);
    putIfNotEmpty('upazila', upazila);
    putIfNotEmpty('village', village);
    putIfNotEmpty('experience', experience);
    putIfNotEmpty('specialization', specialization);
    putIfNotEmpty('groupName', groupName);
    if (landArea != null) map['landArea'] = landArea;
    if (latitude != null) map['latitude'] = latitude;
    if (longitude != null) map['longitude'] = longitude;
    return map;
  }
}

class PasswordResetResult {
  final int userId;
  final String email;
  final String temporaryPassword;

  const PasswordResetResult({
    required this.userId,
    required this.email,
    required this.temporaryPassword,
  });

  factory PasswordResetResult.fromJson(Map<String, dynamic> json) {
    return PasswordResetResult(
      userId: _asIntOrZero(json['userId']),
      email: _asString(json['email']) ?? '',
      temporaryPassword: _asString(json['temporaryPassword']) ?? '',
    );
  }
}

class AdminConsultation {
  final int id;
  final int? farmerId;
  final String? farmerName;
  final String? farmerPhone;
  final int? adviserId;
  final String? adviserName;
  final int? cropId;
  final String? cropName;
  final String? landName;
  final String? subject;
  final String? message;
  final List<String> images;
  final String? status;
  final String? reply;
  final DateTime? repliedAt;
  final DateTime? seenAt;
  final DateTime? createdAt;

  const AdminConsultation({
    required this.id,
    this.farmerId,
    this.farmerName,
    this.farmerPhone,
    this.adviserId,
    this.adviserName,
    this.cropId,
    this.cropName,
    this.landName,
    this.subject,
    this.message,
    this.images = const [],
    this.status,
    this.reply,
    this.repliedAt,
    this.seenAt,
    this.createdAt,
  });

  factory AdminConsultation.fromJson(Map<String, dynamic> json) {
    return AdminConsultation(
      id: _asIntOrZero(json['id']),
      farmerId: _asInt(json['farmerId']),
      farmerName: _asString(json['farmerName']),
      farmerPhone: _asString(json['farmerPhone']),
      adviserId: _asInt(json['adviserId']),
      adviserName: _asString(json['adviserName']),
      cropId: _asInt(json['cropId']),
      cropName: _asString(json['cropName']),
      landName: _asString(json['landName']),
      subject: _asString(json['subject']),
      message: _asString(json['message']),
      images: _asStringList(json['images']),
      status: _asString(json['status']),
      reply: _asString(json['reply']),
      repliedAt: _asDateTime(json['repliedAt']),
      seenAt: _asDateTime(json['seenAt']),
      createdAt: _asDateTime(json['createdAt']),
    );
  }
}

class AdviserDetail {
  final AdminUser adviser;
  final List<AdminConsultation> consultations;

  const AdviserDetail({
    required this.adviser,
    required this.consultations,
  });

  factory AdviserDetail.fromJson(Map<String, dynamic> json) {
    final adviserJson = json['adviser'] is Map<String, dynamic>
        ? json['adviser'] as Map<String, dynamic>
        : <String, dynamic>{};
    final rawConsultations = json['consultations'];
    final consultations = rawConsultations is List
        ? rawConsultations
            .whereType<Map<String, dynamic>>()
            .map(AdminConsultation.fromJson)
            .toList()
        : <AdminConsultation>[];
    return AdviserDetail(
      adviser: AdminUser.fromJson(adviserJson),
      consultations: consultations,
    );
  }
}

class AdminSoilNode {
  final int id;
  final String deviceId;
  final String? label;
  final int? landId;
  final String? landName;
  final int sortOrder;
  final DateTime? createdAt;
  final int? ownerId;
  final String? ownerName;
  final String? ownerPhone;
  final String? ownerRole;

  const AdminSoilNode({
    required this.id,
    required this.deviceId,
    this.label,
    this.landId,
    this.landName,
    this.sortOrder = 0,
    this.createdAt,
    this.ownerId,
    this.ownerName,
    this.ownerPhone,
    this.ownerRole,
  });

  factory AdminSoilNode.fromJson(Map<String, dynamic> json) {
    return AdminSoilNode(
      id: _asIntOrZero(json['id']),
      deviceId: _asString(json['deviceId']) ?? '',
      label: _asString(json['label']),
      landId: _asInt(json['landId']),
      landName: _asString(json['landName']),
      sortOrder: _asIntOrZero(json['sortOrder']),
      createdAt: _asDateTime(json['createdAt']),
      ownerId: _asInt(json['ownerId']),
      ownerName: _asString(json['ownerName']),
      ownerPhone: _asString(json['ownerPhone']),
      ownerRole: _asString(json['ownerRole']),
    );
  }
}

class ContactMessage {
  final int id;
  final String name;
  final String email;
  final String subject;
  final String message;
  final bool read;
  final DateTime? createdAt;

  const ContactMessage({
    required this.id,
    required this.name,
    required this.email,
    required this.subject,
    required this.message,
    required this.read,
    this.createdAt,
  });

  factory ContactMessage.fromJson(Map<String, dynamic> json) {
    return ContactMessage(
      id: _asIntOrZero(json['id']),
      name: _asString(json['name']) ?? '',
      email: _asString(json['email']) ?? '',
      subject: _asString(json['subject']) ?? '',
      message: _asString(json['message']) ?? '',
      read: _asBool(json['read']),
      createdAt: _asDateTime(json['createdAt']),
    );
  }
}

class AdminNewsItem {
  final int id;
  final String categoryBn;
  final String categoryEn;
  final String textBn;
  final String textEn;
  final String? color;
  final int sortOrder;
  final bool active;
  final DateTime? updatedAt;

  const AdminNewsItem({
    required this.id,
    required this.categoryBn,
    required this.categoryEn,
    required this.textBn,
    required this.textEn,
    this.color,
    this.sortOrder = 0,
    this.active = true,
    this.updatedAt,
  });

  factory AdminNewsItem.fromJson(Map<String, dynamic> json) {
    return AdminNewsItem(
      id: _asIntOrZero(json['id']),
      categoryBn: _asString(json['categoryBn']) ?? '',
      categoryEn: _asString(json['categoryEn']) ?? '',
      textBn: _asString(json['textBn']) ?? '',
      textEn: _asString(json['textEn']) ?? '',
      color: _asString(json['color']),
      sortOrder: _asIntOrZero(json['sortOrder']),
      active: _asBool(json['active'], fallback: true),
      updatedAt: _asDateTime(json['updatedAt']),
    );
  }
}

class AdminNewsRequest {
  final String categoryBn;
  final String categoryEn;
  final String textBn;
  final String textEn;
  final String? color;
  final int? sortOrder;
  final bool? active;

  const AdminNewsRequest({
    required this.categoryBn,
    required this.categoryEn,
    required this.textBn,
    required this.textEn,
    this.color,
    this.sortOrder,
    this.active,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'categoryBn': categoryBn.trim(),
      'categoryEn': categoryEn.trim(),
      'textBn': textBn.trim(),
      'textEn': textEn.trim(),
    };
    if (color != null && color!.trim().isNotEmpty) {
      map['color'] = color!.trim();
    }
    if (sortOrder != null) map['sortOrder'] = sortOrder;
    if (active != null) map['active'] = active;
    return map;
  }
}


class UpdateProfileRequest {
  final String name;
  final String? phoneNumber;
  final String? address;
  final String? experience;
  final String? specialization;

  const UpdateProfileRequest({
    required this.name,
    this.phoneNumber,
    this.address,
    this.experience,
    this.specialization,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name.trim(),
    };
    void putIfNotEmpty(String key, String? value) {
      if (value != null && value.trim().isNotEmpty) {
        map[key] = value.trim();
      }
    }

    putIfNotEmpty('phoneNumber', phoneNumber);
    putIfNotEmpty('address', address);
    putIfNotEmpty('experience', experience);
    putIfNotEmpty('specialization', specialization);
    return map;
  }
}

class UpdateProfileDetailsRequest {
  final String? nid;
  final String? division;
  final String? district;
  final String? upazila;
  final String? village;
  final String? presentAddress;
  final String? bloodGroup;

  const UpdateProfileDetailsRequest({
    this.nid,
    this.division,
    this.district,
    this.upazila,
    this.village,
    this.presentAddress,
    this.bloodGroup,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    void putIfNotEmpty(String key, String? value) {
      if (value != null && value.trim().isNotEmpty) {
        map[key] = value.trim();
      }
    }

    putIfNotEmpty('nid', nid);
    putIfNotEmpty('division', division);
    putIfNotEmpty('district', district);
    putIfNotEmpty('upazila', upazila);
    putIfNotEmpty('village', village);
    putIfNotEmpty('presentAddress', presentAddress);
    putIfNotEmpty('bloodGroup', bloodGroup);
    return map;
  }
}
