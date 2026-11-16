import 'dart:async';

/// Combines the latest value of four streams into a broadcast stream:
/// [build] runs once every one of [a], [b], [c] and [d] has produced at
/// least one value, then again on every later value from any of them.
/// Generalises `combineLatest`
/// (../../features/finance/data/combine_latest.dart, which only handles
/// two streams and would otherwise need hand-nested pairs) for callers
/// that compose more than two live sources, e.g. `HomeCubit`
/// (../../features/home/presentation/bloc/home_cubit.dart).
Stream<R> combineLatest4<A, B, C, D, R>(
  Stream<A> a,
  Stream<B> b,
  Stream<C> c,
  Stream<D> d,
  R Function(A a, B b, C c, D d) build,
) {
  final controller = StreamController<R>.broadcast();
  A? va;
  B? vb;
  C? vc;
  D? vd;
  var sawA = false;
  var sawB = false;
  var sawC = false;
  var sawD = false;

  void emit() {
    if (!sawA || !sawB || !sawC || !sawD) return;
    controller.add(build(va as A, vb as B, vc as C, vd as D));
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
  final subC = c.listen((v) {
    vc = v;
    sawC = true;
    emit();
  }, onError: controller.addError);
  final subD = d.listen((v) {
    vd = v;
    sawD = true;
    emit();
  }, onError: controller.addError);

  controller.onCancel = () async {
    await subA.cancel();
    await subB.cancel();
    await subC.cancel();
    await subD.cancel();
  };
  return controller.stream;
}

/// Three-stream sibling of [combineLatest4]: [build] runs once every one
/// of [a], [b] and [c] has produced a value, then on every later one.
Stream<R> combineLatest3<A, B, C, R>(
  Stream<A> a,
  Stream<B> b,
  Stream<C> c,
  R Function(A a, B b, C c) build,
) {
  final controller = StreamController<R>.broadcast();
  A? va;
  B? vb;
  C? vc;
  var sawA = false;
  var sawB = false;
  var sawC = false;

  void emit() {
    if (!sawA || !sawB || !sawC) return;
    controller.add(build(va as A, vb as B, vc as C));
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
  final subC = c.listen((v) {
    vc = v;
    sawC = true;
    emit();
  }, onError: controller.addError);

  controller.onCancel = () async {
    await subA.cancel();
    await subB.cancel();
    await subC.cancel();
  };
  return controller.stream;
}
