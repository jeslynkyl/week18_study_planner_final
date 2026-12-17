import 'package:material_ui/material_ui.dart';

class IntroArt extends StatelessWidget {
  final IconData topIcon;
  const IntroArt({super.key, required this.topIcon});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft background blob.
          Container(
            width: 250,
            height: 230,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(120),
                topRight: Radius.circular(90),
                bottomLeft: Radius.circular(80),
                bottomRight: Radius.circular(130),
              ),
            ),
          ),
          // Decorative leaves on both sides.
          Positioned(
            left: 18,
            top: 70,
            child: Transform.rotate(
              angle: -0.5,
              child: Icon(
                Icons.eco,
                size: 54,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ),
          Positioned(
            right: 20,
            top: 40,
            child: Transform.rotate(
              angle: 0.6,
              child: Icon(
                Icons.eco,
                size: 30,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
          ),
          // Books, bottom to top.
          Positioned(
            bottom: 34,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The icon "sitting" on the books, in a round badge.
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF2EFE6),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Icon(
                    topIcon,
                    size: 52,
                    color: const Color(0xFF2B4A30),
                  ),
                ),
                const SizedBox(height: 10),
                const _Book(width: 170, color: Color(0xFFF2EFE6)),
                const _Book(width: 150, color: Color(0xFF8FB08A)),
                const _Book(width: 180, color: Color(0xFFC3BA7B)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Book extends StatelessWidget {
  final double width;
  final Color color;
  const _Book({required this.width, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 26,
      margin: const EdgeInsets.only(top: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      // A thin "page edge" line on the right side.
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          width: 3,
          height: 14,
          margin: const EdgeInsets.only(right: 10),
          decoration: BoxDecoration(
            color: Colors.black12,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}
