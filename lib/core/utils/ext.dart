/// Small shared collection helpers.
extension FirstOrNullExt<T> on Iterable<T> {
  T? get firstOrNullOrEmpty => isEmpty ? null : first;
}
