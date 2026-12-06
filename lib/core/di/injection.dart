import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';

import '../../features/auth/data/datasources/device_owner_local_data_source.dart';
import '../../features/auth/data/repositories/fake_auth_repository.dart';
import '../../features/auth/data/repositories/firebase_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/export/data/repositories/export_repository_impl.dart';
import '../../features/export/domain/repositories/export_repository.dart';
import '../../features/export/presentation/bloc/export_bloc.dart';
import '../../features/feedback/data/repositories/feedback_repository_impl.dart';
import '../../features/feedback/data/services/media_picker_service.dart';
import '../../features/feedback/domain/repositories/feedback_repository.dart';
import '../../features/feedback/presentation/bloc/feedback_flow_bloc.dart';
import '../database/database_service.dart';
import '../services/biometric_service.dart';
import '../services/device_info_service.dart';
import '../services/scoped_storage_service.dart';

final sl = GetIt.instance;

void configureDependencies({required bool useFakeAuth}) {
  // Core services
  sl
    ..registerLazySingleton(DatabaseService.new)
    ..registerLazySingleton(ScopedStorageService.new)
    ..registerLazySingleton(() => BiometricService(LocalAuthentication()))
    ..registerLazySingleton(() => DeviceInfoService(DeviceInfoPlugin()));

  // Auth
  sl
    ..registerLazySingleton(() => DeviceOwnerLocalDataSource(sl()))
    ..registerLazySingleton<AuthRepository>(
      () => useFakeAuth
          ? FakeAuthRepository()
          : FirebaseAuthRepository(
              firebaseAuth: FirebaseAuth.instance,
              googleSignIn: GoogleSignIn.instance,
              ownerDataSource: sl(),
            ),
    )
    ..registerFactory(() => AuthBloc(sl(), sl()));

  // Feedback
  sl
    ..registerLazySingleton(() => MediaPickerService(ImagePicker()))
    ..registerLazySingleton<FeedbackRepository>(
      () => FeedbackRepositoryImpl(sl(), sl()),
    )
    ..registerFactory(
      () => FeedbackFlowBloc(
        repository: sl(),
        mediaPicker: sl(),
        deviceInfo: sl(),
      ),
    );

  // Export
  sl
    ..registerLazySingleton<ExportRepository>(
      () => ExportRepositoryImpl(sl(), sl()),
    )
    ..registerFactory(() => ExportBloc(repository: sl(), biometric: sl()));
}
