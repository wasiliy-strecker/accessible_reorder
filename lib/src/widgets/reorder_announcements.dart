import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

mixin ReorderAnnouncements<T extends StatefulWidget> on State<T> {
  String liveAnnouncement = '';
  bool _announcementFlip = false;

  void announce(String message) {
    if (!mounted) {
      return;
    }
    if (MediaQuery.supportsAnnounceOf(context)) {
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          message,
          Directionality.of(context),
        ),
      );
      return;
    }
    setState(() {
      _announcementFlip = !_announcementFlip;
      liveAnnouncement = '$message${_announcementFlip ? '\u200B' : ''}';
    });
  }

  Widget withLiveRegion(Widget child) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          left: 0,
          top: 0,
          child: IgnorePointer(
            child: SizedBox.square(
              dimension: 1,
              child: Semantics(
                container: true,
                liveRegion: true,
                label: liveAnnouncement,
                child: const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
