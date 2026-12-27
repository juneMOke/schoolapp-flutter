import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools_repository.dart';
import 'package:school_app_flutter/features/my_schools/data/my_schools_repository_impl.dart';
import 'package:school_app_flutter/features/my_schools/data/my_schools_api.dart';
import 'package:school_app_flutter/features/my_schools/data/account_cache_dao.dart';
import 'package:school_app_flutter/core/database/tenant/device_database.dart';
import 'package:school_app_flutter/features/my_schools/presentation/cubit/my_schools_cubit.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_scope.dart';
import 'package:school_app_flutter/core/offline/school_access.dart';
import 'package:school_app_flutter/features/auth/data/interceptors/session_token_interceptor.dart';
import 'package:school_app_flutter/features/auth/data/services/school_switcher.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_open_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_history_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_generation_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_preview_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_choice_cubits.dart';
import 'package:school_app_flutter/features/result_documents/domain/repositories/result_documents_repository.dart';
import 'package:school_app_flutter/features/result_documents/data/result_documents_repository_impl.dart';
import 'package:school_app_flutter/features/result_documents/data/result_documents_api.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_preview_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_list_launch.dart';
import 'package:school_app_flutter/features/enrollment/data/datasources/enrollment_directory_api.dart';
import 'package:school_app_flutter/features/enrollment/data/repositories/enrollment_directory_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_directory_repository.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/directory/student_directory_cubit.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:school_app_flutter/features/recouvrement/presentation/pages/fee_control_question.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kDebugMode, kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_key_service.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/platform_blob_files.dart';
import 'package:school_app_flutter/core/web/app_update/app_update_cubit.dart';
import 'package:school_app_flutter/core/web/app_update/deployed_build_source.dart';
import 'package:school_app_flutter/features/home/data/sidebar_preference_store.dart';
import 'package:school_app_flutter/core/di/document_capture_di.dart';
import 'package:school_app_flutter/core/config/env_config.dart';
import 'package:school_app_flutter/core/di/offline_injection.dart';
import 'package:school_app_flutter/core/di/request_options_extra.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/features/configuration/data/datasources/provisioning_remote_data_source.dart';
import 'package:school_app_flutter/features/configuration/data/repositories/provisioning_repository_impl.dart';
import 'package:school_app_flutter/features/configuration/domain/repositories/provisioning_draft_repository.dart';
import 'package:school_app_flutter/features/configuration/domain/repositories/provisioning_repository.dart';
import 'package:school_app_flutter/features/configuration/presentation/bloc/configuration_bloc.dart';
import 'package:school_app_flutter/features/configuration/presentation/cubit/school_identity_form_cubit.dart';
import 'package:school_app_flutter/core/network/binary_safe_log_interceptor.dart';
import 'package:school_app_flutter/core/network/dio_client.dart';
import 'package:school_app_flutter/features/attendances/data/remote/attendance_remote_data_source.dart';
import 'package:school_app_flutter/features/attendances/data/remote/attendance_stats_remote_data_source.dart';
import 'package:school_app_flutter/features/attendances/data/remote/disciplinary_case_remote_data_source.dart';
import 'package:school_app_flutter/features/attendances/data/repository/attendance_repository_impl.dart';
import 'package:school_app_flutter/features/attendances/data/repository/attendance_stats_repository_impl.dart';
import 'package:school_app_flutter/features/attendances/data/repository/disciplinary_case_repository_impl.dart';
import 'package:school_app_flutter/features/attendances/domain/repository/attendance_repository.dart';
import 'package:school_app_flutter/features/attendances/domain/repository/attendance_stats_repository.dart';
import 'package:school_app_flutter/features/attendances/domain/repository/disciplinary_case_repository.dart';
import 'package:school_app_flutter/features/attendances/domain/usecases/create_disciplinary_case_usecase.dart';
import 'package:school_app_flutter/features/attendances/domain/usecases/get_attendance_overview_usecase.dart';
import 'package:school_app_flutter/features/attendances/domain/usecases/get_attendance_usecase.dart';
import 'package:school_app_flutter/features/attendances/domain/usecases/get_disciplinary_case_detail_usecase.dart';
import 'package:school_app_flutter/features/attendances/domain/usecases/get_disciplinary_case_list_usecase.dart';
import 'package:school_app_flutter/features/attendances/presentation/bloc/attendance_overview_bloc.dart';
import 'package:school_app_flutter/features/attendances/presentation/bloc/disciplinary_case_bloc.dart';
import 'package:school_app_flutter/features/academics/data/datasources/course_remote_data_source.dart';
import 'package:school_app_flutter/features/academics/data/repositories/course_repository_impl.dart';
import 'package:school_app_flutter/features/academics/data/repositories/offline/course_offline_repository_impl.dart';
import 'package:school_app_flutter/features/academics/data/repositories/offline/notation_offline_repository_impl.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/course_repository.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/notation_repository.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/create_evaluation_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/get_cours_notation_detail_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/get_my_courses_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/get_notes_eleves_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/saisir_note_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/evaluation_sujet_repository.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/sujet/get_evaluation_sujet_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/sujet/resend_sujet_without_max_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/sujet/save_evaluation_sujet_usecase.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/eval_detail/eval_detail_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/copie/copie_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/publication/publication_bloc.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/evaluation_publication_repository.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/sujet/publication_usecases.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/evaluation_copie_repository.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/sujet/get_copie_log_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/sujet/log_copie_diffusion_usecase.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/cours_notation_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/course_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/create_evaluation_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/evaluation_notes_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/saisie_notes_bloc.dart';
import 'package:school_app_flutter/features/bulletins/data/bulletins_api.dart';
import 'package:school_app_flutter/features/bulletins/data/bulletins_repository_impl.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_print_cubit.dart';
import 'package:school_app_flutter/features/bulletins/data/local/bulletins_local_store.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_document_cubit.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/class_results_repository.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cible_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_remise_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_view_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_repository_impl.dart';
import 'package:school_app_flutter/features/palmares/data/resultats_editions_api.dart';
import 'package:school_app_flutter/features/palmares/data/resultats_editions_repository_impl.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/palmares_repository.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/resultats_editions_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/fiche_centralisatrice_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_print_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_proclamation_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_sheet_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_tab_cubits.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_view_cubit.dart';
import 'package:school_app_flutter/features/resultats/data/datasources/resultats_remote_data_source.dart';
import 'package:school_app_flutter/features/resultats/data/repositories/resultats_repository_impl.dart';
import 'package:school_app_flutter/features/resultats/domain/repositories/resultats_repository.dart';
import 'package:school_app_flutter/features/resultats/domain/usecases/get_periodes_scolaires_usecase.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/periodes_scolaires_bloc.dart';
import 'package:school_app_flutter/features/schedule/data/datasources/schedule_remote_data_source.dart';
import 'package:school_app_flutter/features/schedule/data/repositories/schedule_repository_impl.dart';
import 'package:school_app_flutter/features/schedule/data/repositories/offline/schedule_offline_repository_impl.dart';
import 'package:school_app_flutter/features/schedule/domain/repositories/schedule_repository.dart';
import 'package:school_app_flutter/features/schedule/domain/usecases/create_time_slot_usecase.dart';
import 'package:school_app_flutter/features/schedule/domain/usecases/get_classroom_grid_usecase.dart';
import 'package:school_app_flutter/features/schedule/domain/usecases/get_my_timetable_usecase.dart';
import 'package:school_app_flutter/features/schedule/presentation/bloc/timetable_bloc.dart';
import 'package:school_app_flutter/features/academic_year/data/datasources/enrollment_academic_info_remote_data_source.dart';
import 'package:school_app_flutter/features/academic_year/data/repositories/academic_year_context_repository_impl.dart';
import 'package:school_app_flutter/features/school/data/local/school_logo_cache_dao.dart';
import 'package:school_app_flutter/features/school/data/repositories/school_repository_impl.dart';
import 'package:school_app_flutter/features/school/domain/repositories/school_repository.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/resolve_ticket_copies_use_case.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';
import 'package:school_app_flutter/features/academic_year/data/repositories/enrollment_academic_info_repository_impl.dart';
import 'package:school_app_flutter/features/academic_year/domain/repositories/academic_year_context_repository.dart';
import 'package:school_app_flutter/features/academic_year/domain/repositories/enrollment_academic_info_repository.dart';
import 'package:school_app_flutter/features/academic_year/domain/usecases/update_enrollment_academic_info_use_case.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_previous_context_bloc.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/enrollment_academic_info_bloc.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_referential_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_pull_repository.dart';
import 'package:school_app_flutter/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:school_app_flutter/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:school_app_flutter/features/auth/data/datasources/forgot_password_remote_data_source.dart';
import 'package:school_app_flutter/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:school_app_flutter/features/auth/data/repositories/forgot_password_repository_impl.dart';
import 'package:school_app_flutter/features/auth/data/services/token_storage_service.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/auth/current_permissions.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/storage/desktop_environment_scope.dart';
import 'package:school_app_flutter/core/storage/env_scoped_secure_storage.dart';
import 'package:school_app_flutter/core/storage/shared_document_cache.dart';
import 'package:school_app_flutter/core/attachments/attachment_availability.dart';
import 'package:school_app_flutter/core/attachments/attachment_fetcher.dart';
import 'package:school_app_flutter/core/attachments/ephemeral_attachment_cache.dart';
import 'package:school_app_flutter/features/auth/data/local/auth_local_dao.dart';
import 'package:school_app_flutter/features/auth/data/services/password_verifier_service.dart';
import 'package:school_app_flutter/features/auth/data/services/auth_session_manager.dart';
import 'package:school_app_flutter/features/auth/data/interceptors/server_contact_interceptor.dart';
import 'package:school_app_flutter/features/auth/data/interceptors/auth_refresh_interceptor.dart';
import 'package:school_app_flutter/core/offline/session_reauthenticator.dart';
import 'package:school_app_flutter/features/auth/data/services/token_refresh_reauthenticator.dart';
import 'package:school_app_flutter/features/auth/data/services/token_refresher.dart';
import 'package:school_app_flutter/features/auth/domain/session_revocation_bus.dart';
import 'package:school_app_flutter/features/auth/domain/repositories/auth_repository.dart';
import 'package:school_app_flutter/features/auth/domain/repositories/forgot_password_repository.dart';
import 'package:school_app_flutter/features/auth/domain/usecases/check_auth_status_use_case.dart';
import 'package:school_app_flutter/features/auth/domain/usecases/generate_otp_use_case.dart';
import 'package:school_app_flutter/features/auth/domain/usecases/login_use_case.dart';
import 'package:school_app_flutter/features/auth/domain/usecases/logout_use_case.dart';
import 'package:school_app_flutter/features/auth/domain/usecases/reset_password_use_case.dart';
import 'package:school_app_flutter/features/auth/domain/usecases/validate_otp_use_case.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/forgot_password_bloc.dart';
import 'package:school_app_flutter/features/cotes/domain/repositories/cotes_repository.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_save_cubit.dart';
import 'package:school_app_flutter/features/classes/data/datasources/classroom_remote_data_source.dart';
import 'package:school_app_flutter/features/classes/data/repositories/classroom_repository_impl.dart';
import 'package:school_app_flutter/features/classes/domain/repositories/classroom_repository.dart';
import 'package:school_app_flutter/features/classes/domain/repositories/offline/classroom_offline_repository.dart';
import 'package:school_app_flutter/features/classes/domain/usecases/distribute_students_to_classrooms_usecase.dart';
import 'package:school_app_flutter/features/classes/domain/usecases/get_classroom_members_usecase.dart';
import 'package:school_app_flutter/features/classes/domain/usecases/get_classrooms_usecase.dart';
import 'package:school_app_flutter/features/classes/domain/usecases/get_level_distribution_overview_usecase.dart';
import 'package:school_app_flutter/features/classes/domain/usecases/get_classroom_stats_usecase.dart';
import 'package:school_app_flutter/features/classes/domain/usecases/offline/get_offline_classrooms_usecase.dart';
import 'package:school_app_flutter/features/classes/domain/usecases/offline/get_offline_roster_usecase.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_stats_bloc.dart';
import 'package:school_app_flutter/features/documents/data/datasources/editique_remote_data_source.dart';
import 'package:school_app_flutter/features/documents/data/repositories/editique_repository_impl.dart';
import 'package:school_app_flutter/features/documents/data/local/editique_document_cache.dart';
// Import debug — la mémoire d'imprimante du banc, sous kDebugMode.
import 'package:school_app_flutter/dev/ticket_bench_printer_store.dart';
import 'package:school_app_flutter/features/documents/data/printing/permission_handler_thermal_permission.dart';
import 'package:school_app_flutter/features/documents/data/printing/secure_ticket_printer_settings_store.dart';
import 'package:school_app_flutter/features/documents/domain/printing/ticket_printer_settings.dart';
import 'package:school_app_flutter/features/documents/data/printing/print_bluetooth_thermal_channel.dart';
import 'package:school_app_flutter/features/documents/data/printing/thermal_printer_adapter.dart';
import 'package:school_app_flutter/features/documents/data/printing/thermal_printer_channel.dart';
import 'package:school_app_flutter/features/documents/data/printing/thermal_printer_permission.dart';
import 'package:school_app_flutter/features/documents/domain/printing/thermal_printer_port.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/reissue_document_use_case.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/restitute_document_use_case.dart';
import 'package:school_app_flutter/features/documents/domain/repositories/editique_repository.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/emit_account_statement_use_case.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/emit_enrollment_attestation_use_case.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/emit_enrollment_sheet_use_case.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/emit_financial_clearance_use_case.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/emit_note_perception_use_case.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/emit_payment_receipt_use_case.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_document_bloc.dart';
import 'package:school_app_flutter/features/enrollment/data/datasources/enrollment_remote_data_source.dart';
import 'package:school_app_flutter/features/enrollment/data/repositories/enrollment_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_repository.dart';
import 'package:school_app_flutter/features/enrollment/domain/usecases/get_enrollment_detail_use_case.dart';
import 'package:school_app_flutter/features/enrollment/domain/usecases/get_enrollment_preview_by_student_id_use_case.dart';
import 'package:school_app_flutter/features/enrollment/domain/usecases/get_enrollment_summary_list_by_status_use_case.dart';
import 'package:school_app_flutter/features/enrollment/domain/usecases/search_enrollment_summary_by_status_and_academic_year_and_date_of_birth_use_case.dart';
import 'package:school_app_flutter/features/enrollment/domain/usecases/search_enrollment_summary_by_status_and_academic_year_and_student_name_use_case.dart';
import 'package:school_app_flutter/features/enrollment/domain/usecases/search_enrollment_summary_by_status_and_academic_year_and_student_names_and_date_of_birth_use_case.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/enrollment_bloc.dart';
import 'package:school_app_flutter/features/finance/data/datasources/finance_remote_data_source.dart';
import 'package:school_app_flutter/features/finance/data/datasources/payments_remote_data_source.dart';
import 'package:school_app_flutter/features/finance/data/datasources/student_charges_remote_data_source.dart';
import 'package:school_app_flutter/features/finance/data/repositories/finance_repository_impl.dart';
import 'package:school_app_flutter/features/finance/data/repositories/payments_repository_impl.dart';
import 'package:school_app_flutter/features/finance/data/repositories/student_charges_repository_impl.dart';
import 'package:school_app_flutter/features/finance/domain/repositories/finance_repository.dart';
import 'package:school_app_flutter/features/finance/domain/repositories/payments_repository.dart';
import 'package:school_app_flutter/features/finance/domain/repositories/student_charges_repository.dart';
import 'package:school_app_flutter/features/finance/domain/usecases/create_payment_usecase.dart';
import 'package:school_app_flutter/features/finance/domain/usecases/get_fee_tariffs_usecase.dart';
import 'package:school_app_flutter/features/finance/domain/usecases/get_payment_allocations_from_student_charges_usecase.dart';
import 'package:school_app_flutter/features/finance/domain/usecases/get_payment_allocations_usecase.dart';
import 'package:school_app_flutter/features/finance/domain/usecases/get_payments_usecase.dart';
import 'package:school_app_flutter/features/finance/domain/usecases/get_student_charges_usecase.dart';
import 'package:school_app_flutter/features/finance/domain/usecases/update_student_charge_expected_amount_usecase.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/search_local_enrollments_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_fee_natures_for_year_use_case.dart';
import 'package:school_app_flutter/features/classes/domain/usecases/offline/get_composed_rosters_usecase.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_recovery_positions_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/has_fee_grid_use_case.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/fee_control_bloc.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/initialize_charges_use_case.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/finance_bloc.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payments_bloc.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/student_charges_bloc.dart';
import 'package:school_app_flutter/features/student/data/datasources/parent_remote_data_source.dart';
import 'package:school_app_flutter/features/student/data/datasources/student_remote_data_source.dart';
import 'package:school_app_flutter/features/student/data/repositories/parent_repository_impl.dart';
import 'package:school_app_flutter/features/student/data/repositories/student_repository_impl.dart';
import 'package:school_app_flutter/features/student/domain/repositories/parent_repository.dart';
import 'package:school_app_flutter/features/student/domain/repositories/student_repository.dart';
import 'package:school_app_flutter/features/student/domain/usecases/create_parent_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_reconciliation_dao.dart';
import 'package:school_app_flutter/features/student/domain/usecases/set_emergency_contact_use_case.dart';
import 'package:school_app_flutter/features/student/domain/usecases/unlink_parent_use_case.dart';
import 'package:school_app_flutter/features/student/domain/usecases/update_parent_use_case.dart';
import 'package:school_app_flutter/features/student/domain/usecases/update_student_academic_info_use_case.dart';
import 'package:school_app_flutter/features/student/domain/usecases/update_student_address_use_case.dart';
import 'package:school_app_flutter/features/student/domain/usecases/update_student_personal_info_use_case.dart';
import 'package:school_app_flutter/features/student/presentation/bloc/parent_bloc.dart';
import 'package:school_app_flutter/features/student/presentation/bloc/student_bloc.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_session.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/ticket_printer/ticket_printer_settings_cubit.dart';
import 'package:school_app_flutter/core/device/desktop_platform.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:school_app_flutter/features/desktop_update/desktop_update_di.dart';
import 'package:school_app_flutter/core/di/fees_dashboard_di.dart';
// Finances v2 · tableau de bord
import 'package:school_app_flutter/core/di/offline_modules/finance_dashboard_v2_di.dart';
import 'package:school_app_flutter/features/desktop_update/domain/entities/app_version.dart';

final GetIt getIt = GetIt.instance;

/// La version de l'application, ou `null` (greffon absent, en test).
Future<String?> _readPackageVersion() async {
  try {
    return (await PackageInfo.fromPlatform()).version;
  } catch (_) {
    return null;
  }
}

/// Tente l'envoi de ce qui attend dans l'école ouverte, puis compte ce qui
/// reste. Borné : quitter une école n'attend pas un réseau lent.
Future<int> _sendPending() async {
  final outbox = getIt<OutboxDao>();
  final before = await outbox.pendingCount();
  if (before == 0 || !await getIt<ConnectivityService>().isOnline()) {
    return before;
  }
  await getIt<SyncEngine>()
      .flush()
      .then<void>((_) {}, onError: (Object _) {})
      .timeout(const Duration(seconds: 6), onTimeout: () {});
  return outbox.pendingCount();
}

/// Deux images : le routeur quitte l'école, puis ses écrans se démontent.
/// Bornée — une application en arrière-plan ne peint plus aucune image.
Future<void> _screensClosed() async {
  for (var frame = 0; frame < 2; frame++) {
    await Future.any<void>([
      WidgetsBinding.instance.endOfFrame,
      Future<void>.delayed(const Duration(milliseconds: 250)),
    ]);
  }
}

/// `windows` ou `linux` sur un poste de bureau, sinon `null`.
String? get desktopClientPlatform => kIsWeb
    ? null
    : switch (defaultTargetPlatform) {
        TargetPlatform.windows => 'windows',
        TargetPlatform.linux => 'linux',
        _ => null,
      };

/// Nom d'instance du `Dio` **nu** (sans intercepteur d'auth/refresh) : partagé
/// par le refresher et par le rejeu de requête, pour éviter toute ré-entrance.
const String _bareDioInstanceName = 'bareDio';

Future<void> configureDependencies({
  EnvConfig? envConfig,
  Database? offlineDatabase,
}) async {
  // Windows : le greffon réécrit un fichier unique à chaque écriture, sans
  // verrou — les écritures parallèles de la session s'y effaçaient (voir
  // `SerializedSecureStorage`). Poste hors production : chaque clé est
  // préfixée par l'environnement, pour ne plus partager le trousseau de la
  // production (voir `EnvScopedSecureStorage`).
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => createAppSecureStorage(
      platform: defaultTargetPlatform,
      isolatedEnvironment: desktopIsolatedEnvironment(),
    ),
  );
  getIt.registerLazySingleton<SidebarPreferenceStore>(
    () => SidebarPreferenceStore(getIt<FlutterSecureStorage>()),
  );

  // Web : la version déployée, lue à côté de la page (même hôte, sans
  // authentification) — un onglet ouvert des jours apprend qu'il a vieilli.
  getIt.registerLazySingleton<DeployedBuildSource>(
    () => HttpDeployedBuildSource(dio: Dio(), base: Uri.base),
  );
  getIt.registerFactory<AppUpdateCubit>(
    () => AppUpdateCubit(
      source: getIt<DeployedBuildSource>(),
      ticks: Stream<void>.periodic(AppConstants.webVersionCheckInterval),
    ),
  );

  // ── Socle offline (base chiffrée + outbox + moteur de synchro) ──────────────
  // Ouvre la base SQLCipher et enregistre DAOs/moteur/connectivité. Doit
  // précéder les features (qui liront le cache / écriront dans l'outbox).
  // `offlineDatabase` permet aux tests d'injecter une base ffi en mémoire.
  await registerOfflineCore(getIt, database: offlineDatabase);

  final resolvedEnvConfig = envConfig ?? EnvConfig.fromDartDefines();
  getIt.registerLazySingleton<EnvConfig>(() => resolvedEnvConfig);

  // Poste de bureau : sa version voyage sur chaque appel, et la mise à jour
  // automatique s'enregistre quand le poste est une build livrée.
  final packageVersion = await _readPackageVersion();
  final clientPlatform = desktopClientPlatform;
  final clientVersion = AppVersion.tryParse(packageVersion);
  if (clientPlatform != null && clientVersion != null) {
    configureClientHeaders({
      'X-Client-Version': '$clientVersion',
      'X-Client-Platform': clientPlatform,
    });
  }
  final desktopUpdate = DesktopUpdateContext.resolve(
    env: resolvedEnvConfig,
    packageVersion: packageVersion,
  );
  if (desktopUpdate != null) {
    getIt.registerSingleton<DesktopUpdateContext>(desktopUpdate);
    registerDesktopUpdate(getIt, desktopUpdate);
  }

  // Dio **nu** (aucun intercepteur d'auth/refresh) : sert au refresh token et
  // au rejeu de la requête d'origine, sans ré-entrance (ADR-010 §7.2).
  getIt.registerLazySingleton<Dio>(
    () => createDioClient(getIt<EnvConfig>()),
    instanceName: _bareDioInstanceName,
  );

  // Rotation du refresh token : instance **unique**. Le single-flight n'a de
  // sens que partagé — l'intercepteur 401, le mint proactif et la
  // ré-authentification de la boucle de synchro doivent coalescer sur le même
  // appel `/auth/refresh`, sinon une rafale de flush émet autant de rotations
  // concurrentes que de requêtes (et le serveur révoque le jeton présenté à
  // chaque rotation : toutes échouent sauf une).
  getIt.registerLazySingleton<TokenRefresher>(
    () => TokenRefresher(
      bareDio: getIt<Dio>(instanceName: _bareDioInstanceName),
      tokenStorage: getIt<TokenStorageService>(),
      sessionManager: getIt<AuthSessionManager>(),
      revocationBus: getIt<SessionRevocationBus>(),
      schoolAccess: getIt<SchoolAccess>(),
    ),
  );
  getIt.registerLazySingleton<SchoolAccess>(() => SchoolAccess());
  getIt.registerLazySingleton<SchoolSwitcher>(
    () => SchoolSwitcher(
      tokens: getIt<TokenRefresher>(),
      sessions: getIt<AuthSessionManager>(),
      connectivity: getIt<ConnectivityService>(),
    ),
  );

  // Ré-authentification silencieuse au retour réseau : consommée par la boucle
  // de synchro (`core/offline`) AVANT tout appel authentifié.
  getIt.registerLazySingleton<SessionReauthenticator>(
    () => TokenRefreshReauthenticator(
      tokenStorage: getIt<TokenStorageService>(),
      refresher: getIt<TokenRefresher>(),
      currentUser: getIt<CurrentUserContext>(),
    ),
  );

  getIt.registerLazySingleton<Dio>(() {
    final envConfig = getIt<EnvConfig>();
    final dio = createDioClient(envConfig);
    final bareDio = getIt<Dio>(instanceName: _bareDioInstanceName);
    final refresher = getIt<TokenRefresher>();

    if (envConfig.enableVerboseNetworkLogging) {
      // `BinarySafeLogInterceptor` et non `LogInterceptor` : les routes
      // d'éditique rendent des PDF, et `Uint8List.toString()` déverserait des
      // dizaines de milliers d'entiers sur une seule ligne de console.
      dio.interceptors.add(BinarySafeLogInterceptor());
    }

    // Refresh transparent AVANT le mapping d'erreurs : sur 401 authentifié,
    // refresh + rejeu ; sinon laisse le 401 suivre vers le mapping ci-dessous.
    dio.interceptors.add(
      AuthRefreshInterceptor(
        refresher: refresher,
        retryDio: bareDio,
        currentUser: getIt<CurrentUserContext>(),
      ),
    );

    // Le jeton de l'école ouverte, ou rien. APRÈS le refresh pour observer
    // aussi les réponses d'un rejeu, AVANT le mapping d'erreurs qui les
    // remplace.
    dio.interceptors.add(
      SessionTokenInterceptor(
        tokenStorage: getIt<TokenStorageService>(),
        refresher: refresher,
        currentUser: getIt<CurrentUserContext>(),
        scope: getIt<TenantScope>(),
        schoolAccess: getIt<SchoolAccess>(),
      ),
    );

    // Sonde de permission de la file d'écritures (ADR-014 §13.3), APRÈS le
    // refresh : elle voit le 403 direct comme celui d'un rejeu après 401 (le
    // refresh transmet l'échec du rejeu par `next`), et AVANT le mapping
    // d'erreurs, qui remplace la réponse d'origine. Hors d'un dispatch
    // d'outbox, elle ne fait rien.
    dio.interceptors.add(OutboxPermissionProbeInterceptor());

    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException e, handler) {
          if (e.response?.statusCode == 401) {
            return handler.reject(
              DioException(
                requestOptions: e.requestOptions,
                response: e.response,
                error: const InvalidCredentialsFailure('Invalid credentials'),
                type: e.type,
              ),
            );
          } else if (e.response?.statusCode == 403) {
            return handler.reject(
              DioException(
                requestOptions: e.requestOptions,
                response: e.response,
                error: const UnauthorizedFailure('Access forbidden'),
                type: e.type,
              ),
            );
          } else if (e.response?.statusCode == 404) {
            return handler.reject(
              DioException(
                requestOptions: e.requestOptions,
                response: e.response,
                error: const NotFoundFailure('Resource not found'),
                type: e.type,
              ),
            );
          } else if (e.response?.statusCode == 409) {
            return handler.reject(
              DioException(
                requestOptions: e.requestOptions,
                response: e.response,
                error: const ConflictFailure('Conflict — stale version'),
                type: e.type,
              ),
            );
          } else if (e.response?.statusCode == 429) {
            // Ni réseau ni panne : il faut ATTENDRE. Sans ce cas, un 429
            // tombait dans `handler.next` et ressortait en échec réseau
            // générique — donc en « Réessayer », c'est-à-dire l'invitation à
            // reproduire exactement ce que le serveur vient de refuser.
            return handler.reject(
              DioException(
                requestOptions: e.requestOptions,
                response: e.response,
                error: ApiErrorParser.tooManyRequestsFailure(e.response),
                type: e.type,
              ),
            );
          } else if (e.response?.statusCode == 400 ||
              e.response?.statusCode == 422) {
            // Reste une `ValidationFailure` par héritage : les appelants qui
            // filtrent sur ce type continuent de la voir. Ce qu'elle porte en
            // plus, c'est le `code` typé du serveur — sans lui, « cette année
            // académique existe déjà » (BUSINESS_RULE, qui demande de purger un
            // brouillon) et un champ mal rempli (VALIDATION, qui se corrige sur
            // place) arrivaient à l'écran sous le même « Invalid request data ».
            return handler.reject(
              DioException(
                requestOptions: e.requestOptions,
                response: e.response,
                error: ApiErrorParser.validationFailure(e.response),
                type: e.type,
              ),
            );
          } else if (e.response?.statusCode != null &&
              e.response!.statusCode! >= 500) {
            // `incidentId` est la référence que l'utilisateur cite au support ;
            // le serveur l'écrit dans son journal au même instant. En fabriquer
            // une côté client donnerait un code que rien ne permet de retrouver.
            return handler.reject(
              DioException(
                requestOptions: e.requestOptions,
                response: e.response,
                error: ApiErrorParser.serverFailure(e.response),
                type: e.type,
              ),
            );
          }
          return handler.next(e);
        },
      ),
    );

    // Observateur de contact serveur (ADR-010 §7.3) : capte `X-User-Version` +
    // header `Date` sur chaque réponse authentifiée pour alimenter l'ancre
    // temporelle et la révocation offline. Ne wipe ni ne rejette jamais.
    dio.interceptors.add(ServerContactInterceptor(getIt<AuthSessionManager>()));

    return dio;
  });

  getIt.registerLazySingleton<Map<String, dynamic>>(
    () => RequestOptionsExtra.auth(),
  );

  getIt.registerLazySingleton<TokenStorageService>(
    () => TokenStorageService(getIt<FlutterSecureStorage>()),
  );

  // Session offline (ADR-010) : vérificateur Argon2id + manager central
  // (auth_local + secure storage + fraîcheur/révocation/wipe) + bus de révocation.
  getIt.registerLazySingleton<PasswordVerifierService>(
    () => const PasswordVerifierService(),
  );
  getIt.registerLazySingleton<SessionRevocationBus>(
    () => SessionRevocationBus(),
  );
  getIt.registerLazySingleton<AuthSessionManager>(
    () => AuthSessionManager(
      tokenStorage: getIt<TokenStorageService>(),
      authLocalDao: getIt<AuthLocalDao>(),
      verifier: getIt<PasswordVerifierService>(),
      revocationBus: getIt<SessionRevocationBus>(),
      currentUser: getIt<CurrentUserContext>(),
      schoolAccess: getIt<SchoolAccess>(),
      currentPermissions: getIt<CurrentPermissions>(),
      sharedDocumentCache: getIt<SharedDocumentCache>(),
      attachmentCache: getIt<EphemeralAttachmentCache>(),
      tenants: getIt<TenantSwitch>(),
    ),
  );

  getIt.registerLazySingleton<SharedDocumentCache>(
    () => const SharedDocumentCache(),
  );
  getIt.registerLazySingleton<EphemeralAttachmentCache>(
    () => EphemeralAttachmentCache(),
  );
  getIt.registerLazySingleton<AttachmentFetcher>(
    () => AttachmentFetcher(getIt<Dio>(), getIt<EphemeralAttachmentCache>()),
  );
  getIt.registerLazySingleton<AttachmentAvailabilityTracker>(
    () => AttachmentAvailabilityTracker(
      getIt<ConnectivityService>(),
      getIt<AttachmentFetcher>(),
    ),
  );

  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(getIt<Dio>()),
  );

  getIt.registerLazySingleton<ForgotPasswordRemoteDataSource>(
    () => ForgotPasswordRemoteDataSource(getIt<Dio>()),
  );

  getIt.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(getIt<TokenStorageService>()),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt<AuthRemoteDataSource>(),
      localDataSource: getIt<AuthLocalDataSource>(),
      sessionManager: getIt<AuthSessionManager>(),
    ),
  );

  getIt.registerLazySingleton<ForgotPasswordRepository>(
    () => ForgotPasswordRepositoryImpl(
      remoteDataSource: getIt<ForgotPasswordRemoteDataSource>(),
    ),
  );

  getIt.registerFactory<LoginUseCase>(
    () => LoginUseCase(getIt<AuthRepository>()),
  );

  getIt.registerFactory<GenerateOtpUseCase>(
    () => GenerateOtpUseCase(getIt<ForgotPasswordRepository>()),
  );

  getIt.registerFactory<ValidateOtpUseCase>(
    () => ValidateOtpUseCase(getIt<ForgotPasswordRepository>()),
  );

  getIt.registerFactory<ResetPasswordUseCase>(
    () => ResetPasswordUseCase(getIt<AuthRepository>()),
  );

  getIt.registerFactory<CheckAuthStatusUseCase>(
    () => CheckAuthStatusUseCase(getIt<AuthRepository>()),
  );

  getIt.registerFactory<LogoutUseCase>(
    () => LogoutUseCase(getIt<AuthRepository>()),
  );

  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      loginUseCase: getIt<LoginUseCase>(),
      checkAuthStatusUseCase: getIt<CheckAuthStatusUseCase>(),
      logoutUseCase: getIt<LogoutUseCase>(),
      resetPasswordUseCase: getIt<ResetPasswordUseCase>(),
      repository: getIt<AuthRepository>(),
      sessionManager: getIt<AuthSessionManager>(),
      revocationBus: getIt<SessionRevocationBus>(),
      schoolSwitcher: getIt<SchoolSwitcher>(),
      screensClosed: _screensClosed,
      hasSchoolChoice: () async =>
          (await getIt<MySchoolsRepository>().schools()).fold(
            (_) => false,
            (schools) => schools.value.needsChoice,
          ),
    ),
  );

  getIt.registerLazySingleton<MySchoolsRepository>(
    () => MySchoolsRepositoryImpl(
      api: MySchoolsApi(getIt<Dio>(), getIt<Map<String, dynamic>>()),
      cache: AccountCacheDao(getIt<DeviceDatabase>().db),
      currentUser: getIt<CurrentUserContext>(),
      connectivity: getIt<ConnectivityService>(),
    ),
  );
  getIt.registerFactory<MySchoolsCubit>(
    () => MySchoolsCubit(
      repository: getIt<MySchoolsRepository>(),
      prepare: (schoolId) => getIt<SchoolSwitcher>().prepare(schoolId),
      sendPending: _sendPending,
    ),
  );

  getIt.registerFactory<ForgotPasswordBloc>(
    () => ForgotPasswordBloc(
      generateOtpUseCase: getIt<GenerateOtpUseCase>(),
      validateOtpUseCase: getIt<ValidateOtpUseCase>(),
    ),
  );

  getIt.registerLazySingleton<EnrollmentRemoteDataSource>(
    () => EnrollmentRemoteDataSource(getIt<Dio>()),
  );

  getIt.registerLazySingleton<EnrollmentRepository>(
    () => EnrollmentRepositoryImpl(
      remoteDataSource: getIt<EnrollmentRemoteDataSource>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );

  getIt.registerFactory<GetEnrollmentSummaryListByStatusUseCase>(
    () =>
        GetEnrollmentSummaryListByStatusUseCase(getIt<EnrollmentRepository>()),
  );

  getIt.registerFactory<GetEnrollmentDetailUseCase>(
    () => GetEnrollmentDetailUseCase(getIt<EnrollmentRepository>()),
  );

  getIt.registerFactory<GetEnrollmentPreviewByStudentIdUseCase>(
    () => GetEnrollmentPreviewByStudentIdUseCase(getIt<EnrollmentRepository>()),
  );

  getIt.registerFactory<
    SearchEnrollmentSummaryByStatusAndAcademicYearAndStudentNameUseCase
  >(
    () => SearchEnrollmentSummaryByStatusAndAcademicYearAndStudentNameUseCase(
      getIt<EnrollmentRepository>(),
    ),
  );

  getIt.registerFactory<
    SearchEnrollmentSummaryByStatusAndAcademicYearAndStudentNamesAndDateOfBirthUseCase
  >(
    () =>
        SearchEnrollmentSummaryByStatusAndAcademicYearAndStudentNamesAndDateOfBirthUseCase(
          getIt<EnrollmentRepository>(),
        ),
  );

  getIt.registerFactory<
    SearchEnrollmentSummaryByStatusAndAcademicYearAndDateOfBirthUseCase
  >(
    () => SearchEnrollmentSummaryByStatusAndAcademicYearAndDateOfBirthUseCase(
      getIt<EnrollmentRepository>(),
    ),
  );

  getIt.registerFactory<EnrollmentBloc>(
    () => EnrollmentBloc(
      getEnrollmentSummariesUseCase:
          getIt<GetEnrollmentSummaryListByStatusUseCase>(),
      getEnrollmentDetailUseCase: getIt<GetEnrollmentDetailUseCase>(),
      getEnrollmentPreviewByStudentIdUseCase:
          getIt<GetEnrollmentPreviewByStudentIdUseCase>(),
      searchByStudentNameUseCase:
          getIt<
            SearchEnrollmentSummaryByStatusAndAcademicYearAndStudentNameUseCase
          >(),
      searchByStudentNamesAndDateOfBirthUseCase:
          getIt<
            SearchEnrollmentSummaryByStatusAndAcademicYearAndStudentNamesAndDateOfBirthUseCase
          >(),
      searchByDateOfBirthUseCase:
          getIt<
            SearchEnrollmentSummaryByStatusAndAcademicYearAndDateOfBirthUseCase
          >(),
    ),
  );

  // Liste nominative du tableau de bord (Inscriptions v1, R29).
  getIt.registerLazySingleton<EnrollmentDirectoryRepository>(
    () => EnrollmentDirectoryRepositoryImpl(
      EnrollmentDirectoryApi(getIt<Dio>(), getIt<Map<String, dynamic>>()),
    ),
  );
  getIt.registerLazySingleton<EnrollmentListLaunch>(() {
    final launch = EnrollmentListLaunch();
    getIt<CurrentUserContext>().addSessionListener(launch.onSessionChanged);
    return launch;
  });
  getIt<CurrentUserContext>().addSessionListener(
    () => FeeControlQuestion.lastVisit = null,
  );
  getIt.registerFactory<StudentDirectoryCubit>(
    () => StudentDirectoryCubit(getIt<EnrollmentDirectoryRepository>()),
  );

  // ── Classes ──────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<ClassroomRemoteDataSource>(
    () => ClassroomRemoteDataSource(getIt<Dio>()),
  );

  getIt.registerLazySingleton<ClassroomRepository>(
    () => ClassroomRepositoryImpl(
      remoteDataSource: getIt<ClassroomRemoteDataSource>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );

  getIt.registerFactory<GetClassroomsUseCase>(
    () => GetClassroomsUseCase(getIt<ClassroomRepository>()),
  );

  getIt.registerFactory<GetClassroomMembersUseCase>(
    () => GetClassroomMembersUseCase(getIt<ClassroomRepository>()),
  );

  getIt.registerFactory<DistributeStudentsToClassroomsUseCase>(
    // offlineRepository résolu paresseusement (registerOfflineModules) : repull
    // local du miroir des classes après une répartition serveur réussie.
    () => DistributeStudentsToClassroomsUseCase(
      repository: getIt<ClassroomRepository>(),
      offlineRepository: getIt<ClassroomOfflineRepository>(),
    ),
  );

  getIt.registerFactory<GetLevelDistributionOverviewUseCase>(
    () => GetLevelDistributionOverviewUseCase(getIt<ClassroomRepository>()),
  );

  getIt.registerFactory<GetClassroomStatsUseCase>(
    () => GetClassroomStatsUseCase(getIt<ClassroomRepository>()),
  );

  getIt.registerFactory<ClassroomBloc>(
    () => ClassroomBloc(
      getClassroomsUseCase: getIt<GetClassroomsUseCase>(),
      getClassroomMembersUseCase: getIt<GetClassroomMembersUseCase>(),
      // Roster consultation offline-first (CF3) : lecture locale
      // (ref_classroom_members). GetClassroomMembersUseCase reste utilisé par le
      // handler batch (organisation). Résolu paresseusement (registerOfflineModules).
      getOfflineRosterUseCase: getIt<GetOfflineRosterUseCase>(),
      distributeStudentsToClassroomsUseCase:
          getIt<DistributeStudentsToClassroomsUseCase>(),
      getLevelDistributionOverviewUseCase:
          getIt<GetLevelDistributionOverviewUseCase>(),
    ),
  );

  getIt.registerFactory<ClassroomStatsBloc>(
    () => ClassroomStatsBloc(
      getClassroomStatsUseCase: getIt<GetClassroomStatsUseCase>(),
    ),
  );

  // ── Student ───────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<StudentRemoteDataSource>(
    () => StudentRemoteDataSource(getIt<Dio>()),
  );

  getIt.registerLazySingleton<StudentRepository>(
    () => StudentRepositoryImpl(
      remoteDataSource: getIt<StudentRemoteDataSource>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );

  getIt.registerFactory<UpdateStudentPersonalInfoUseCase>(
    () => UpdateStudentPersonalInfoUseCase(getIt<StudentRepository>()),
  );

  getIt.registerFactory<UpdateStudentAddressUseCase>(
    () => UpdateStudentAddressUseCase(getIt<StudentRepository>()),
  );

  getIt.registerLazySingleton<UpdateStudentAcademicInfoUseCase>(
    () => UpdateStudentAcademicInfoUseCase(getIt<StudentRepository>()),
  );
  getIt.registerFactory<StudentBloc>(
    () => StudentBloc(
      updatePersonalInfoUseCase: getIt<UpdateStudentPersonalInfoUseCase>(),
      updateAddressUseCase: getIt<UpdateStudentAddressUseCase>(),
      updateAcademicInfoUseCase: getIt<UpdateStudentAcademicInfoUseCase>(),
    ),
  );

  // ── Parent ───────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<ParentRemoteDataSource>(
    () => ParentRemoteDataSource(getIt<Dio>()),
  );

  getIt.registerLazySingleton<ParentRepository>(
    () =>
        ParentRepositoryImpl(
              remoteDataSource: getIt<ParentRemoteDataSource>(),
              requiredAuth: getIt<Map<String, dynamic>>(),
              connectivityService: getIt<ConnectivityService>(),
              emergencyContactMirror: getIt<EnrollmentReconciliationDao>(),
            )
            as ParentRepository,
  );

  getIt.registerFactory<UpdateParentUseCase>(
    () => UpdateParentUseCase(getIt<ParentRepository>()),
  );

  getIt.registerFactory<CreateParentUseCase>(
    () => CreateParentUseCase(getIt<ParentRepository>()),
  );

  getIt.registerFactory<UnlinkParentUseCase>(
    () => UnlinkParentUseCase(getIt<ParentRepository>()),
  );

  getIt.registerFactory<SetEmergencyContactUseCase>(
    () => SetEmergencyContactUseCase(getIt<ParentRepository>()),
  );

  getIt.registerFactory<ParentBloc>(
    () => ParentBloc(
      updateParentUseCase: getIt<UpdateParentUseCase>(),
      createParentUseCase: getIt<CreateParentUseCase>(),
      unlinkParentUseCase: getIt<UnlinkParentUseCase>(),
      setEmergencyContactUseCase: getIt<SetEmergencyContactUseCase>(),
    ),
  );

  // ── Enrollment Academic Info ───────────────────────────────────────────────
  getIt.registerLazySingleton<EnrollmentAcademicInfoRemoteDataSource>(
    () => EnrollmentAcademicInfoRemoteDataSource(getIt<Dio>()),
  );

  getIt.registerLazySingleton<EnrollmentAcademicInfoRepository>(
    () => EnrollmentAcademicInfoRepositoryImpl(
      remoteDataSource: getIt<EnrollmentAcademicInfoRemoteDataSource>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );

  getIt.registerFactory<UpdateEnrollmentAcademicInfoUseCase>(
    () => UpdateEnrollmentAcademicInfoUseCase(
      getIt<EnrollmentAcademicInfoRepository>(),
    ),
  );

  getIt.registerFactory<EnrollmentAcademicInfoBloc>(
    () => EnrollmentAcademicInfoBloc(
      updateUseCase: getIt<UpdateEnrollmentAcademicInfoUseCase>(),
    ),
  );

  // ── Finance ───────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<FinanceRemoteDataSource>(
    () => FinanceRemoteDataSource(getIt<Dio>()),
  );

  getIt.registerLazySingleton<FinanceRepository>(
    () => FinanceRepositoryImpl(
      remoteDataSource: getIt<FinanceRemoteDataSource>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );

  getIt.registerLazySingleton<StudentChargesRemoteDataSource>(
    () => StudentChargesRemoteDataSource(getIt<Dio>()),
  );

  getIt.registerLazySingleton<PaymentsRemoteDataSource>(
    () => PaymentsRemoteDataSource(getIt<Dio>()),
  );

  getIt.registerLazySingleton<StudentChargesRepository>(
    () => StudentChargesRepositoryImpl(
      remoteDataSource: getIt<StudentChargesRemoteDataSource>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );

  getIt.registerLazySingleton<PaymentsRepository>(
    () => PaymentsRepositoryImpl(
      remoteDataSource: getIt<PaymentsRemoteDataSource>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );

  getIt.registerFactory<GetFeeTariffsUseCase>(
    () => GetFeeTariffsUseCase(getIt<FinanceRepository>()),
  );

  getIt.registerFactory<GetStudentChargesUseCase>(
    () => GetStudentChargesUseCase(getIt<StudentChargesRepository>()),
  );

  getIt.registerFactory<GetStudentChargesByAcademicYearUseCase>(
    () => GetStudentChargesByAcademicYearUseCase(
      getIt<StudentChargesRepository>(),
    ),
  );

  getIt.registerFactory<GetPaymentAllocationsFromStudentChargesUseCase>(
    () => GetPaymentAllocationsFromStudentChargesUseCase(
      getIt<StudentChargesRepository>(),
    ),
  );

  getIt.registerFactory<GetPaymentsUseCase>(
    () => GetPaymentsUseCase(getIt<PaymentsRepository>()),
  );

  getIt.registerFactory<CreatePaymentUseCase>(
    () => CreatePaymentUseCase(getIt<PaymentsRepository>()),
  );

  getIt.registerFactory<GetPaymentAllocationsUseCase>(
    () => GetPaymentAllocationsUseCase(getIt<PaymentsRepository>()),
  );

  getIt.registerFactory<UpdateStudentChargeExpectedAmountUseCase>(
    () => UpdateStudentChargeExpectedAmountUseCase(
      getIt<StudentChargesRepository>(),
    ),
  );

  getIt.registerFactory<FinanceBloc>(
    () => FinanceBloc(getFeeTariffsUseCase: getIt<GetFeeTariffsUseCase>()),
  );

  // Frais scolaires ▸ Tableau de bord : ce qui a été PERÇU, en devise reçue.
  registerFeesDashboard(getIt);

  // Finances v2 · tableau de bord — dépôt serveur, photo hors ligne, cubits
  // de la page et présence d'un versement pour la fiche du reçu.
  registerFinanceDashboardV2(getIt);

  getIt.registerFactory<StudentChargesBloc>(
    () => StudentChargesBloc(
      getStudentChargesUseCase: getIt<GetStudentChargesUseCase>(),
      getStudentChargesByAcademicYearUseCase:
          getIt<GetStudentChargesByAcademicYearUseCase>(),
      getPaymentAllocationsFromStudentChargesUseCase:
          getIt<GetPaymentAllocationsFromStudentChargesUseCase>(),
      updateStudentChargeExpectedAmountUseCase:
          getIt<UpdateStudentChargeExpectedAmountUseCase>(),
      // FF5 (module offline) : génération des créances provisoires à l'étape
      // Frais du wizard — résolu paresseusement, enregistré par
      // registerOfflineModules avant toute création de bloc.
      initializeChargesUseCase: getIt<InitializeChargesUseCase>(),
      hasFeeGridUseCase: getIt<HasFeeGridUseCase>(),
    ),
  );

  getIt.registerFactory<PaymentsBloc>(
    () => PaymentsBloc(
      getPaymentsUseCase: getIt<GetPaymentsUseCase>(),
      createPaymentUseCase: getIt<CreatePaymentUseCase>(),
      getPaymentAllocationsUseCase: getIt<GetPaymentAllocationsUseCase>(),
    ),
  );

  // Contrôle des frais — lecture 100 % locale (module offline), résolue
  // paresseusement comme les autres dépendances offline.
  getIt.registerFactory<FeeControlBloc>(
    () => FeeControlBloc(
      search: getIt<SearchLocalEnrollmentsUseCase>(),
      getPositions: getIt<GetRecoveryPositionsUseCase>(),
      getNatures: getIt<GetFeeNaturesForYearUseCase>(),
      getClassrooms: getIt<GetOfflineClassroomsUseCase>(),
      getRoster: getIt<GetOfflineRosterUseCase>(),
      getComposedRosters: getIt<GetComposedRostersUseCase>(),
    ),
  );

  // ── Documents (éditique) ──────────────────────────────────────────────────
  // Socle d'émission des pièces PDF. Aucune présentation à ce stade : les
  // consommateurs (détail Facturation, détail Inscription, module Documents)
  // viendront dans un lot suivant.
  getIt.registerLazySingleton<EditiqueRemoteDataSource>(
    () => EditiqueRemoteDataSource(getIt<Dio>()),
  );

  getIt.registerLazySingleton<EditiqueRepository>(
    () => EditiqueRepositoryImpl(
      remoteDataSource: getIt<EditiqueRemoteDataSource>(),
      connectivityService: getIt<ConnectivityService>(),
      requiredAuth: RequestOptionsExtra.auth(),
      // Enregistré plus bas, par le registrar offline Documents : la résolution
      // est paresseuse, donc l'ordre ne pose pas de problème. C'est ce cache
      // qui rend une pièce consultable hors ligne — et ce repository est le
      // seul à l'alimenter tant que le pull de métadonnées n'existe pas.
      cache: getIt<EditiqueDocumentCache>(),
      currentUser: getIt<CurrentUserContext>(),
    ),
  );

  getIt.registerFactory<EmitEnrollmentAttestationUseCase>(
    () => EmitEnrollmentAttestationUseCase(getIt<EditiqueRepository>()),
  );

  getIt.registerFactory<EmitEnrollmentSheetUseCase>(
    () => EmitEnrollmentSheetUseCase(getIt<EditiqueRepository>()),
  );

  getIt.registerFactory<EmitNotePerceptionUseCase>(
    () => EmitNotePerceptionUseCase(getIt<EditiqueRepository>()),
  );

  getIt.registerFactory<EmitPaymentReceiptUseCase>(
    () => EmitPaymentReceiptUseCase(getIt<EditiqueRepository>()),
  );

  getIt.registerFactory<EmitAccountStatementUseCase>(
    () => EmitAccountStatementUseCase(getIt<EditiqueRepository>()),
  );

  getIt.registerFactory<EmitFinancialClearanceUseCase>(
    () => EmitFinancialClearanceUseCase(getIt<EditiqueRepository>()),
  );

  getIt.registerFactory<RestituteDocumentUseCase>(
    () => RestituteDocumentUseCase(getIt<EditiqueRepository>()),
  );

  getIt.registerFactory<ReissueDocumentUseCase>(
    () => ReissueDocumentUseCase(getIt<EditiqueRepository>()),
  );

  getIt.registerFactory<EditiqueDocumentBloc>(
    () => EditiqueDocumentBloc(
      emitEnrollmentAttestationUseCase:
          getIt<EmitEnrollmentAttestationUseCase>(),
      emitEnrollmentSheetUseCase: getIt<EmitEnrollmentSheetUseCase>(),
      emitNotePerceptionUseCase: getIt<EmitNotePerceptionUseCase>(),
      emitPaymentReceiptUseCase: getIt<EmitPaymentReceiptUseCase>(),
      emitAccountStatementUseCase: getIt<EmitAccountStatementUseCase>(),
      emitFinancialClearanceUseCase: getIt<EmitFinancialClearanceUseCase>(),
      restituteDocumentUseCase: getIt<RestituteDocumentUseCase>(),
      reissueDocumentUseCase: getIt<ReissueDocumentUseCase>(),
    ),
  );

  // ── Impression thermique du ticket provisoire (ADR-012 L2.4) ──────────────
  // Tout est paresseux et rien n'est touché à l'enregistrement : construire ces
  // objets ne réveille aucun adaptateur Bluetooth et ne lit aucune permission.
  // Le premier contact avec la plateforme est l'appui sur « Imprimer ».
  getIt.registerLazySingleton<ThermalPrinterChannel>(
    () => const PrintBluetoothThermalChannel(),
  );
  getIt.registerLazySingleton<ThermalPrinterPermission>(
    () => const PermissionHandlerThermalPermission(),
  );
  getIt.registerLazySingleton<ThermalPrinterPermissionDetails>(
    () => const PermissionHandlerThermalPermission(),
  );
  // L'adaptateur consulte la permission pour CONSTATER `BLUETOOTH_SCAN`, que le
  // canal natif ne sait pas voir. Sans elle, il déclarerait tout prêt et
  // l'impression échouerait en désignant la mauvaise cause.
  // L'imprimante et les exemplaires de cette tablette (Finances ▸ Imprimante
  // de tickets) : propres à l'appareil, jamais synchronisés.
  getIt.registerLazySingleton<TicketPrinterSettingsStore>(
    () => SecureTicketPrinterSettingsStore(getIt<FlutterSecureStorage>()),
  );
  getIt.registerLazySingleton<ThermalPrinterPort>(
    () => ThermalPrinterAdapter(
      getIt<ThermalPrinterChannel>(),
      getIt<ThermalPrinterPermission>(),
    ),
  );
  // Mémoire d'imprimante du banc de calage, distincte de celle des guichets
  // (`TicketPrinterSettingsStore`). Enregistrée sous `kDebugMode`
  // comme les routes qu'elle sert, donc absente du build release.
  if (kDebugMode) {
    getIt.registerLazySingleton<TicketBenchPrinterStore>(
      () => TicketBenchPrinterStore(getIt<FlutterSecureStorage>()),
    );
  }

  // ── Capture de pièces (caméra, photo ou PDF importés) ──────────────────────
  registerDocumentCapture(getIt);

  // ── Attendance ────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<AttendanceRemoteDataSource>(
    () => AttendanceRemoteDataSource(getIt<Dio>()),
  );

  getIt.registerLazySingleton<AttendanceRepository>(
    () => AttendanceRepositoryImpl(
      remoteDataSource: getIt<AttendanceRemoteDataSource>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );

  getIt.registerFactory<GetAttendanceUseCase>(
    () => GetAttendanceUseCase(getIt<AttendanceRepository>()),
  );

  // ── Attendance stats (tableau de bord présence école-wide) ──────────────────
  getIt.registerLazySingleton<AttendanceStatsRemoteDataSource>(
    () => AttendanceStatsRemoteDataSource(getIt<Dio>()),
  );

  getIt.registerLazySingleton<AttendanceStatsRepository>(
    () => AttendanceStatsRepositoryImpl(
      remoteDataSource: getIt<AttendanceStatsRemoteDataSource>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );

  getIt.registerFactory<GetAttendanceOverviewUseCase>(
    () => GetAttendanceOverviewUseCase(getIt<AttendanceStatsRepository>()),
  );

  getIt.registerFactory<AttendanceOverviewBloc>(
    () => AttendanceOverviewBloc(
      getAttendanceOverviewUseCase: getIt<GetAttendanceOverviewUseCase>(),
    ),
  );

  getIt.registerLazySingleton<DisciplinaryCaseRemoteDataSource>(
    () => DisciplinaryCaseRemoteDataSource(getIt<Dio>()),
  );

  getIt.registerLazySingleton<DisciplinaryCaseRepository>(
    () => DisciplinaryCaseRepositoryImpl(
      remoteDataSource: getIt<DisciplinaryCaseRemoteDataSource>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );

  getIt.registerFactory<GetDisciplinaryCaseListUseCase>(
    () => GetDisciplinaryCaseListUseCase(getIt<DisciplinaryCaseRepository>()),
  );

  getIt.registerFactory<GetDisciplinaryCaseDetailUseCase>(
    () => GetDisciplinaryCaseDetailUseCase(getIt<DisciplinaryCaseRepository>()),
  );

  getIt.registerFactory<CreateDisciplinaryCaseUseCase>(
    () => CreateDisciplinaryCaseUseCase(getIt<DisciplinaryCaseRepository>()),
  );

  getIt.registerFactory<DisciplinaryCaseBloc>(
    () => DisciplinaryCaseBloc(
      getDisciplinaryCaseListUseCase: getIt<GetDisciplinaryCaseListUseCase>(),
      getDisciplinaryCaseDetailUseCase:
          getIt<GetDisciplinaryCaseDetailUseCase>(),
      createDisciplinaryCaseUseCase: getIt<CreateDisciplinaryCaseUseCase>(),
    ),
  );

  // ── Configuration (mise en service de l'école) ──────────────────────────────
  getIt.registerLazySingleton<ProvisioningRemoteDataSource>(
    () => ProvisioningRemoteDataSource(getIt<Dio>()),
  );

  // Singleton, et c'est intentionnel : le repository porte le cache de session
  // des deux catalogues (D-9 du plan). En `registerFactory`, chaque étape de
  // l'assistant repartirait d'un cache vide et rappellerait le serveur.
  getIt.registerLazySingleton<ProvisioningRepository>(
    () => ProvisioningRepositoryImpl(
      remote: getIt<ProvisioningRemoteDataSource>(),
      currentUser: getIt<CurrentUserContext>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );

  // `registerFactory` (règle non négociable) : le bloc porte le brouillon en
  // cours d'édition. En singleton, rouvrir l'assistant reprendrait un état
  // qu'on croyait quitté.
  getIt.registerFactory<ConfigurationBloc>(
    () => ConfigurationBloc(
      repository: getIt<ProvisioningRepository>(),
      draftRepository: getIt<ProvisioningDraftRepository>(),
    ),
  );

  getIt.registerFactory<SchoolIdentityFormCubit>(
    () => SchoolIdentityFormCubit(repository: getIt<ProvisioningRepository>()),
  );

  // ── Academics (cours de l'enseignant connecté) ──────────────────────────────
  getIt.registerLazySingleton<CourseRemoteDataSource>(
    () => CourseRemoteDataSource(getIt<Dio>()),
  );

  // Online concret (conservé pour la délégation détail/création par l'impl
  // offline tant que NF-7b (c)/(d) ne sont pas faits).
  getIt.registerLazySingleton<CourseRepositoryImpl>(
    () => CourseRepositoryImpl(
      remoteDataSource: getIt<CourseRemoteDataSource>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );
  // OFFLINE-FIRST (NF-7b a) : getMyCourses lu en LOCAL ; détail/création encore
  // délégués online. Impl offline enregistrée dans registerAcademicsOffline.
  getIt.registerLazySingleton<CourseRepository>(
    () => getIt<CourseOfflineRepositoryImpl>(),
  );

  getIt.registerFactory<GetMyCoursesUseCase>(
    () => GetMyCoursesUseCase(getIt<CourseRepository>()),
  );

  getIt.registerFactory<GetCoursNotationDetailUseCase>(
    () => GetCoursNotationDetailUseCase(getIt<CourseRepository>()),
  );

  getIt.registerFactory<CreateEvaluationUseCase>(
    () => CreateEvaluationUseCase(getIt<CourseRepository>()),
  );

  getIt.registerFactory<CourseBloc>(
    () => CourseBloc(getMyCoursesUseCase: getIt<GetMyCoursesUseCase>()),
  );

  getIt.registerFactory<CoursNotationBloc>(
    () => CoursNotationBloc(
      getCoursNotationDetailUseCase: getIt<GetCoursNotationDetailUseCase>(),
    ),
  );

  getIt.registerFactory<CreateEvaluationBloc>(
    () => CreateEvaluationBloc(
      createEvaluationUseCase: getIt<CreateEvaluationUseCase>(),
    ),
  );

  // ── Academics — Notation : saisie des notes (grille + saisie par élève) ─────
  // OFFLINE-FIRST (NF-7b) : la grille se lit en LOCAL (notes locales + roster) et
  // la saisie passe par l'outbox (régime C). L'impl offline est enregistrée dans
  // `registerAcademicsOffline` ; résolue en lazy → dispo au 1er accès. L'impl
  // online `NotationRepositoryImpl` reste en code (dormante, non enregistrée).
  getIt.registerLazySingleton<NotationRepository>(
    () => getIt<NotationOfflineRepositoryImpl>(),
  );

  getIt.registerFactory<GetNotesElevesUseCase>(
    () => GetNotesElevesUseCase(getIt<NotationRepository>()),
  );

  getIt.registerFactory<SaisirNoteUseCase>(
    () => SaisirNoteUseCase(getIt<NotationRepository>()),
  );

  getIt.registerFactory<SaisieNotesBloc>(
    () => SaisieNotesBloc(
      getNotesElevesUseCase: getIt<GetNotesElevesUseCase>(),
      saisirNoteUseCase: getIt<SaisirNoteUseCase>(),
    ),
  );

  // ── Academics — Notation : consultation des notes par élève (lecture seule) ─
  // Réutilise GetNotesElevesUseCase (même endpoint que la grille de saisie) ;
  // l'en-tête Evaluation est fourni par l'écran appelant, pas rechargé ici.
  getIt.registerFactory<EvaluationNotesBloc>(
    () => EvaluationNotesBloc(
      getNotesElevesUseCase: getIt<GetNotesElevesUseCase>(),
    ),
  );

  // ── Academics — Évaluation : pilotage (sujet, copie, publication) ──────────
  // Le dépôt du sujet est enregistré par `registerEvaluationSujet` (offline).
  getIt.registerFactory<GetEvaluationSujetUseCase>(
    () => GetEvaluationSujetUseCase(getIt<EvaluationSujetRepository>()),
  );

  getIt.registerFactory<SaveEvaluationSujetUseCase>(
    () => SaveEvaluationSujetUseCase(getIt<EvaluationSujetRepository>()),
  );

  getIt.registerFactory<ResendSujetWithoutMaxUseCase>(
    () => ResendSujetWithoutMaxUseCase(getIt<EvaluationSujetRepository>()),
  );

  getIt.registerFactory<GetCopieLogUseCase>(
    () => GetCopieLogUseCase(getIt<EvaluationCopieRepository>()),
  );

  getIt.registerFactory<LogCopieDiffusionUseCase>(
    () => LogCopieDiffusionUseCase(getIt<EvaluationCopieRepository>()),
  );

  getIt.registerFactory<CopieBloc>(
    () => CopieBloc(
      getCopieLogUseCase: getIt<GetCopieLogUseCase>(),
      logCopieDiffusionUseCase: getIt<LogCopieDiffusionUseCase>(),
    ),
  );

  getIt.registerFactory<GetPublicationContextUseCase>(
    () =>
        GetPublicationContextUseCase(getIt<EvaluationPublicationRepository>()),
  );

  getIt.registerFactory<PublishEvaluationUseCase>(
    () => PublishEvaluationUseCase(getIt<EvaluationPublicationRepository>()),
  );

  getIt.registerFactory<WithdrawPublicationUseCase>(
    () => WithdrawPublicationUseCase(getIt<EvaluationPublicationRepository>()),
  );

  getIt.registerFactory<PublicationBloc>(
    () => PublicationBloc(
      getPublicationContextUseCase: getIt<GetPublicationContextUseCase>(),
      publishEvaluationUseCase: getIt<PublishEvaluationUseCase>(),
      withdrawPublicationUseCase: getIt<WithdrawPublicationUseCase>(),
    ),
  );

  getIt.registerFactory<EvalDetailBloc>(
    () => EvalDetailBloc(
      getEvaluationSujetUseCase: getIt<GetEvaluationSujetUseCase>(),
      getNotesElevesUseCase: getIt<GetNotesElevesUseCase>(),
      saveEvaluationSujetUseCase: getIt<SaveEvaluationSujetUseCase>(),
      resendSujetWithoutMaxUseCase: getIt<ResendSujetWithoutMaxUseCase>(),
    ),
  );

  // ── Schedule (emploi du temps — endpoints authentifiés) ─────────────────────
  getIt.registerLazySingleton<ScheduleRemoteDataSource>(
    () => ScheduleRemoteDataSource(getIt<Dio>()),
  );

  // Online concret (conservé pour la délégation grille/écritures admin par
  // l'impl offline).
  getIt.registerLazySingleton<ScheduleRepositoryImpl>(
    () => ScheduleRepositoryImpl(
      remoteDataSource: getIt<ScheduleRemoteDataSource>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );
  // OFFLINE-FIRST (NF-7b b) : getMyTimetable composé en LOCAL ; grille admin +
  // écritures encore online. Impl offline dans registerAcademicsOffline.
  getIt.registerLazySingleton<ScheduleRepository>(
    () => getIt<ScheduleOfflineRepositoryImpl>(),
  );

  getIt.registerFactory<GetMyTimetableUseCase>(
    () => GetMyTimetableUseCase(getIt<ScheduleRepository>()),
  );

  getIt.registerFactory<GetClassroomGridUseCase>(
    () => GetClassroomGridUseCase(getIt<ScheduleRepository>()),
  );

  getIt.registerFactory<CreateTimeSlotUseCase>(
    () => CreateTimeSlotUseCase(getIt<ScheduleRepository>()),
  );

  getIt.registerFactory<TimetableBloc>(
    () => TimetableBloc(
      getMyTimetable: getIt<GetMyTimetableUseCase>(),
      getClassroomGrid: getIt<GetClassroomGridUseCase>(),
    ),
  );

  // ── Résultats : grandes périodes d'une classe (saisie, palmarès, bulletins) ──
  getIt.registerLazySingleton<ResultatsRemoteDataSource>(
    () => ResultatsRemoteDataSource(getIt<Dio>()),
  );

  getIt.registerLazySingleton<ResultatsRepository>(
    () => ResultatsRepositoryImpl(
      remoteDataSource: getIt<ResultatsRemoteDataSource>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
      connectivity: getIt<ConnectivityService>(),
    ),
  );

  getIt.registerFactory<GetPeriodesScolairesUseCase>(
    () => GetPeriodesScolairesUseCase(getIt<ResultatsRepository>()),
  );

  getIt.registerFactory<CoteSaisieBloc>(
    () => CoteSaisieBloc(getIt<CotesRepository>()),
  );
  getIt.registerFactory<CoteSaveCubit>(
    () => CoteSaveCubit(getIt<CotesRepository>()),
  );
  getIt.registerFactory<PeriodesScolairesBloc>(
    () => PeriodesScolairesBloc(
      getPeriodesScolaires: getIt<GetPeriodesScolairesUseCase>(),
    ),
  );

  // ── Palmarès et fiches centralisatrices (en ligne, composés par le serveur)
  getIt.registerLazySingleton<ResultatsEditionsApi>(
    () => ResultatsEditionsApi(getIt<Dio>(), getIt<Map<String, dynamic>>()),
  );
  getIt.registerLazySingleton<ResultatsEditionsRepository>(
    () => ResultatsEditionsRepositoryImpl(
      api: getIt<ResultatsEditionsApi>(),
      connectivity: getIt<ConnectivityService>(),
    ),
  );
  getIt.registerLazySingleton<PalmaresRepository>(
    () => PalmaresRepositoryImpl(
      api: getIt<ResultatsEditionsApi>(),
      connectivity: getIt<ConnectivityService>(),
    ),
  );
  getIt.registerFactory<PalmaresCubit>(
    () => PalmaresCubit(getIt<ResultatsEditionsRepository>()),
  );
  getIt.registerFactory<PalmaresProclamationCubit>(
    () => PalmaresProclamationCubit(getIt<PalmaresRepository>()),
  );
  getIt.registerFactory<PalmaresViewCubit>(PalmaresViewCubit.new);
  getIt.registerFactory<PalmaresPrintCubit>(PalmaresPrintCubit.new);
  getIt.registerFactory<PalmaresGridCubit>(
    () => PalmaresGridCubit(getIt<PalmaresRepository>()),
  );
  getIt.registerFactory<PalmaresSheetCubit>(
    () => PalmaresSheetCubit(getIt<PalmaresRepository>()),
  );
  getIt.registerFactory<PalmaresBranchesCubit>(
    () => PalmaresBranchesCubit(getIt<PalmaresRepository>()),
  );
  getIt.registerFactory<PalmaresLeadersCubit>(
    () => PalmaresLeadersCubit(getIt<PalmaresRepository>()),
  );
  getIt.registerFactory<FicheCentralisatriceCubit>(
    () => FicheCentralisatriceCubit(getIt<ResultatsEditionsRepository>()),
  );

  // ── Bulletins scellés : clôture (tâche serveur), liste et PDF lus en
  // ligne puis gardés sur la tablette (base de l'école + magasin chiffré).
  getIt.registerLazySingleton<BulletinsApi>(
    () => BulletinsApi(getIt<Dio>(), getIt<Map<String, dynamic>>()),
  );
  getIt.registerLazySingleton<EncryptedBlobStore>(
    instanceName: AppConstants.bulletinsCacheDirectoryName,
    () => EncryptedBlobStore(
      directoryName: AppConstants.bulletinsCacheDirectoryName,
      files: platformBlobFiles(AppConstants.bulletinsCacheDirectoryName),
      keyService: BlobKeyService(
        getIt<FlutterSecureStorage>(),
        storageKey: AppConstants.bulletinsCacheKeyStorageKey,
      ),
      // Clé neuve : les fichiers sont partis, l'index de l'école les suit.
      onKeyRotated: () => getIt<BulletinsLocalStore>().forgetAllPdfs(),
    ),
  );
  getIt.registerLazySingleton<BulletinsLocalStore>(
    () => BulletinsLocalStore(
      db: getIt<Database>(),
      blobs: getIt<EncryptedBlobStore>(
        instanceName: AppConstants.bulletinsCacheDirectoryName,
      ),
      ids: getIt<IdGenerator>(),
    ),
  );
  getIt.registerLazySingleton<BulletinsRepository>(
    () => BulletinsRepositoryImpl(
      api: getIt<BulletinsApi>(),
      connectivity: getIt<ConnectivityService>(),
      local: getIt<BulletinsLocalStore>(),
    ),
  );
  getIt.registerFactory<BulletinsCubit>(
    () => BulletinsCubit(
      getIt<GetPeriodesScolairesUseCase>(),
      getIt<BulletinsRepository>(),
    ),
  );
  getIt.registerFactory<ClotureCubit>(
    () => ClotureCubit(getIt<BulletinsRepository>()),
  );
  getIt.registerFactory<BulletinPrintCubit>(
    () => BulletinPrintCubit(
      getIt<BulletinsRepository>(),
      getIt<ClassResultsRepository>(),
    ),
  );
  getIt.registerFactory<BulletinsCibleCubit>(
    () => BulletinsCibleCubit(
      getIt<BulletinsRepository>(),
      getIt<ClassResultsRepository>(),
    ),
  );
  getIt.registerFactory<BulletinsViewCubit>(BulletinsViewCubit.new);
  getIt.registerFactory<BulletinsRemiseCubit>(
    () => BulletinsRemiseCubit(getIt<BulletinsRepository>()),
  );
  getIt.registerFactory<BulletinPreviewCubit>(
    () => BulletinPreviewCubit(
      getIt<BulletinsRepository>(),
      getIt<ClassResultsRepository>(),
    ),
  );
  getIt.registerFactory<BulletinDocumentCubit>(
    () => BulletinDocumentCubit(
      getIt<BulletinsRepository>(),
      getIt<ClassResultsRepository>(),
    ),
  );

  // ── Résultats ▸ Documents ───────────────────────────────────────────────────
  getIt.registerLazySingleton<ResultDocumentsApi>(
    () => ResultDocumentsApi(getIt<Dio>(), getIt<Map<String, dynamic>>()),
  );
  getIt.registerLazySingleton<ResultDocumentsRepository>(
    () => ResultDocumentsRepositoryImpl(
      api: getIt<ResultDocumentsApi>(),
      connectivity: getIt<ConnectivityService>(),
    ),
  );
  getIt.registerFactory<DocumentsViewCubit>(DocumentsViewCubit.new);
  getIt.registerFactory<DocumentsFriseCubit>(
    () => DocumentsFriseCubit(getIt<PalmaresRepository>()),
  );
  getIt.registerFactory<DocumentsRosterCubit>(
    () => DocumentsRosterCubit(getIt<ClassroomOfflineRepository>()),
  );
  getIt.registerFactory<DocumentPreviewCubit>(
    () => DocumentPreviewCubit(getIt<ResultDocumentsRepository>()),
  );
  getIt.registerFactory<DocumentGenerationCubit>(
    () => DocumentGenerationCubit(
      getIt<ResultDocumentsRepository>(),
      getIt<IdGenerator>(),
    ),
  );
  getIt.registerFactory<DocumentHistoryCubit>(
    () => DocumentHistoryCubit(getIt<ResultDocumentsRepository>()),
  );
  getIt.registerFactory<DocumentOpenCubit>(
    () => DocumentOpenCubit(getIt<ResultDocumentsRepository>()),
  );

  // ── Modules offline (branches A/B) ──────────────────────────────────────────
  // Enregistre les DataSources locales, repositories offline-first, handlers
  // d'outbox et BLoCs de chaque branche. Point d'extension additif.
  registerOfflineModules(getIt);

  // ── Contexte académique (remplace le module `bootstrap`) ────────────────────
  // Lecture 100% locale du référentiel Inscription déjà pullé
  // (`ref_academic_years`/`ref_school_level_groups`/`ref_school_levels`),
  // scopée à l'école courante. Dépend de `registerOfflineModules` ci-dessus
  // (résolution paresseuse : l'ordre textuel importe peu, mais logiquement
  // c'est un point d'extension du socle offline).
  getIt.registerLazySingleton<AcademicYearContextRepository>(
    () => AcademicYearContextRepositoryImpl(
      referentialDao: getIt<EnrollmentReferentialDao>(),
      pullRepository: getIt<EnrollmentPullRepository>(),
      connectivity: getIt<ConnectivityService>(),
      currentUser: getIt<CurrentUserContext>(),
      scope: getIt<TenantScope>(),
    ),
  );

  getIt.registerFactory<AcademicYearContextBloc>(
    () => AcademicYearContextBloc(
      repository: getIt<AcademicYearContextRepository>(),
    ),
  );

  getIt.registerFactory<AcademicYearPreviousContextBloc>(
    () => AcademicYearPreviousContextBloc(
      repository: getIt<AcademicYearContextRepository>(),
    ),
  );

  // ── Identité de l'établissement ─────────────────────────────────────────────
  // Lecture locale de `ref_school` (même DAO référentiel que le contexte
  // académique) et de `school_logo_cache` pour le sceau, scopées à l'école de
  // la session. Aucun pull propre : les deux caches sont remplis par le pull
  // référentiel, tirage des octets du logo compris.
  getIt.registerLazySingleton<SchoolRepository>(
    () => SchoolRepositoryImpl(
      referentialDao: getIt<EnrollmentReferentialDao>(),
      logoCache: getIt<SchoolLogoCacheDao>(),
      currentUser: getIt<CurrentUserContext>(),
    ),
  );

  // Le défaut d'exemplaires d'un ticket : le réglage de la tablette, sinon
  // celui de l'école (`ref_school`), sinon un exemplaire.
  // Finances ▸ Imprimante de tickets.
  getIt.registerFactory<TicketPrinterSettingsCubit>(
    () => TicketPrinterSettingsCubit(
      getIt<ThermalPrinterPort>(),
      getIt<ThermalPrinterPermission>(),
      getIt<ThermalPrinterPermissionDetails>(),
      getIt<TicketPrinterSettingsStore>(),
      getIt<ResolveTicketCopiesUseCase>(),
      thermal: !printsTicketsThroughSpooler,
    ),
  );
  getIt.registerFactory<ResolveTicketCopiesUseCase>(
    () => ResolveTicketCopiesUseCase(
      getIt<SchoolRepository>(),
      device: getIt<TicketPrinterSettingsStore>(),
    ),
  );

  // Factory, comme tout BLoC — et comme `SyncStatusCubit`, qui tient pourtant
  // une instance unique app-lifetime : c'est `main.dart` qui la tient, la
  // fournit à tout l'arbre par `.value` et la ferme dans son `dispose`. Un
  // singleton fermé là serait resservi, déjà mort, au montage suivant : `load`
  // y devient muet (`isClosed`), et la marque ne se relit plus jamais.
  getIt.registerFactory<SchoolIdentityCubit>(
    () => SchoolIdentityCubit(repository: getIt<SchoolRepository>()),
  );
}
