import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

extension SafeNavigation on BuildContext {
  /// Goes back when there is a previous screen; otherwise opens [fallback].
  ///
  /// Needed because a page can also be opened directly (deep link, restart),
  /// in which case there is nothing to pop.
  void popOrGo(String fallback) => canPop() ? pop() : go(fallback);
}
