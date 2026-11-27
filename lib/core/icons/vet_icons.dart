import 'package:flutter/material.dart';

enum VetIconName {
  home,
  history,
  spark,
  user,
  bell,
  calendar,
  heart,
  qr,
  paw,
  arrow,
  back,
  search,
  map,
  clock,
  edit,
  plus,
  shield,
  card,
  settings,
  help,
  lock,
  globe,
  camera,
  check,
  download,
  send,
  filter,
  chevron,
  medicine,
  stethoscope,
  receipt,
  moon,
  logout,
}

class VetIcon extends StatelessWidget {
  final VetIconName name;
  final double size;
  final Color? color;

  const VetIcon({
    super.key,
    required this.name,
    this.size = 20,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? IconTheme.of(context).color ?? Colors.black87;

    switch (name) {
      case VetIconName.home:
        return Icon(Icons.home_rounded, size: size, color: effectiveColor);
      case VetIconName.history:
        return Icon(Icons.history_rounded, size: size, color: effectiveColor);
      case VetIconName.spark:
        return Icon(Icons.auto_awesome_rounded, size: size, color: effectiveColor);
      case VetIconName.user:
        return Icon(Icons.person_rounded, size: size, color: effectiveColor);
      case VetIconName.bell:
        return Icon(Icons.notifications_none_rounded, size: size, color: effectiveColor);
      case VetIconName.calendar:
        return Icon(Icons.calendar_today_rounded, size: size, color: effectiveColor);
      case VetIconName.heart:
        return Icon(Icons.favorite_rounded, size: size, color: effectiveColor);
      case VetIconName.qr:
        return Icon(Icons.qr_code_rounded, size: size, color: effectiveColor);
      case VetIconName.paw:
        return Icon(Icons.pets_rounded, size: size, color: effectiveColor);
      case VetIconName.arrow:
        return Icon(Icons.arrow_forward_rounded, size: size, color: effectiveColor);
      case VetIconName.back:
        return Icon(Icons.arrow_back_ios_new_rounded, size: size, color: effectiveColor);
      case VetIconName.search:
        return Icon(Icons.search_rounded, size: size, color: effectiveColor);
      case VetIconName.map:
        return Icon(Icons.location_on_outlined, size: size, color: effectiveColor);
      case VetIconName.clock:
        return Icon(Icons.access_time_rounded, size: size, color: effectiveColor);
      case VetIconName.edit:
        return Icon(Icons.edit_outlined, size: size, color: effectiveColor);
      case VetIconName.plus:
        return Icon(Icons.add_rounded, size: size, color: effectiveColor);
      case VetIconName.shield:
        return Icon(Icons.verified_user_outlined, size: size, color: effectiveColor);
      case VetIconName.card:
        return Icon(Icons.credit_card_rounded, size: size, color: effectiveColor);
      case VetIconName.settings:
        return Icon(Icons.settings_outlined, size: size, color: effectiveColor);
      case VetIconName.help:
        return Icon(Icons.help_outline_rounded, size: size, color: effectiveColor);
      case VetIconName.lock:
        return Icon(Icons.lock_outline_rounded, size: size, color: effectiveColor);
      case VetIconName.globe:
        return Icon(Icons.language_rounded, size: size, color: effectiveColor);
      case VetIconName.camera:
        return Icon(Icons.camera_alt_outlined, size: size, color: effectiveColor);
      case VetIconName.check:
        return Icon(Icons.check_rounded, size: size, color: effectiveColor);
      case VetIconName.download:
        return Icon(Icons.file_download_outlined, size: size, color: effectiveColor);
      case VetIconName.send:
        return Icon(Icons.send_rounded, size: size, color: effectiveColor);
      case VetIconName.filter:
        return Icon(Icons.tune_rounded, size: size, color: effectiveColor);
      case VetIconName.chevron:
        return Icon(Icons.chevron_right_rounded, size: size, color: effectiveColor);
      case VetIconName.medicine:
        return Icon(Icons.medication_outlined, size: size, color: effectiveColor);
      case VetIconName.stethoscope:
        return Icon(Icons.healing_rounded, size: size, color: effectiveColor);
      case VetIconName.receipt:
        return Icon(Icons.receipt_long_rounded, size: size, color: effectiveColor);
      case VetIconName.moon:
        return Icon(Icons.dark_mode_outlined, size: size, color: effectiveColor);
      case VetIconName.logout:
        return Icon(Icons.logout_rounded, size: size, color: effectiveColor);
    }
  }
}
