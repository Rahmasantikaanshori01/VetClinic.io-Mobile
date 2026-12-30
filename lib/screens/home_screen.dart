import 'package:flutter/material.dart';

import '../core/theme/theme_provider.dart';
import '../state/app_controller.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = AppStateScope.maybeOf(context);
      if (app != null &&
          app.isAuthenticated &&
          app.pets.isEmpty &&
          !app.loadingDashboard) {
        app.loadDashboardData();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final user = app.currentUser;
    final activePet = app.selectedPet ??
        (app.pets.isNotEmpty ? app.pets.first : null);
    final upcomingBooking = app.appointments.where((b) => b.isActive).isNotEmpty
        ? app.appointments.where((b) => b.isActive).first
        : null;
    final unpaidCount = app.invoices.where((i) => i.canPay).length;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: palette.primary,
        onRefresh: () => app.loadDashboardData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header with Greeting & Bell
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          UserAvatar(
                            size: 44,
                            imageUrl: user?.avatarUrl,
                            initials: user?.initials ?? 'PO',
                            fontSize: 15,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Halo, ${user?.firstName ?? 'Sahabat'} 👋',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w800,
                                    color: palette.ink,
                                  ),
                                ),
                                Text(
                                  'Bagaimana kabar anabulmu?',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: palette.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CircleIconButton(
                          icon: Icons.notifications_none_rounded,
                          onPressed: () => widget.onNavigate('notifications'),
                        ),
                        if (app.unreadNotificationsCount > 0)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: const Color(0xFFD32F2F),
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: palette.bg, width: 1.5),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              if (app.dashboardError != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: palette.pink.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.wifi_off_rounded,
                            size: 18, color: palette.ink),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            app.dashboardError!,
                            style: TextStyle(fontSize: 12, color: palette.ink),
                          ),
                        ),
                        TextButton(
                          onPressed: () => app.loadDashboardData(),
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  ),
                ),

              // 2. Hero Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: palette.primary,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: palette.primary.withValues(alpha: 0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        right: -30,
                        top: -30,
                        child: Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '${app.pets.length} Hewan Terdaftar',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Butuh cek dokter\nuntuk anabul?',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Booking dokter tanpa antre & pantau antrean dari genggaman.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  app.bookingPreselectedClinicId = null;
                                  app.bookingPreselectedVaccination = false;
                                  widget.onNavigate('booking');
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: palette.yellow,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    'Booking Klinik',
                                    style: TextStyle(
                                      color: palette.ink,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => widget.onNavigate('queue'),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    app.liveQueue?.queue != null
                                        ? 'Antrean ${app.liveQueue!.queue!.number}'
                                        : (upcomingBooking != null
                                            ? 'Antrean & QR'
                                            : 'Cek Antrean'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // 3. Quick Services (4 Columns)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Layanan Cepat',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _QuickActionTile(
                          emoji: '🏥',
                          label: 'Klinik',
                          bg: palette.sage,
                          onTap: () => widget.onNavigate('clinics'),
                        ),
                        _QuickActionTile(
                          emoji: '📅',
                          label: 'Booking',
                          bg: palette.peach,
                          onTap: () {
                            app.bookingPreselectedClinicId = null;
                            app.bookingPreselectedVaccination = false;
                            widget.onNavigate('booking');
                          },
                        ),
                        _QuickActionTile(
                          emoji: '💉',
                          label: 'Vaksin',
                          bg: palette.lavender,
                          onTap: () => widget.onNavigate('vaccines'),
                        ),
                        _QuickActionTile(
                          emoji: '💳',
                          label: unpaidCount > 0 ? 'Tagihan ($unpaidCount)' : 'Tagihan',
                          bg: palette.pink,
                          onTap: () => widget.onNavigate('payments'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 4. Active Pet Summary Card (real data or empty onboarding)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Hewan Kesayangan',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: palette.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => widget.onNavigate('pets'),
                          child: Text(
                            'Kelola Semua',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: palette.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (app.loadingPets && app.pets.isEmpty)
                      _HomeShimmerCard(palette: palette)
                    else if (activePet == null)
                      _EmptyPetCard(
                        palette: palette,
                        onAdd: () {
                          app.editingPet = null;
                          widget.onNavigate('pet-form');
                        },
                      )
                    else
                      GestureDetector(
                        onTap: () {
                          app.selectedPet = activePet;
                          widget.onNavigate('pet-detail');
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: palette.ink.withValues(alpha: 0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: palette.sage,
                                  borderRadius: BorderRadius.circular(16),
                                  image: activePet.photoUrl != null
                                      ? DecorationImage(
                                          image: NetworkImage(activePet.photoUrl!),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: activePet.photoUrl == null
                                    ? Center(
                                        child: Text(
                                          activePet.emoji,
                                          style: const TextStyle(fontSize: 26),
                                        ),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            activePet.name,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                              color: palette.ink,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        CustomBadge(
                                          text: activePet.status,
                                          tone: activePet.isHealthy
                                              ? 'sage'
                                              : 'yellow',
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${activePet.species} • ${activePet.breed} • ${activePet.weight}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: palette.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right_rounded,
                                  color: palette.muted),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // 5. Upcoming Schedule / Live Queue Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Jadwal Terdekat',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: palette.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => widget.onNavigate('history'),
                          child: Text(
                            'Semua Jadwal',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: palette.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (upcomingBooking == null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: palette.surface2,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.event_note_rounded,
                                  color: palette.muted),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Belum ada janji temu aktif',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: palette.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Buat jadwal pemeriksaan atau vaksinasi untuk hewanmu.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: palette.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      GestureDetector(
                        onTap: () {
                          app.selectedBooking = upcomingBooking;
                          widget.onNavigate('booking-detail');
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: palette.ink.withValues(alpha: 0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      upcomingBooking.bookingCode,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: palette.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  CustomBadge(
                                    text: upcomingBooking.statusLabel,
                                    tone: upcomingBooking.status == 'confirmed'
                                        ? 'sage'
                                        : 'teal',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${upcomingBooking.petName} — ${upcomingBooking.serviceName}',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: palette.ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${upcomingBooking.clinicName} • ${upcomingBooking.date} ${upcomingBooking.time} WIB',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: palette.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // 6. Shortcut Banner for Medical / AI
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  onTap: () => widget.onNavigate('medical'),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: palette.sage,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(Icons.medical_information_rounded,
                              color: palette.primary),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Buku Medis & Vaksin Digital',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: palette.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Rekam medis, resep obat, dan jadwal kontrol ulang',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: palette.ink.withValues(alpha: 0.75),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios_rounded,
                            size: 16, color: palette.ink),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.emoji,
    required this.label,
    required this.bg,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final Color bg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeShimmerCard extends StatelessWidget {
  const _HomeShimmerCard({required this.palette});
  final VetThemePalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 78,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: palette.primary,
          ),
        ),
      ),
    );
  }
}

class _EmptyPetCard extends StatelessWidget {
  const _EmptyPetCard({required this.palette, required this.onAdd});

  final VetThemePalette palette;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: palette.sage,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: Text('🐾', style: TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belum ada hewan terdaftar',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tambahkan profil anabul pertamamu untuk mulai booking.',
                  style: TextStyle(fontSize: 12, color: palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: palette.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Tambah',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
