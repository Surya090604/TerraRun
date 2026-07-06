import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/di/providers.dart';
import 'datasources/auth_remote_data_source.dart';
import 'datasources/firebase_auth_data_source.dart';
import 'repositories/auth_repository_impl.dart';

part 'auth_providers.g.dart';

@Riverpod(keepAlive: true)
AuthRemoteDataSource authRemoteDataSource(Ref ref) => AuthRemoteDataSource(ref.watch(dioProvider));

@Riverpod(keepAlive: true)
FirebaseAuthDataSource firebaseAuthDataSource(Ref ref) => FirebaseAuthDataSource();

@Riverpod(keepAlive: true)
AuthRepositoryImpl concreteAuthRepository(Ref ref) => AuthRepositoryImpl(
      remoteDataSource: ref.watch(authRemoteDataSourceProvider),
      firebaseAuthDataSource: ref.watch(firebaseAuthDataSourceProvider),
      tokenStorage: ref.watch(secureTokenStorageProvider),
    );
