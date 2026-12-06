import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../features/auth/data/datasources/device_owner_local_data_source.dart';
import '../../features/auth/data/repositories/fake_auth_repository.dart';
import '../../features/auth/data/repositories/firebase_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/user_details/data/repositories/feedback_user_repository_impl.dart';
import '../../features/user_details/domain/repositories/feedback_user_repository.dart';
import '../../features/user_details/presentation/bloc/user_details_bloc.dart';
import '../database/database_service.dart';

final sl = GetIt.instance;

void configureDependencies({required bool useFakeAuth}) {
  // Core
  sl.registerLazySingleton(DatabaseService.new);

  // Auth
  sl.registerLazySingleton(() => DeviceOwnerLocalDataSource(sl()));
  sl.registerLazySingleton<AuthRepository>(
    () => useFakeAuth
        ? FakeAuthRepository()
        : FirebaseAuthRepository(
            firebaseAuth: FirebaseAuth.instance,
            googleSignIn: GoogleSignIn.instance,
            ownerDataSource: sl(),
          ),
  );
  sl.registerFactory(() => AuthBloc(sl()));

  // User details
  sl.registerLazySingleton<FeedbackUserRepository>(
    () => FeedbackUserRepositoryImpl(sl()),
  );
  sl.registerFactory(() => UserDetailsBloc(sl()));
}
