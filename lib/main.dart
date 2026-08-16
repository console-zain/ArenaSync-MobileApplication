import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

// Providers
import 'providers/auth_provider.dart';
import 'providers/facility_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/matchmaking_provider.dart';

// Screens
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/home/facility_details_screen.dart';
import 'screens/booking/booking_calendar_screen.dart';
import 'screens/booking/booking_confirmation_screen.dart';
import 'screens/equipment/equipment_list_screen.dart';
import 'screens/matchmaking/matchmaking_board_screen.dart';
import 'screens/profile/profile_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDp6OTo06p9U_8tNK_vaQceaeahx2h1zL0",
      authDomain: "arenasync-9c622.firebaseapp.com",
      projectId: "arenasync-9c622",
      storageBucket: "arenasync-9c622.firebasestorage.app",
      messagingSenderId: "869884726577",
      appId: "1:869884726577:web:0cdc03cc1169c237f23410",
    ),
  );
  runApp(ArenaSyncApp());
}


class ArenaSyncApp extends StatelessWidget {
  const ArenaSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => FacilityProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => MatchmakingProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: "ArenaSync",
        theme: ThemeData(
          primaryColor: Colors.blueAccent,
          scaffoldBackgroundColor: Colors.white,
          fontFamily: "Inter",
          useMaterial3: true,
        ),
        home: _Root(),
        routes: {
          "/login": (_) => LoginScreen(),
          "/register": (_) => RegisterScreen(),
          "/home": (_) => HomeScreen(),
          "/facilityDetails": (_) => FacilityDetailsScreen(),
          "/bookingCalendar": (_) => BookingCalendarScreen(),
          "/bookingConfirmation": (_) => BookingConfirmationScreen(),
          "/equipment": (_) => EquipmentListScreen(),
          "/matchmaking": (_) => MatchmakingBoardScreen(),
          "/profile": (_) => ProfileScreen(),
        },
      ),
    );
  }
}

/// Root decides whether user is logged in or not
class _Root extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return StreamBuilder(
      stream: auth.userStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _splash();
        }

        if (snapshot.hasData) {
          return HomeScreen();
        }

        return LoginScreen();
      },
    );
  }

  Widget _splash() {
    return Scaffold(
      body: Center(
        child: Text(
          "ArenaSync",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}