class AnnouncementModel {
  final int? idPengumuman;
  final String? title;
  final String? description;
  final DateTime? tanggal;
  final String? sender;
  final String? attachment;

  AnnouncementModel({
    this.idPengumuman,
    this.title,
    this.description,
    this.tanggal,
    this.sender,
    this.attachment,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      idPengumuman: json['idPengumuman'],
      title: json['title'],
      description: json['description'],
      tanggal: json['tanggal'] != null ? DateTime.parse(json['tanggal']) : null,
      sender: json['sender'],
      attachment: json['attachment'],
    );
  }
}
