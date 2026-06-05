import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'home_page.dart';
import 'services/data_service.dart';
import 'services/notification_database.dart';

class SplashPage extends StatefulWidget {
  @override
  _SplashPageState createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _logoPositionAnimation;

  @override
  void initState() {
    super.initState();

    // Setup animation controller
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Scale animation: dari 1x ke 3x
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 3.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    ));

    // Logo position animation: dari tengah ke kanan atas
    _logoPositionAnimation = Tween<Offset>(
      begin: Offset(0, 0), // tengah
      end: Offset(-2, -2), // kiri atas (offset relatif dari center)
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    ));

    // Listener untuk navigasi saat animasi hampir selesai
    bool hasNavigated = false;
    _controller.addListener(() {
      // Navigasi saat animasi mencapai 98% untuk transisi Hero yang smooth
      if (_controller.value >= 1 && !hasNavigated && mounted) {
        hasNavigated = true;
        // Gunakan SchedulerBinding untuk memastikan frame sudah di-render
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => HomePage(),
              ),
            );
          }
        });
      }
    });

    _startSplash();
  }

  /// Tunggu API selesai + minimal splash, baru animasi & navigasi.
  Future<void> _startSplash() async {
    final dataFuture = _loadData();
    await Future.wait([
      dataFuture,
      Future.delayed(const Duration(milliseconds: 3000)),
    ]);
    if (mounted) {
      _controller.forward();
    }
  }

  Future<void> _loadData() async {
    try {
      final dataService = DataService();
      final data = await dataService.fetchData();
      if (data != null) {
        print('Data loaded successfully');
        print('Video guides: ${data.videoGuide.length}');
        print('Mobile services: ${data.mobileService.length}');
        print('Resources: ${data.resource.length}');
        print('Book appointments: ${data.bookAppointment.length}');

        if (data.notifications.isNotEmpty) {
          final notificationDb = NotificationDatabase();
          await notificationDb.saveNotifications(data.notifications);
          print('Notifications saved: ${data.notifications.length}');
        }
      } else {
        print('Failed to load data from API (cache empty)');
      }
    } catch (e) {
      print('Error loading data: $e');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            children: [
              Positioned(
                bottom: 0,
                right: 0,
                child: Hero(
                  tag: "splash-image",
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    alignment: Alignment.bottomRight,
                    child: SvgPicture.asset(
                      'assets/images/willow_splashscreen.svg',
                      width: MediaQuery.of(context).size.width, // ukuran final
                      // fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              // Logo dengan animasi bergeser ke kanan atas
              Center(
                child: SlideTransition(
                  position: _logoPositionAnimation,
                  child: Image.asset(
                    'assets/images/willow_insurance_logo.png',
                    width: 240,
                  ),
                ),
              ),
            ],
          );
          },
        ),
      );  
    
  }
}
