import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

import 'core/theme/app_theme.dart';
import 'core/services/sepay_service.dart';

// Data Layer
import 'data/datasources/mongodb_datasource.dart';
import 'data/repositories/doctor_repository_impl.dart';
import 'data/repositories/appointment_repository_impl.dart';
import 'data/repositories/medical_record_repository_impl.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/department_repository_impl.dart';
import 'data/repositories/payment_repository_impl.dart';
import 'data/repositories/contact_repository_impl.dart';

// Domain Layer
import 'domain/usecases/get_doctors.dart';
import 'domain/usecases/book_appointment.dart';
import 'domain/usecases/get_medical_records.dart';
import 'domain/usecases/login_usecase.dart';
import 'domain/usecases/register_usecase.dart';
import 'domain/usecases/logout_usecase.dart';
import 'domain/usecases/get_auth_user_usecase.dart';
import 'domain/usecases/update_profile_usecase.dart';
import 'domain/usecases/get_departments.dart';
import 'domain/usecases/get_payments.dart';
import 'domain/usecases/create_payment.dart';
import 'domain/usecases/check_payment_status.dart';
import 'domain/usecases/submit_contact_usecase.dart';
import 'domain/usecases/get_contacts_by_user_usecase.dart';

// Presentation Layer
import 'presentation/blocs/doctor/doctor_bloc.dart';
import 'presentation/blocs/appointment/appointment_bloc.dart';
import 'presentation/blocs/medical_record/medical_record_bloc.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/auth/auth_event.dart';
import 'presentation/blocs/auth/auth_state.dart';
import 'presentation/blocs/department/department_bloc.dart';
import 'presentation/blocs/department/department_event.dart';
import 'presentation/blocs/payment/payment_bloc.dart';
import 'presentation/blocs/contact/contact_bloc.dart';
import 'presentation/blocs/contact/contact_state.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/medical_records_screen.dart';
import 'presentation/screens/notifications_screen.dart';
import 'presentation/screens/profile_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/onboarding_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

// AI Integration Imports
import 'data/datasources/gemini_datasource.dart';
import 'data/repositories/chat_repository_impl.dart';
import 'domain/usecases/ask_ai_usecase.dart';
import 'presentation/blocs/chat/chat_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: ".env");

  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize services
  final mongoDbDatasource = MongoDbDatasource();
  final sepayService = SepayService();

  // Initialize repositories
  final doctorRepository =
      DoctorRepositoryImpl(datasource: mongoDbDatasource);
  final appointmentRepository =
      AppointmentRepositoryImpl(datasource: mongoDbDatasource);
  final medicalRecordRepository =
      MedicalRecordRepositoryImpl(datasource: mongoDbDatasource);
  final authRepository = 
      AuthRepositoryImpl(remoteDataSource: mongoDbDatasource);
  final departmentRepository = 
      DepartmentRepositoryImpl(datasource: mongoDbDatasource);
    final paymentRepository = PaymentRepositoryImpl(
      datasource: mongoDbDatasource,
      sepayService: sepayService,
    );
    final contactRepository = 
        ContactRepositoryImpl(datasource: mongoDbDatasource);

  // Initialize use cases
  final getDoctors = GetDoctors(doctorRepository);
  final searchDoctors = SearchDoctors(doctorRepository);
  final filterDoctorsBySpecialty = FilterDoctorsBySpecialty(doctorRepository);
  final bookAppointment = BookAppointment(appointmentRepository);
  final getAppointments = GetAppointments(appointmentRepository);
  final getMedicalRecords = GetMedicalRecords(medicalRecordRepository);
  
  final loginUseCase = LoginUseCase(authRepository);
  final registerUseCase = RegisterUseCase(authRepository);
  final logoutUseCase = LogoutUseCase(authRepository);
  final getAuthUserUseCase = GetAuthUserUseCase(authRepository);
  final updateProfileUseCase = UpdateProfileUseCase(authRepository);
  
  final getDepartments = GetDepartments(departmentRepository);
  
  final getPaymentHistory = GetPaymentHistory(paymentRepository);
  final createPayment = CreatePayment(paymentRepository);
  final checkPaymentStatus = CheckPaymentStatus(paymentRepository);
  final submitContactUseCase = SubmitContactUseCase(repository: contactRepository);
  final getContactsByUserUseCase = GetContactsByUserUseCase(repository: contactRepository);

  // AI Chat Features
  final geminiDatasource = GeminiDatasource();
  final chatRepository = ChatRepositoryImpl(datasource: geminiDatasource);
  final askAiUseCase = AskAiUseCase(repository: chatRepository);

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(
            loginUseCase: loginUseCase,
            registerUseCase: registerUseCase,
            logoutUseCase: logoutUseCase,
            getAuthUserUseCase: getAuthUserUseCase,
            updateProfileUseCase: updateProfileUseCase,
          )..add(AppStarted()),
        ),
        BlocProvider<DepartmentBloc>(
          create: (_) => DepartmentBloc(
            getDepartments: getDepartments,
          )..add(LoadDepartments()),
        ),
        BlocProvider<PaymentBloc>(
          create: (_) => PaymentBloc(
            getPaymentHistory: getPaymentHistory,
            createPayment: createPayment,
            checkPaymentStatus: checkPaymentStatus,
            paymentRepository: paymentRepository,
            datasource: mongoDbDatasource,
          ),
        ),
        BlocProvider<DoctorBloc>(
          create: (_) => DoctorBloc(
            getDoctors: getDoctors,
            searchDoctors: searchDoctors,
            filterDoctorsBySpecialty: filterDoctorsBySpecialty,
          ),
        ),
        BlocProvider<AppointmentBloc>(
          create: (_) => AppointmentBloc(
            bookAppointment: bookAppointment,
            getAppointments: getAppointments,
            repository: appointmentRepository,
          ),
        ),
        BlocProvider<MedicalRecordBloc>(
          create: (_) => MedicalRecordBloc(
            getMedicalRecords: getMedicalRecords,
          ),
        ),
        BlocProvider<ChatBloc>(
          create: (_) => ChatBloc(
            askAiUseCase: askAiUseCase,
          ),
        ),
        BlocProvider<ContactBloc>(
          create: (_) => ContactBloc(
            submitContactUseCase: submitContactUseCase,
            getContactsByUserUseCase: getContactsByUserUseCase,
          ),
        ),
      ],
      child: const CFilApp(),
    ),
  );
}

class CFilApp extends StatelessWidget {
  const CFilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CFil - Clinic Management',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _showOnboarding = false;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getBool('onboarding_completed') ?? false;
    setState(() {
      _showOnboarding = !completed;
      _isLoading = false;
    });
  }

  void _onOnboardingComplete() {
    setState(() {
      _showOnboarding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_showOnboarding) {
      return OnboardingScreen(onComplete: _onOnboardingComplete);
    }

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is Authenticated) {
          return const MainScreen();
        } else if (state is AuthInitial || state is AuthLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    NotificationsScreen(), // Placeholder cho Lịch hẹn sắp tới
    MedicalRecordsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: GNav(
              rippleColor: AppTheme.primaryColor.withOpacity(0.1),
              hoverColor: AppTheme.primaryColor.withOpacity(0.1),
              gap: 8,
              activeColor: AppTheme.primaryColor,
              iconSize: 22,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              duration: const Duration(milliseconds: 400),
              tabBackgroundColor: AppTheme.primaryColor.withOpacity(0.1),
              color: AppTheme.textLight,
              tabs: const [
                GButton(
                  icon: Icons.home_rounded,
                  text: 'Trang chủ',
                ),
                GButton(
                  icon: Icons.calendar_month_rounded,
                  text: 'Lịch hẹn',
                ),
                GButton(
                  icon: Icons.folder_shared_rounded,
                  text: 'Hồ sơ',
                ),
                GButton(
                  icon: Icons.person_rounded,
                  text: 'Tài khoản',
                ),
              ],
              selectedIndex: _selectedIndex,
              onTabChange: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
            ),
          ),
        ),
      ),
    );
  }
}
