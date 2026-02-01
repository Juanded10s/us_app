import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:us_app/config/theme/app_theme.dart';
import 'package:us_app/config/theme/toast_service.dart';
import 'package:us_app/features/home/dashboard_service.dart';
import 'package:us_app/features/profile/profile_screen.dart';
import 'package:us_app/features/profile/wiki_screen.dart';
import 'package:us_app/features/shared/storage_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final _service = DashboardService();
  final _storageService = StorageService();
  bool _hasInitialDataLoaded = false;

  late AnimationController _heartController;
  late Animation<double> _heartAnimation;

  final List<String> activities = [
    'Disponible 🟢',
    'En Casa 🏠',
    'Limpiando 🧹',
    'En la Calle 🚶',
    'Comiendo 🍔',
    'Bañándome 🛁',
    'Con Familia 👨‍👩‍👧‍👦',
    'Trabajando 💼',
    'Jugando 🎮',
    'Ocupado 🚫',
    'Durmiendo 😴',
  ];

  final List<String> moods = [
    'Feliz 😊',
    'Cariñoso 🥰',
    'Hot 🔥',
    'Cansado 😫',
    'Estresado 😖',
    'Molesto 😠',
    'Triste 😢',
    'Aburrido 😐',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _heartAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _heartController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _heartController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() => _hasInitialDataLoaded = false);
    }
  }

  Future<void> _refreshAllData(String coupleId, bool isUser1) async {
    if (_hasInitialDataLoaded) return;
    _service.updateVitalSigns(coupleId, isUser1);
    await _service.updateLocation(coupleId, isUser1);
    if (mounted) setState(() => _hasInitialDataLoaded = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: _service.getCoupleData(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          final data = snapshot.data!;
          final isUser1 = data['isUser1'] as bool;
          final partnerPrefix = isUser1 ? 'user2' : 'user1';
          final myPrefix = isUser1 ? 'user1' : 'user2';

          if (!_hasInitialDataLoaded) {
            _refreshAllData(data['coupleId'], isUser1);
          }

          final myName = data['${myPrefix}_name'] ?? 'Yo';
          final partnerName = data['${partnerPrefix}_name'] ?? 'Tu Amor';

          final partnerMood = data['mood_$partnerPrefix'] ?? '...';
          final partnerActivity = data['activity_$partnerPrefix'] ?? '...';
          final partnerBattery = data['battery_$partnerPrefix'] ?? 0;

          final myActivity = data['activity_$myPrefix'] ?? 'Disponible 🟢';
          final myMood = data['mood_$myPrefix'] ?? 'Feliz 😊';

          final startDate = data['relationshipStartDate'] as Timestamp?;
          final nextDate = data['nextEncounterDate'] as Timestamp?;

          final partnerUid = isUser1 ? data['user2_id'] : data['user1_id'];
          final myPhoto = isUser1 ? data['user1_photo'] : data['user2_photo'];
          final partnerPhoto = isUser1
              ? data['user2_photo']
              : data['user1_photo'];

          return SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(25, 10, 25, 85),
              child: Column(
                children: [
                  _buildHeader(myName, data['coupleId'], isUser1, myPhoto),
                  const SizedBox(height: 15),
                  _buildPartnerCardCompact(
                    partnerName,
                    partnerActivity,
                    partnerMood,
                    partnerBattery,
                    context,
                    data['coupleId'],
                    partnerUid,
                    partnerPhoto,
                  ),
                  const SizedBox(height: 20),

                  _buildCentralHub(
                    startDate,
                    nextDate,
                    data['coupleId'],
                    data,
                    isUser1,
                    myPrefix,
                    myActivity,
                    myMood,
                  ),

                  const SizedBox(height: 25),
                  _buildDistanceStrip(
                    myName,
                    partnerName,
                    _service.calculateDistance(
                      data['location_$myPrefix'] as GeoPoint?,
                      data['location_$partnerPrefix'] as GeoPoint?,
                    ),
                  ),
                  const SizedBox(height: 15),
                  _buildHeroChallenge(data['coupleId'], isUser1),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // --- WIDGETS ---

  Widget _buildHeader(
    String myName,
    String coupleId,
    bool isUser1,
    String? myPhotoUrl,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hola, $myName 👋",
                style: GoogleFonts.outfit(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                "Tu reporte de amor:",
                style: GoogleFonts.nunito(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProfileScreen(
                  currentName: myName,
                  coupleId: coupleId,
                  isUser1: isUser1,
                  currentPhotoUrl: myPhotoUrl,
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 2),
            ),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.pastelBlue,
              backgroundImage: (myPhotoUrl != null && myPhotoUrl.isNotEmpty)
                  ? NetworkImage(myPhotoUrl)
                  : null,
              child: (myPhotoUrl == null || myPhotoUrl.isEmpty)
                  ? Text(
                      myName.isNotEmpty ? myName[0].toUpperCase() : "Y",
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPartnerCardCompact(
    String name,
    String activity,
    String mood,
    int battery,
    BuildContext context,
    String coupleId,
    String partnerUid,
    String? partnerPhotoUrl,
  ) {
    IconData batIcon = Icons.battery_full_rounded;
    Color batColor = Colors.green;
    if (battery < 20) {
      batIcon = Icons.battery_alert_rounded;
      batColor = Colors.red;
    } else if (battery < 50) {
      batIcon = Icons.battery_std_rounded;
      batColor = Colors.orange;
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WikiScreen(
              coupleId: coupleId,
              targetUid: partnerUid,
              userName: name,
              isEditable: false,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE0E5EC).withValues(alpha: 0.8),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.pastelBlue.withValues(alpha: 0.3),
              backgroundImage:
                  (partnerPhotoUrl != null && partnerPhotoUrl.isNotEmpty)
                  ? NetworkImage(partnerPhotoUrl)
                  : null,
              child: (partnerPhotoUrl == null || partnerPhotoUrl.isEmpty)
                  ? Text(
                      name.isNotEmpty ? name[0].toUpperCase() : "?",
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        fontSize: 20,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    "$activity • $mood",
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Text(
                      "$battery%",
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(batIcon, color: batColor, size: 16),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      "24°C",
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.wb_sunny_rounded,
                      color: Colors.orangeAccent,
                      size: 16,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCentralHub(
    Timestamp? startDate,
    Timestamp? nextDate,
    String coupleId,
    Map<String, dynamic> data,
    bool isUser1,
    String myPrefix,
    String myActivity,
    String myMood,
  ) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildTimeCard(
                    label: "Juntos",
                    timestamp: startDate,
                    isCountdown: false,
                    docId: coupleId,
                    field: 'relationshipStartDate',
                  ),
                ),
                const SizedBox(width: 90),
                Expanded(
                  child: _buildTimeCard(
                    label: "Nos vemos",
                    timestamp: nextDate,
                    isCountdown: true,
                    docId: coupleId,
                    field: 'nextEncounterDate',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildSelectorCard(
                    label: "Estoy",
                    value: myActivity,
                    icon: Icons.accessibility_new_rounded,
                    options: activities,
                    onSelect: (val) {
                      _service.updateStatus(coupleId, isUser1, val, myMood);
                    },
                  ),
                ),
                const SizedBox(width: 90),
                Expanded(
                  child: _buildSelectorCard(
                    label: "Siento",
                    value: myMood,
                    icon: Icons.favorite_border_rounded,
                    options: moods,
                    isMood: true,
                    onSelect: (val) {
                      _service.updateStatus(coupleId, isUser1, myActivity, val);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
        GestureDetector(
          onTap: () async {
            await _service.sendLovePing(
              coupleId,
              isUser1,
              data['last_ping_$myPrefix'],
            );
            if (mounted) ToastService.showLove(context, "Ping enviado ❤️");
          },
          child: ScaleTransition(
            scale: _heartAnimation,
            child: Container(
              height: 80,
              width: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: AppColors.primary,
                size: 45,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDistanceStrip(
    String myName,
    String partnerName,
    String distance,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              myName.split(' ').first,
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Divider(
                    color: AppColors.pastelMint,
                    thickness: 2,
                    indent: 5,
                    endIndent: 5,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.pastelMint.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 12,
                        color: AppColors.pastelMint,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        distance,
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Colors.teal,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Divider(
                    color: AppColors.pastelMint,
                    thickness: 2,
                    indent: 5,
                    endIndent: 5,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Text(
              partnerName.split(' ').first,
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeCard({
    required String label,
    required Timestamp? timestamp,
    required bool isCountdown,
    required String docId,
    required String field,
  }) {
    String mainValue = "--";
    String subValue = "";
    if (timestamp != null) {
      final now = DateTime.now();
      final date = timestamp.toDate();
      if (isCountdown) {
        final diff = date.difference(now).inDays + 1;
        if (diff > 0) {
          mainValue = "$diff";
          subValue = "Días";
        } else if (diff == 0) {
          mainValue = "HOY";
          subValue = "🎉";
        } else {
          mainValue = "AYER";
          subValue = "🔙";
        }
      } else {
        int years = now.year - date.year;
        int months = now.month - date.month;
        int days = now.day - date.day;
        if (days < 0) {
          months--;
          int daysInPrevMonth = DateTime(now.year, now.month, 0).day;
          days += daysInPrevMonth;
        }
        if (months < 0) {
          years--;
          months += 12;
        }
        if (years > 0) {
          mainValue = "$years A";
          subValue = "$months M y $days D";
        } else if (months > 0) {
          mainValue = "$months M";
          subValue = "$days Días";
        } else {
          mainValue = "$days";
          subValue = "Días";
        }
      }
    }
    return GestureDetector(
      onTap: () => _showDatePicker(docId, field),
      child: Container(
        height: 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: GoogleFonts.nunito(
                color: Colors.grey,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              mainValue,
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: isCountdown ? AppColors.primary : AppColors.textDark,
              ),
            ),
            if (subValue.isNotEmpty)
              Text(
                subValue,
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectorCard({
    required String label,
    required String value,
    required IconData icon,
    required List<String> options,
    required Function(String) onSelect,
    bool isMood = false,
  }) {
    return PopupMenuButton<String>(
      onSelected: onSelect,
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: Colors.white,
      itemBuilder: (context) => options
          .map(
            (opt) => PopupMenuItem(
              value: opt,
              child: Text(
                opt,
                style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
              ),
            ),
          )
          .toList(),
      child: Container(
        height: 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: GoogleFonts.nunito(
                    color: Colors.grey,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value.split(' ').first,
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isMood ? AppColors.primary : AppColors.textDark,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            Text(value.split(' ').last, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroChallenge(String coupleId, bool isUser1) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: _service.getDailyBattle(coupleId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final battle = snapshot.data!;
        final theme = battle['theme'] ?? "Cargando...";
        final myPhoto = isUser1 ? battle['user1_photo'] : battle['user2_photo'];
        final partnerPhoto = isUser1
            ? battle['user2_photo']
            : battle['user1_photo'];
        bool iCompleted = myPhoto != null;
        bool partnerCompleted = partnerPhoto != null;
        bool bothCompleted = iCompleted && partnerCompleted;

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4A00E0).withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            bothCompleted
                                ? "¡BATALLA FINALIZADA! 🎉"
                                : "Batalla Diaria ⚔️",
                            style: GoogleFonts.nunito(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          theme,
                          style: GoogleFonts.outfit(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        bothCompleted
                            ? Icons.emoji_events_rounded
                            : Icons.camera_alt_rounded,
                        color: Colors.amber,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 160,
                margin: const EdgeInsets.fromLTRB(15, 0, 15, 15),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: iCompleted
                            ? null
                            : () => _takeBattlePhoto(coupleId, isUser1),
                        child: _buildBattlePhotoSlot(myPhoto, true, iCompleted),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        "VS",
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade300,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    // AQUI PASAMOS EL DATO CLAVE: shouldBlur
                    // Si la pareja completó PERO yo no he completado -> Blur activado
                    Expanded(
                      child: _buildBattlePhotoSlot(
                        partnerPhoto,
                        false,
                        partnerCompleted,
                        shouldBlur: partnerCompleted && !iCompleted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // MODIFICADO PARA SOPORTAR BLUR
  Widget _buildBattlePhotoSlot(
    String? url,
    bool isMine,
    bool isCompleted, {
    bool shouldBlur = false,
  }) {
    if (isCompleted && url != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // SI HAY QUE DIFUMINAR (BLUR)
            shouldBlur
                ? ImageFiltered(
                    imageFilter: ImageFilter.blur(
                      sigmaX: 10,
                      sigmaY: 10,
                    ), // Efecto borroso fuerte
                    child: Image.network(url, fit: BoxFit.cover),
                  )
                : Image.network(url, fit: BoxFit.cover),

            // ICONOS ENCIMA
            if (isMine)
              Container(
                alignment: Alignment.bottomCenter,
                color: Colors.black26,
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.white,
                  size: 20,
                ),
              ),

            // SI ESTÁ DIFUMINADO, MOSTRAMOS CANDADO
            if (shouldBlur)
              Container(
                color: Colors.black12, // Oscurecer un poco
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "¡Sube la tuya!",
                      style: GoogleFonts.nunito(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }

    // ESTADOS VACÍOS
    if (isMine) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.purple.shade100, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_a_photo_rounded, color: Colors.purple),
            Text(
              "Subir foto",
              style: GoogleFonts.nunito(
                fontSize: 12,
                color: Colors.purple,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.hourglass_empty_rounded, color: Colors.grey),
            Text(
              "Esperando...",
              style: GoogleFonts.nunito(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _takeBattlePhoto(String coupleId, bool isUser1) async {
    final file = await _storageService.pickImage(true);
    if (file != null) {
      if (mounted) ToastService.showInfo(context, "Subiendo foto... 🚀");
      final url = await _storageService.uploadImage(file);
      if (url != null) {
        await _service.uploadBattlePhoto(coupleId, isUser1, url);
        if (mounted) ToastService.showSuccess(context, "¡Foto enviada! 📸");
      } else {
        if (mounted) ToastService.showError(context, "Error al subir");
      }
    }
  }

  void _showDatePicker(String docId, String field) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      FirebaseFirestore.instance.collection('couples').doc(docId).update({
        field: Timestamp.fromDate(picked),
      });
    }
  }
}
