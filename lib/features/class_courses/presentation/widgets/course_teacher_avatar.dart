import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';

class CourseTeacherAvatar extends StatelessWidget {
  final CourseTeacher teacher;
  final double size;

  const CourseTeacherAvatar(
    this.teacher, {
    super.key,
    this.size = AppDimensions.crsAvatar,
  });

  @override
  Widget build(BuildContext context) {
    final words = teacher.name.split(RegExp(r'\s+'));
    return PersonAvatar(
      firstName: words.first,
      lastName: words.length > 1 ? words.last : '',
      personId: teacher.id,
      size: size,
    );
  }
}
