import '../../class_data/repositories/class_data_repository.dart';
import '../../student_data/repositories/student_data_repository.dart';
import '../../subject_data/repositories/subject_data_repository.dart';

/// Provider terpusat untuk repository EPIC 3 — Master Data Management.
/// Secara default menggunakan Mock Repository karena endpoint Backend Epic 3
/// (`GET /students`, `GET /classes`, `GET /subjects`) belum tersedia di `ApiConfig`.
class MasterDataRepositoryProvider {
  MasterDataRepositoryProvider._();

  static StudentDataRepository studentRepository = MockStudentDataRepository();
  static ClassDataRepository classRepository = MockClassDataRepository();
  static SubjectDataRepository subjectRepository = MockSubjectDataRepository();

  /// Reset seluruh repository ke state default (berguna untuk pengujian).
  static void resetToDefaultMock() {
    studentRepository = MockStudentDataRepository();
    classRepository = MockClassDataRepository();
    subjectRepository = MockSubjectDataRepository();
  }
}
