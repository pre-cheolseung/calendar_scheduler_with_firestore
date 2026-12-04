import 'dart:async';

import 'package:calendar_scheduler/models/schedule_model.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class ScheduleRepository {
  final _collection = FirebaseFirestore.instance.collection('schedule');

  // 특정 날짜의 일정 목록 조회하는 함수
  Future<List<ScheduleModel>> getSchedules({
    required DateTime date,
  }) async {
    final formattedDate =
        '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}';

    final snapshot = await _collection
        .where('date', isEqualTo: formattedDate)
        .get();

    return snapshot.docs
        .map((doc) => ScheduleModel.fromJson(json: doc.data()))
        .toList();
  }

  // 새 일정 생성 후 발급된 ID 반환하는 함수
  Future<String> createSchedule({
    required ScheduleModel schedule,
  }) async {
    final newId = const Uuid().v4();
    final newSchedule = schedule.copyWith(id: newId);
    await _collection.doc(newId).set(newSchedule.toJson());
    return newId;
  }

  // 일정을 삭제하는 함수
  Future<void> deleteSchedule({
    required String id,
  }) async {
    await _collection.doc(id).delete();
  }
}