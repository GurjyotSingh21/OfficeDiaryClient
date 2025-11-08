class Employee {
  final int id;
  final String name;
  final String role;
  final String email;
  final String? imageUrl;
  final String status;
  final String phoneNumber;

  Employee({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    this.imageUrl,
    required this.status,
    required this.phoneNumber,
  });

  // Factory method to create Employee from JSON
  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      role: json['role'] ?? 'N/A',
      email: json['email'] ?? '',
      imageUrl: json['profilepic'],
      status: json['status'] ?? 'Inactive',
      phoneNumber: json['phoneNumber'] ?? 'N/A',
    );
  }

  // Convert Employee to JSON (useful if sending data back to server)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'email': email,
      'profilepic': imageUrl,
      'status': status,
      'phoneNumber': phoneNumber,
    };
  }

  // Helper: check if employee is blocked
  bool get isBlocked => status.toLowerCase() == 'blocked';
}
