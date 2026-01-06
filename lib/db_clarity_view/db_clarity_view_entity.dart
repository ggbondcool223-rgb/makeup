import 'dart:convert';

class MakeupArticle {
  final String id;
  final String title;
  final MakeupCategory category;
  final String thumbnail;
  final String content;
  final List<String> images;

  MakeupArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.thumbnail,
    required this.content,
    this.images = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category.name,
      'thumbnail': thumbnail,
      'content': content,
      'images': jsonEncode(images),
    };
  }

  factory MakeupArticle.fromMap(Map<String, dynamic> map) {
    return MakeupArticle(
      id: map['id'],
      title: map['title'],
      category: MakeupCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => MakeupCategory.knowledge,
      ),
      thumbnail: map['thumbnail'],
      content: map['content'],
      images: map['images'] != null
          ? List<String>.from(jsonDecode(map['images']))
          : [],
    );
  }
}

enum MakeupCategory {
  knowledge,
  skills,
  experience,
}

class MakeupComparison {
  final String id;
  final String beforeImagePath;
  final String? afterImagePath;
  final String? thumbnailPath;
  final DateTime createdAt;
  final String? note;
  final List<String>? tags;

  MakeupComparison({
    required this.id,
    required this.beforeImagePath,
    this.afterImagePath,
    this.thumbnailPath,
    required this.createdAt,
    this.note,
    this.tags,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'before_image_path': beforeImagePath,
      'after_image_path': afterImagePath,
      'thumbnail_path': thumbnailPath,
      'created_at': (createdAt.millisecondsSinceEpoch / 1000).round(),
      'note': note,
      'tags': tags != null ? jsonEncode(tags) : null,
    };
  }

  factory MakeupComparison.fromMap(Map<String, dynamic> map) {
    return MakeupComparison(
      id: map['id'],
      beforeImagePath: map['before_image_path'],
      afterImagePath: map['after_image_path'],
      thumbnailPath: map['thumbnail_path'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] * 1000),
      note: map['note'],
      tags: map['tags'] != null
          ? List<String>.from(jsonDecode(map['tags']))
          : null,
    );
  }
}

class MakeupUsageRecord {
  final String id;
  final DateTime date;
  final int durationSeconds;
  final DateTime startTime;
  final DateTime? endTime;

  MakeupUsageRecord({
    required this.id,
    required this.date,
    required this.durationSeconds,
    required this.startTime,
    this.endTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': _formatDate(date),
      'duration_seconds': durationSeconds,
      'start_time': (startTime.millisecondsSinceEpoch / 1000).round(),
      'end_time': endTime != null
          ? (endTime!.millisecondsSinceEpoch / 1000).round()
          : null,
    };
  }

  factory MakeupUsageRecord.fromMap(Map<String, dynamic> map) {
    return MakeupUsageRecord(
      id: map['id'],
      date: DateTime.parse(map['date']),
      durationSeconds: map['duration_seconds'],
      startTime: DateTime.fromMillisecondsSinceEpoch(map['start_time'] * 1000),
      endTime: map['end_time'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['end_time'] * 1000)
          : null,
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class ComparisonUsageRelation {
  final String comparisonId;
  final String usageRecordId;

  ComparisonUsageRelation({
    required this.comparisonId,
    required this.usageRecordId,
  });

  Map<String, dynamic> toMap() {
    return {'comparison_id': comparisonId, 'usage_record_id': usageRecordId};
  }

  factory ComparisonUsageRelation.fromMap(Map<String, dynamic> map) {
    return ComparisonUsageRelation(
      comparisonId: map['comparison_id'],
      usageRecordId: map['usage_record_id'],
    );
  }
}

class TimerStep {
  final String name;
  final int durationSeconds;

  TimerStep({required this.name, required this.durationSeconds});

  Map<String, dynamic> toMap() {
    return {'name': name, 'durationSeconds': durationSeconds};
  }

  factory TimerStep.fromMap(Map<String, dynamic> map) {
    return TimerStep(
      name: map['name'],
      durationSeconds: map['durationSeconds'],
    );
  }
}

class TimerPreset {
  final String id;
  final String name;
  final String type;
  final int totalMinutes;
  final List<TimerStep> steps;

  TimerPreset({
    required this.id,
    required this.name,
    required this.type,
    required this.totalMinutes,
    required this.steps,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'total_minutes': totalMinutes,
      'steps': jsonEncode(steps.map((s) => s.toMap()).toList()),
    };
  }

  factory TimerPreset.fromMap(Map<String, dynamic> map) {
    List<dynamic> stepsJson = jsonDecode(map['steps']);
    return TimerPreset(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      totalMinutes: map['total_minutes'],
      steps: stepsJson.map((s) => TimerStep.fromMap(s)).toList(),
    );
  }
}
