import '../../../../core/network/api_result.dart';
import '../entities/reference_entities.dart';

/// Public reference data repository (`/api/v1/reference/*`).
abstract interface class ReferenceRepository {
  Future<ApiResult<List<ReferenceSyllabus>>> fetchSyllabi();
  Future<ApiResult<List<ReferenceClassLevel>>> fetchClasses();
  Future<ApiResult<List<ReferenceDistrict>>> fetchDistricts();
  Future<ApiResult<List<ReferenceSchool>>> fetchSchools(String districtId);
  Future<ApiResult<List<ReferenceStream>>> fetchStreams();
  Future<ApiResult<List<ReferenceAcademicYear>>> fetchAcademicYears();
}
