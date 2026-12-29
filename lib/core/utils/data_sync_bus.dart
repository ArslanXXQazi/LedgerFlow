enum SyncEvent {
  dashboard,
  categories,
  products,
  customers,
  orders,
  payments,
  staff,
  reports,
  auditLogs,
  all,
}

/// Lightweight in-memory broadcast bus so any successful mutation immediately
/// refreshes every active Cubit listening to the affected domains.
class DataSyncBus {
  DataSyncBus._();

  static final DataSyncBus instance = DataSyncBus._();

  final _listeners = <void Function(Set<SyncEvent>)>[];

  void Function() subscribe(
    Set<SyncEvent> interested,
    void Function() onChanged,
  ) {
    void listener(Set<SyncEvent> events) {
      if (events.contains(SyncEvent.all) ||
          events.any(interested.contains)) {
        onChanged();
      }
    }

    _listeners.add(listener);
    return () => _listeners.remove(listener);
  }

  void notify(Set<SyncEvent> events) {
    final snapshot = List<void Function(Set<SyncEvent>)>.from(_listeners);
    for (final listener in snapshot) {
      listener(events);
    }
  }
}
