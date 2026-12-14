import 'package:flutter/widgets.dart';
import 'package:solar_icons/solar_icons.dart';

class NavDestination {
  final String route;
  final String label;
  final IconData outlineIcon;
  final IconData boldIcon;

  const NavDestination({
    required this.route,
    required this.label,
    required this.outlineIcon,
    required this.boldIcon,
  });
}

List<NavDestination> buildNavDestinations({required bool isOwner}) {
  return [
    const NavDestination(
      route: '/home',
      label: 'Home',
      outlineIcon: SolarIconsOutline.home2,
      boldIcon: SolarIconsBold.home2,
    ),
    const NavDestination(
      route: '/composer',
      label: 'Kirim',
      outlineIcon: SolarIconsOutline.plain2,
      boldIcon: SolarIconsBold.plain2,
    ),
    const NavDestination(
      route: '/senders',
      label: 'Sender',
      outlineIcon: SolarIconsOutline.smartphone,
      boldIcon: SolarIconsBold.smartphone,
    ),
    if (isOwner)
      const NavDestination(
        route: '/owner',
        label: 'Owner',
        outlineIcon: SolarIconsOutline.widget_2,
        boldIcon: SolarIconsBold.widget_2,
      )
    else
      const NavDestination(
        route: '/history',
        label: 'Riwayat',
        outlineIcon: SolarIconsOutline.history,
        boldIcon: SolarIconsBold.history,
      ),
    const NavDestination(
      route: '/account',
      label: 'Akun',
      outlineIcon: SolarIconsOutline.userRounded,
      boldIcon: SolarIconsBold.userRounded,
    ),
  ];
}
