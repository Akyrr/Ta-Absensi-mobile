import 'mock_student_attendance_repository.dart';
import 'student_attendance_repository.dart';

class AttendanceRepositoryProvider {
  static StudentAttendanceRepository _instance =
      MockStudentAttendanceRepository();

  static StudentAttendanceRepository get instance => _instance;

  /// Digunakan untuk mengganti implementasi repository (misal API asli atau test).
  static void setInstance(StudentAttendanceRepository repository) {
    _instance = repository;
  }

  static void resetToMock({DateTime Function()? clock}) {
    _instance = MockStudentAttendanceRepository(clock: clock);
  }
}
