import 'package:get_it/get_it.dart';
import 'modules/login/login_service.dart';
import 'core/services/connectivity_service.dart';
import 'modules/dashboard/dashboard_service.dart';
import  'modules/dashboard/dashboard_provider.dart';
import 'modules/login/login_provider.dart';
import 'modules/trial/trial_service.dart';
import 'modules/trial/trial_provider.dart';


final getIt = GetIt.instance;

void setupServiceLocator() {

  getIt.registerLazySingleton<ConnectivityService>(() => ConnectivityService());


  getIt.registerLazySingleton<LoginService>(() => LoginService());
  getIt.registerFactory<LoginProvider>(() => LoginProvider());

  getIt.registerLazySingleton<DashboardService>(() => DashboardService());
  getIt.registerFactory<DashboardProvider>(() => DashboardProvider());

  getIt.registerLazySingleton<TrialService>(() => TrialService());
  getIt.registerFactory<TrialProvider>(() => TrialProvider());



}