import 'dart:async';

/// Combines the latest value of [a] and [b] into a broadcast stream: [build]
/// runs once both have produced at least one value, then again on every
/// later value from either. Used instead of `rxdart` (not a dependency) to
/// merge a row stream with a derived-values stream. Copied from
/// `features/lists/data/combine_latest.dart` to keep this feature
/// self-contained.
Stream<R> combineLatest<A, B, R>(
  Stream<A> a,
  Stream<B> b,
  R Function(A a, B b) build,
) {
  final controller = StreamController<R>.broadcast();
  A? va;
  B? vb;
  var sawA = false;
  var sawB = false;

  void emit() {
    if (!sawA || !sawB) return;
    controller.add(build(va as A, vb as B));
  }

  final subA = a.listen((v) {
    va = v;
    sawA = true;
    emit();
  }, onError: controller.addError);
  final subB = b.listen((v) {
    vb = v;
    sawB = true;
    emit();
  }, onError: controller.addError);

  controller.onCancel = () async {
    await subA.cancel();
    await subB.cancel();
  };
  return controller.stream;
}
