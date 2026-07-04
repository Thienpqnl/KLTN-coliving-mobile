import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_kltn/core/services/notification_service.dart';
import 'package:flutter_application_kltn/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_application_kltn/features/auth/presentation/bloc/auth_event.dart';
import 'package:flutter_application_kltn/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_application_kltn/features/auth/presentation/screens/login_screen.dart';
import 'package:flutter_application_kltn/features/host/domain/repositories/host_repository.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_bookings/host_bookings_bloc.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_bookings/host_bookings_events.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_bloc.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_event.dart';
import 'package:flutter_application_kltn/features/host/presentation/screen/host_create_room_screen.dart';
import 'package:flutter_application_kltn/features/host/presentation/screen/host_dashboard_screen.dart';
import 'package:flutter_application_kltn/features/host/presentation/screen/host_manage_rooms_screen.dart';
import 'package:flutter_application_kltn/features/host/presentation/screen/host_occupant_screen.dart';
import 'package:flutter_application_kltn/features/host/presentation/screen/host_room_detail_screen.dart';
import 'package:flutter_application_kltn/features/notification/presentation/bloc/notification_bloc.dart';
import 'package:flutter_application_kltn/features/notification/presentation/screens/notification_screen.dart';
import 'package:flutter_application_kltn/features/occupancy/presentation/bloc/occupancy_bloc.dart';
import 'package:flutter_application_kltn/features/room/data/model/room_model.dart';
import 'package:flutter_application_kltn/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:flutter_application_kltn/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter_application_kltn/features/room/domain/entities/ai_models.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/detail/detail_bloc.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/matching/matching_bloc.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/room_bloc.dart';
import 'package:flutter_application_kltn/features/room/presentation/screens/ai_recommendation_screen.dart';
import 'package:flutter_application_kltn/features/room/presentation/screens/compatibility_screen.dart';
import 'package:flutter_application_kltn/features/room/presentation/screens/home_screen_tenant.dart';
import 'package:flutter_application_kltn/features/room/presentation/screens/room_detail_screen.dart';
import 'package:flutter_application_kltn/features/room/presentation/screens/search_room_screen.dart';
import 'package:flutter_application_kltn/features/shared_resources/presentation/bloc/shared_resource_bloc.dart';
import 'package:flutter_application_kltn/features/utility_bills/domain/repositories/utility_bill_repository.dart';
import 'package:flutter_application_kltn/features/utility_bills/presentation/bloc/utility_bill_bloc.dart';
import 'package:flutter_application_kltn/features/utility_bills/presentation/screens/utility_bills_screen.dart';
import 'package:flutter_application_kltn/injection/service_locator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint(details.toString());
  };
  final GoogleMapsFlutterPlatform mapsImplementation =
      GoogleMapsFlutterPlatform.instance;
  if (mapsImplementation is GoogleMapsFlutterAndroid) {
    mapsImplementation.useAndroidViewSurface = true;
  }

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final notificationService = NotificationService();
  await notificationService.initialize();
  await notificationService.getMyDeviceToken();
  await setupLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => getIt<AuthBloc>()..add(AppStarted()),
        ),
        BlocProvider<RoomBloc>(create: (_) => getIt<RoomBloc>()),
        BlocProvider<DetailBloc>(create: (_) => getIt<DetailBloc>()),
        BlocProvider<ProfileBloc>(create: (_) => getIt<ProfileBloc>()),
        BlocProvider<OccupancyBloc>(create: (_) => getIt<OccupancyBloc>()),
        BlocProvider<UtilityBillBloc>(create: (_) => getIt<UtilityBillBloc>()),
        BlocProvider<SharedResourceBloc>(
          create: (_) => getIt<SharedResourceBloc>(),
        ),
        BlocProvider<NotificationBloc>(
          create: (_) => getIt<NotificationBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'Co-Living App',
        theme: ThemeData(primarySwatch: Colors.blue),
        routes: {
          '/login': (context) => LoginScreen(),
          '/preferences': (context) => AIRecommendationScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/search': (context) => const SearchRoomScreen(),
        },
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/room_detail':
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (context) => MultiBlocProvider(
                  providers: [
                    BlocProvider<DetailBloc>(
                      create: (_) => getIt<DetailBloc>(),
                    ),
                    BlocProvider<MatchingBloc>(
                      create: (_) => getIt<MatchingBloc>(),
                    ),
                  ],
                  child: RoomDetailScreen(
                    roomId: args['roomId'] ?? '',
                    userId: args['userId'] ?? '',
                  ),
                ),
              );

            case '/compatibility_detail':
              final compEntity =
                  settings.arguments as CompatibilityDetailEntity;
              print('comEntity: ${compEntity.positiveReasons}');
              return MaterialPageRoute(
                builder: (context) =>
                    CompatibilityDetailScreen(compatibility: compEntity),
              );
            case '/host_home':
              final args = settings.arguments as Map<String, dynamic>;
              final hostUserId = args['userId'] ?? '';
              return MaterialPageRoute(
                builder: (context) => MultiBlocProvider(
                  providers: [
                    BlocProvider<HostRoomsBloc>(
                      create: (context) =>
                          HostRoomsBloc(repository: getIt<HostRepository>())
                            ..add(FetchHostRooms()),
                    ),
                    BlocProvider<HostBookingsBloc>(
                      create: (context) =>
                          HostBookingsBloc(repository: getIt<HostRepository>())
                            ..add(FetchHostDashboardData()),
                    ),
                  ],
                  child: HostDashboardScreen(userId: hostUserId),
                ),
              );
            case '/notifications':
              final args = settings.arguments as Map<String, dynamic>;
              final userId = args['userId'] ?? '';

              return MaterialPageRoute(
                builder: (context) => BlocProvider<NotificationBloc>(
                  create: (context) =>
                      getIt<NotificationBloc>()
                        ..add(FetchNotifications(userId)),
                  child: NotificationScreen(userId: userId),
                ),
              );
            case '/host_rooms':
              return MaterialPageRoute(
                builder: (context) => MultiBlocProvider(
                  providers: [
                    BlocProvider<HostRoomsBloc>(
                      create: (context) =>
                          HostRoomsBloc(repository: getIt<HostRepository>())
                            ..add(FetchHostRooms()),
                    ),
                  ],
                  child: const HostManageRoomsScreen(),
                ),
              );
            case '/host_create_room':
              return MaterialPageRoute(
                builder: (context) => MultiBlocProvider(
                  providers: [
                    BlocProvider<HostRoomsBloc>(
                      create: (context) =>
                          HostRoomsBloc(repository: getIt<HostRepository>())
                            ..add(FetchHostRooms()),
                    ),
                  ],
                  child: const HostCreateRoomScreen(),
                ),
              );
            case '/host_room_occupant':
              final args = settings.arguments as Map<String, dynamic>? ?? {};
              print('room occupant: $args');

              return MaterialPageRoute(
                builder: (context) => MultiBlocProvider(
                  providers: [
                    BlocProvider<HostRoomsBloc>(
                      create: (context) =>
                          HostRoomsBloc(repository: getIt<HostRepository>())
                            ..add(
                              FetchRoomOccupancyDataEvent(
                                roomId: args['roomId']?.toString() ?? '',
                              ),
                            ),
                    ),
                  ],
                  child: HostOccupantsScreen(
                    roomId: args['roomId'] ?? '',
                    roomTitle: args['roomTitle'] ?? '',
                  ),
                ),
              );
            case '/host_room_detail':
              final args = settings.arguments;
              String roomId = '';
              if (args is Map<String, dynamic>) {
                final room = args['room'];
                if (room is RoomModel) {
                  roomId = room.id;
                } else {
                  roomId = args['roomId']?.toString() ?? '';
                }
              } else if (args is String) {
                roomId = args;
              }

              return MaterialPageRoute(
                builder: (context) => BlocProvider<HostRoomsBloc>(
                  create: (context) =>
                      HostRoomsBloc(repository: getIt<HostRepository>())
                        ..add(FetchRoomDetailEvent(roomId: roomId)),
                  child: HostRoomDetailScreen(roomId: roomId),
                ),
              );
            case '/water_bill':
              final args = settings.arguments as Map<String, dynamic>? ?? {};
              final contractId = args['contractId']?.toString() ?? '';
              final roomId = args['roomId']?.toString() ?? '';
              return MaterialPageRoute(
                builder: (context) => BlocProvider<UtilityBillBloc>(
                  create: (context) => UtilityBillBloc(
                    repository: getIt<UtilityBillRepository>(),
                  ),
                  child: UtilityBillsScreen(
                    contractId: contractId,
                    roomId: roomId,
                  ),
                ),
              );
            default:
              return null;
          }
        },
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthLoading || state is AuthInitial) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (state is LoginSuccess) {
              if (state.user.role == 'CUSTOMER') {
                return HomeScreen(userId: state.user.id);
              } else if (state.user.role == 'HOST') {
                return MultiBlocProvider(
                  providers: [
                    BlocProvider<HostRoomsBloc>(
                      create: (context) =>
                          HostRoomsBloc(repository: getIt<HostRepository>())
                            ..add(FetchHostRooms()),
                    ),
                    BlocProvider<HostBookingsBloc>(
                      create: (context) =>
                          HostBookingsBloc(repository: getIt<HostRepository>())
                            ..add(FetchHostDashboardData()),
                    ),
                  ],
                  child: HostDashboardScreen(userId: state.user.id),
                );
              } else {
                return const Scaffold(
                  body: Center(child: Text('Giao diện Host Dashboard')),
                );
              }
            }
            return LoginScreen();
          },
        ),
      ),
    );
  }
}
