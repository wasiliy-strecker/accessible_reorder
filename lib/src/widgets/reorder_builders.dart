import 'package:flutter/widgets.dart';

import 'accessible_reorder_handle.dart';

/// Builds one item and places the supplied [AccessibleReorderHandle].
typedef AccessibleReorderItemBuilder<T> =
    Widget Function(
      BuildContext context,
      T item,
      int index,
      AccessibleReorderHandle reorderHandle,
    );

/// Builds the visual content inside an [AccessibleReorderHandle].
typedef AccessibleReorderHandleBuilder<T> =
    Widget Function(BuildContext context, T item, int index, bool isActive);

/// Builds optional pointer-drag feedback for a grid item.
typedef AccessibleReorderFeedbackBuilder<T> =
    Widget Function(BuildContext context, T item, int index);
