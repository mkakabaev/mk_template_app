import 'package:material_ui/material_ui.dart';

import 'progress_indicator.dart';

class const LoadingPlate({super.key, final bool adjustForAppBar = true}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.only(bottom: adjustForAppBar ? kToolbarHeight : 0),
        child: const AppProgressIndicator(),
      ),
    );
  }
}
