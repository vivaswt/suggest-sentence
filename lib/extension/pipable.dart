extension Pipable<T> on T {
  V pipe<V>(V Function(T) f) => f(this);
  T tap(void Function(T) f) {
    f(this);
    return this;
  }
}
