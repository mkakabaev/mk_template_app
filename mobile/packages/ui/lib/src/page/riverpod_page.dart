import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mk_kit/mk_kit.dart';

import 'page_host.dart';

abstract class RiverpodPage extends ConsumerStatefulWidget {
  final PageHost? host;

  const new({super.key, this.host});
}

abstract class RiverpodPageState<W extends RiverpodPage> extends ConsumerState<W> {
  @protected
  late final PageHost host;

  @protected
  final disposeBag = DisposeBag();

  @override
  void initState() {
    super.initState();

    host = widget.host ?? DefaultPageHost(context);
    disposeBag.name = "$runtimeType";
  }

  @override
  void dispose() {
    disposeBag.dispose();
    super.dispose();
  }

  @nonVirtual
  @override
  Widget build(BuildContext context) {
    return PageHostScope(host: host, child: buildPage(context));
  }

  @protected
  Widget buildPage(BuildContext context);
}
