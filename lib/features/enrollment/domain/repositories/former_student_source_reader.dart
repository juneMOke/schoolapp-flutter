/// Lit la source de « Ancien élève » de l'école (R9) : `CHECKBOX` ou
/// `REENROLLMENT_MODULE`, `null` tant que le référentiel ne l'a pas dite.
abstract class FormerStudentSourceReader {
  Future<String?> formerStudentSource();
}
