import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_typography.dart';

/// Exact Figma featured white card (node 832:2050) for Home v2 (803:1261).
class HomeFeaturedCard extends StatefulWidget {
  final String selectedCategory;
  final int sendersActive;
  final int sendersTotal;
  final String remainingLabel;
  final VoidCallback onUseSender;
  final VoidCallback onExplore;

  const HomeFeaturedCard({
    super.key,
    required this.selectedCategory,
    required this.sendersActive,
    required this.sendersTotal,
    required this.remainingLabel,
    required this.onUseSender,
    required this.onExplore,
  });

  @override
  State<HomeFeaturedCard> createState() => _HomeFeaturedCardState();
}

class _HomeFeaturedCardState extends State<HomeFeaturedCard> {
  final _pageCtrl = PageController();
  int _slideIndex = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  String get _cardTitle {
    switch (widget.selectedCategory) {
      case 'owner':
        return 'Sender Owner';
      case 'pribadi':
        return 'Sender Pribadi';
      default:
        return 'Sender Global';
    }
  }

  String get _cardSubtitle {
    switch (widget.selectedCategory) {
      case 'owner':
        return 'Jalur khusus Owner dengan prioritas tinggi dan kontrol penuh seluruh ekosistem.';
      case 'pribadi':
        return 'Hubungkan nomor WhatsApp pribadi Anda lewat Pairing Code atau QR yang stabil.';
      default:
        return 'Jalur pengiriman salam otomatis yang stabil dan siap dipakai seluruh pembeli aktif.';
    }
  }

  String get _primaryTag {
    switch (widget.selectedCategory) {
      case 'owner':
        return 'Owner';
      case 'pribadi':
        return 'Pribadi';
      default:
        return 'Global';
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeText = widget.sendersTotal > 0
        ? '${widget.sendersActive}/${widget.sendersTotal}'
        : '0';

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xE6FFFFFF), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x17125666),
            blurRadius: 20,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Media Box (height 196, radius 20, bg #E7F4F6)
          SizedBox(
            height: 196,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: const Color(0xFFE7F4F6),
                    child: PageView.builder(
                      controller: _pageCtrl,
                      itemCount: 4,
                      onPageChanged: (i) => setState(() => _slideIndex = i),
                      itemBuilder: (context, idx) => Image.asset(
                        'assets/home_v2/sender_global_01.png',
                        fit: BoxFit.cover,
                        alignment: idx.isEven
                            ? Alignment.center
                            : Alignment.topCenter,
                      ),
                    ),
                  ),
                  // Subtle vertical scrim (node 832:2054)
                  const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.0, 0.5, 1.0],
                          colors: [
                            Color(0x0A141C21),
                            Color(0x00141C21),
                            Color(0x3D141C21),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Top-left dark pill: Paket Aktif (node 832:2055)
                  Positioned(
                    left: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF172025),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/home_v2/badge_paket_aktif.svg',
                            width: 13,
                            height: 13,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Paket Aktif',
                            style: AppTypography.bodyXs.copyWith(
                              fontSize: 11,
                              height: 1,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Top-right Explore pill (node 832:2106)
                  Positioned(
                    right: 10,
                    top: 10,
                    child: InkWell(
                      onTap: widget.onExplore,
                      borderRadius: BorderRadius.circular(100),
                      child: Container(
                        height: 35,
                        padding: const EdgeInsets.only(left: 12, right: 3),
                        decoration: BoxDecoration(
                          color: const Color(0x55223038),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Ekplore Sekarang',
                              style: AppTypography.bodyXs.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 6),
                            SizedBox(
                              width: 29,
                              height: 29,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SvgPicture.asset(
                                    'assets/home_v2/label_ellipse_79.svg',
                                    width: 29,
                                    height: 29,
                                  ),
                                  SvgPicture.asset(
                                    'assets/home_v2/label_select_all.svg',
                                    width: 19,
                                    height: 19,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Bottom 4 pagination dots (node 832:2063)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 10,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (i) {
                        final active = i == _slideIndex;
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2.5),
                          width: active ? 6 : 5,
                          height: active ? 6 : 5,
                          decoration: BoxDecoration(
                            color: active
                                ? Colors.white
                                : const Color(0x73FFFFFF),
                            shape: BoxShape.circle,
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Title + Status & Description (node 832:2068)
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 14, 6, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        _cardTitle,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headlineMd.copyWith(
                          fontSize: 24,
                          height: 29 / 24,
                          letterSpacing: -0.48,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF202124),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          activeText,
                          style: AppTypography.titleMd.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF141C21),
                            fontFeatures: AppTypography.tabularNums,
                          ),
                        ),
                        Text(
                          '/aktif',
                          style: AppTypography.bodySm.copyWith(
                            fontSize: 12,
                            color: const Color(0xFF6B7B85),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  _cardSubtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySm.copyWith(
                    fontSize: 12.5,
                    height: 18.13 / 12.5,
                    color: const Color(0xFF6B7B85),
                  ),
                ),
              ],
            ),
          ),

          // 3-Column Meta Row (node 832:2076)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: const BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: Color(0x14141C21), width: 1),
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _MetaCell(
                    svg: 'assets/home_v2/meta_schedule.svg',
                    w: 13.75,
                    h: 13.75,
                    label: '10 dtk',
                    rightBorder: true,
                  ),
                  _MetaCell(
                    svg: 'assets/home_v2/meta_mail_send.svg',
                    w: 15,
                    h: 15,
                    label: '4 Pesan',
                    rightBorder: true,
                  ),
                  _MetaCell(
                    svg: 'assets/home_v2/meta_progress_tag.svg',
                    w: 17,
                    h: 17,
                    label: widget.sendersActive > 0 ? 'Stabil' : 'Siap',
                    rightBorder: false,
                  ),
                ],
              ),
            ),
          ),

          // Tags & Status Row (node 832:2094)
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 10, 6, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _SoftTag(_primaryTag),
                      const _SoftTag('Anti-Putus'),
                      _SoftTag('+${widget.sendersTotal}'),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  widget.sendersActive > 0 ? 'Aktif sekarang' : widget.remainingLabel,
                  style: AppTypography.bodyXs.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF6B7B85),
                  ),
                ),
              ],
            ),
          ),

          // Primary Cyan Pill Button (node 832:2104: #80D9E7, height 46)
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF80D9E7),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: const StadiumBorder(),
                textStyle: AppTypography.labelMd.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.07,
                ),
              ),
              onPressed: widget.onUseSender,
              child: const Text('Gunakan Sender'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaCell extends StatelessWidget {
  final String svg;
  final double w;
  final double h;
  final String label;
  final bool rightBorder;

  const _MetaCell({
    required this.svg,
    required this.w,
    required this.h,
    required this.label,
    required this.rightBorder,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: rightBorder
            ? const BoxDecoration(
                border: Border(
                  right: BorderSide(color: Color(0x14141C21), width: 1),
                ),
              )
            : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(svg, width: w, height: h),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyXs.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF24323A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoftTag extends StatelessWidget {
  final String text;
  const _SoftTag(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF7FA),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: AppTypography.bodyXs.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF234954),
        ),
      ),
    );
  }
}
