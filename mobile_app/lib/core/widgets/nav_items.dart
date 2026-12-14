import 'package:flutter/widgets.dart';
import 'package:solar_icons/solar_icons.dart';

class NavDestination {
  final String route;
  final String label;
  final IconData outlineIcon;
  final IconData boldIcon;
  final String figmaSvgAsset;
  final double figmaWidth;
  final double figmaHeight;

  const NavDestination({
    required this.route,
    required this.label,
    required this.outlineIcon,
    required this.boldIcon,
    required this.figmaSvgAsset,
    required this.figmaWidth,
    required this.figmaHeight,
  });
}

List<NavDestination> buildNavDestinations({required bool isOwner}) {
  return [
    const NavDestination(
      route: '/home',
      label: 'Home',
      outlineIcon: SolarIconsOutline.home2,
      boldIcon: SolarIconsBold.home2,
      figmaSvgAsset: 'assets/icons/figma/nav_home.svg',
      figmaWidth: 28,
      figmaHeight: 28,
    ),
    const NavDestination(
      route: '/composer',
      label: 'Kirim',
      outlineIcon: SolarIconsOutline.plain2,
      boldIcon: SolarIconsBold.plain2,
      figmaSvgAsset: 'assets/icons/figma/nav_kirim.svg',
      figmaWidth: 25,
      figmaHeight: 25,
    ),
    const NavDestination(
      route: '/senders',
      label: 'Sender',
      outlineIcon: SolarIconsOutline.smartphone,
      boldIcon: SolarIconsBold.smartphone,
      figmaSvgAsset: 'assets/icons/figma/nav_add_sender.svg',
      figmaWidth: 22.33,
      figmaHeight: 22.40,
    ),
    if (isOwner)
      const NavDestination(
        route: '/owner',
        label: 'Owner',
        outlineIcon: SolarIconsOutline.widget_2,
        boldIcon: SolarIconsBold.widget_2,
        figmaSvgAsset: 'assets/icons/figma/nav_owner.svg',
        figmaWidth: 25,
        figmaHeight: 25,
      )
    else
      const NavDestination(
        route: '/history',
        label: 'Riwayat',
        outlineIcon: SolarIconsOutline.history,
        boldIcon: SolarIconsBold.history,
        figmaSvgAsset: 'assets/icons/figma/nav_owner.svg',
        figmaWidth: 25,
        figmaHeight: 25,
      ),
    const NavDestination(
      route: '/account',
      label: 'Akun',
      outlineIcon: SolarIconsOutline.userRounded,
      boldIcon: SolarIconsBold.userRounded,
      figmaSvgAsset: 'assets/icons/figma/nav_profile.svg',
      figmaWidth: 25,
      figmaHeight: 25,
    ),
  ];
}
