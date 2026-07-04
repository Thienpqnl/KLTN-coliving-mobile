import 'package:flutter_application_kltn/core/network/api_client.dart';
import 'package:flutter_application_kltn/core/services/geocoding_service.dart';
import 'package:flutter_application_kltn/core/services/notification_service.dart';
import 'package:flutter_application_kltn/core/storage/token_storage.dart';
import 'package:flutter_application_kltn/features/auth/data/datasource/auth_remote_datasource.dart';
import 'package:flutter_application_kltn/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_application_kltn/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_kltn/features/auth/domain/usecase/login_usecase.dart';
import 'package:flutter_application_kltn/features/auth/domain/usecase/register_usecase.dart';
import 'package:flutter_application_kltn/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_application_kltn/features/host/data/datasources/host_remote_data_source_impl.dart';
import 'package:flutter_application_kltn/features/host/data/datasources/host_remove_datasources.dart';
import 'package:flutter_application_kltn/features/host/data/repositories/host_repository_impl.dart';
import 'package:flutter_application_kltn/features/host/domain/repositories/host_repository.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_bookings/host_bookings_bloc.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_bloc.dart';
import 'package:flutter_application_kltn/features/notification/data/datasources/notification_local_datasource.dart';
import 'package:flutter_application_kltn/features/notification/data/repositories/notification_repository_impl.dart';
import 'package:flutter_application_kltn/features/notification/domain/repositories/notification_repository.dart';
import 'package:flutter_application_kltn/features/notification/domain/usecases/notification_usecases.dart';
import 'package:flutter_application_kltn/features/notification/presentation/bloc/notification_bloc.dart';
import 'package:flutter_application_kltn/features/occupancy/data/datasources/occupancy_remote_datasource.dart';
import 'package:flutter_application_kltn/features/occupancy/data/repositories/occupancy_repository_impl.dart';
import 'package:flutter_application_kltn/features/occupancy/domain/repositories/occupancy_repository.dart';
import 'package:flutter_application_kltn/features/occupancy/presentation/bloc/occupancy_bloc.dart';
import 'package:flutter_application_kltn/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:flutter_application_kltn/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_application_kltn/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:flutter_application_kltn/features/room/data/datasources/room_remote_datasource.dart';
import 'package:flutter_application_kltn/features/room/data/repositories/room_repositories_imp.dart';
import 'package:flutter_application_kltn/features/room/domain/repositories/room_repositories.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/detail/detail_bloc.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/matching/matching_bloc.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/room_bloc.dart';
import 'package:flutter_application_kltn/features/shared_resources/data/datasources/shared_resource_remote_datasource.dart';
import 'package:flutter_application_kltn/features/shared_resources/data/repositories/shared_resource_repository_impl.dart';
import 'package:flutter_application_kltn/features/shared_resources/domain/repositories/shared_resource_repository.dart';
import 'package:flutter_application_kltn/features/shared_resources/presentation/bloc/shared_resource_bloc.dart';
import 'package:flutter_application_kltn/features/utility_bills/data/datasources/utility_bill_remote_datasource.dart';
import 'package:flutter_application_kltn/features/utility_bills/data/repositories/utility_bill_repository_impl.dart';
import 'package:flutter_application_kltn/features/utility_bills/domain/repositories/utility_bill_repository.dart';
import 'package:flutter_application_kltn/features/utility_bills/presentation/bloc/utility_bill_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

Future<void> setupLocator() async {
  // 1. Storage & Network
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  getIt.registerLazySingleton<TokenStorage>(
    () => TokenStorage(getIt<FlutterSecureStorage>()),
  );

  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(tokenStorage: getIt<TokenStorage>()),
  );

  getIt.registerLazySingleton<GeocodingService>(
    () => GeocodingService(apiClient: getIt<ApiClient>()),
  );

  // 2. Auth Module
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt<AuthRemoteDataSource>(),
      tokenStorage: getIt<TokenStorage>(),
    ),
  );

  getIt.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<RegisterUsecase>(
    () => RegisterUsecase(getIt<AuthRepository>()),
  );

  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      loginUseCase: getIt<LoginUseCase>(),
      registerUseCase: getIt<RegisterUsecase>(),
      tokenStorage: getIt<TokenStorage>(),
    ),
  );

  // 3. Profile Module
  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(apiClient: getIt<ApiClient>()),
  );

  getIt.registerFactory<ProfileBloc>(
    () => ProfileBloc(
      repository: getIt<ProfileRepository>(),
      tokenStorage: getIt<TokenStorage>(),
    ),
  );

  // 4. Room Module
  getIt.registerLazySingleton<RoomRemoteDataSource>(
    () => RoomRemoteDataSourceImpl(apiClient: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<RoomRepository>(
    () => RoomRepositoryImpl(remoteDataSource: getIt<RoomRemoteDataSource>()),
  );

  getIt.registerLazySingleton<HostRemoteDataSource>(
    () => HostRemoteDataSourceImpl(apiClient: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<HostRepository>(
    () => HostRepositoryImpl(remoteDataSource: getIt<HostRemoteDataSource>()),
  );

  getIt.registerFactory<HostRoomsBloc>(
    () => HostRoomsBloc(repository: getIt<HostRepository>()),
  );

  getIt.registerFactory<HostBookingsBloc>(
    () => HostBookingsBloc(repository: getIt<HostRepository>()),
  );
  getIt.registerFactory<RoomBloc>(
    () => RoomBloc(repository: getIt<RoomRepository>()),
  );

  getIt.registerFactory<DetailBloc>(
    () => DetailBloc(repository: getIt<RoomRepository>()),
  );

  getIt.registerFactory<MatchingBloc>(
    () => MatchingBloc(repository: getIt<RoomRepository>()),
  );
  getIt.registerFactory<SharedResourceBloc>(
    () => SharedResourceBloc(repository: getIt<SharedResourceRepository>()),
  );
  getIt.registerLazySingleton<SharedResourceRemoteDataSource>(
    () => SharedResourceRemoteDataSourceImpl(apiClient: getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<SharedResourceRepository>(
    () => SharedResourceRepositoryImpl(
      remoteDataSource: getIt<SharedResourceRemoteDataSource>(),
    ),
  );
  getIt.registerFactory<UtilityBillBloc>(
    () => UtilityBillBloc(repository: getIt<UtilityBillRepository>()),
  );
  getIt.registerLazySingleton<UtilityBillRemoteDataSource>(
    () => UtilityBillRemoteDataSourceImpl(apiClient: getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<UtilityBillRepository>(
    () => UtilityBillRepositoryImpl(
      remoteDataSource: getIt<UtilityBillRemoteDataSource>(),
    ),
  );
  getIt.registerFactory<OccupancyBloc>(
    () => OccupancyBloc(repository: getIt<OccupancyRepository>()),
  );
  getIt.registerLazySingleton<OccupancyRemoteDataSource>(
    () => OccupancyRemoteDataSourceImpl(apiClient: getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<OccupancyRepository>(
    () => OccupancyRepositoryImpl(
      remoteDataSource: getIt<OccupancyRemoteDataSource>(),
    ),
  );

  // 5. Notification Module
  getIt.registerLazySingleton<NotificationService>(() => NotificationService());

  getIt.registerLazySingleton<NotificationLocalDataSource>(
    () => NotificationLocalDataSourceImpl(
      secureStorage: getIt<FlutterSecureStorage>(),
    ),
  );

  getIt.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(
      localDataSource: getIt<NotificationLocalDataSource>(),
    ),
  );

  getIt.registerLazySingleton<GetNotifications>(
    () => GetNotifications(getIt<NotificationRepository>()),
  );

  getIt.registerLazySingleton<GetUnreadNotifications>(
    () => GetUnreadNotifications(getIt<NotificationRepository>()),
  );

  getIt.registerLazySingleton<GetUnreadCount>(
    () => GetUnreadCount(getIt<NotificationRepository>()),
  );

  getIt.registerLazySingleton<MarkAsRead>(
    () => MarkAsRead(getIt<NotificationRepository>()),
  );

  getIt.registerLazySingleton<MarkAllAsRead>(
    () => MarkAllAsRead(getIt<NotificationRepository>()),
  );

  getIt.registerLazySingleton<DeleteNotification>(
    () => DeleteNotification(getIt<NotificationRepository>()),
  );

  getIt.registerLazySingleton<DeleteAllNotifications>(
    () => DeleteAllNotifications(getIt<NotificationRepository>()),
  );

  getIt.registerFactory<NotificationBloc>(
    () => NotificationBloc(
      getNotifications: getIt<GetNotifications>(),
      getUnreadNotifications: getIt<GetUnreadNotifications>(),
      getUnreadCount: getIt<GetUnreadCount>(),
      markAsRead: getIt<MarkAsRead>(),
      markAllAsRead: getIt<MarkAllAsRead>(),
      deleteNotification: getIt<DeleteNotification>(),
      deleteAllNotifications: getIt<DeleteAllNotifications>(),
    ),
  );
}
