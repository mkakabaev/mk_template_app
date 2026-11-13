import 'package:material_ui/material_ui.dart';

class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final double radius;

  const new({super.key, required this.imageUrl, this.radius = 20});

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null || url.isEmpty) {
      return CircleAvatar(
        radius: radius,
        child: Icon(Icons.person, size: radius),
      );
    }
    return CircleAvatar(radius: radius, backgroundImage: NetworkImage(url));
  }
}
