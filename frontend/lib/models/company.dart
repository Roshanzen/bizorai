class Company {
  final int id;
  final int owner;
  final String ownerEmail;
  final String ownerName;
  final String name;
  final String description;
  final String industry;
  final String targetCustomer;
  final String businessModel;
  final String goals;
  final String status;
  final String createdAt;
  final String updatedAt;

  Company({
    required this.id,
    required this.owner,
    required this.ownerEmail,
    required this.ownerName,
    required this.name,
    required this.description,
    required this.industry,
    required this.targetCustomer,
    required this.businessModel,
    required this.goals,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      owner: json['owner'] is int ? json['owner'] : int.tryParse(json['owner'].toString()) ?? 0,
      ownerEmail: json['owner_email']?.toString() ?? '',
      ownerName: json['owner_name']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      industry: json['industry']?.toString() ?? '',
      targetCustomer: json['target_customer']?.toString() ?? '',
      businessModel: json['business_model']?.toString() ?? '',
      goals: json['goals']?.toString() ?? '',
      status: json['status']?.toString() ?? 'active',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner': owner,
      'owner_email': ownerEmail,
      'owner_name': ownerName,
      'name': name,
      'description': description,
      'industry': industry,
      'target_customer': targetCustomer,
      'business_model': businessModel,
      'goals': goals,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
