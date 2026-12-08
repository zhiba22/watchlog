/// The three states a list can be loading from the network. "Empty" is not a
/// status of its own: it is `loaded` with no items, so each notifier exposes it
/// as a getter.
enum LoadStatus { loading, loaded, failed }
