abstract class Tags {
  const Tags._();

  const factory Tags(String tag) = _SingleItemTags;
  const factory Tags.fromList(List<String> items) = _ListTags;

  static Tags combine2(Tags? tags1, Tags? tags2) {
    if (tags1 == null) {
      return tags2 ?? empty;
    }
    return tags2 == null ? tags1 : _ListTags([...tags1.items, ...tags2.items]);
  }

  static const empty = _ListTags([]);

  List<String> get items;

  @override
  String toString({String separator = "."}) => items.join(separator);

  Tags operator +(String? other) => other == null ? this : _ListTags([...items, other]);
}

/// A single tag. Just to be able to instantiate const objects.
class _SingleItemTags extends Tags {
  final String item;

  const _SingleItemTags(this.item) : super._();

  @override
  List<String> get items => List.unmodifiable([item]);
}

class _ListTags extends Tags {
  @override
  final List<String> items;

  const _ListTags(this.items) : super._();
}

/// Simple wrapper over a map. It's used to pass additional details to the error with easy merging
class TagMap {
  final Map<String, dynamic> items;

  const TagMap.from(this.items);

  TagMap() : items = {};

  void addAll(Map<String, dynamic> map) {
    items.addAll(map);
  }

  void add(String key, Object? value) => items[key] = value;

  void addNonNull(String key, Object? value) {
    if (value != null) {
      items[key] = value;
    }
  }

  String get asCSV {
    return items.entries.map((e) => e.key.isEmpty ? "${e.value}" : "${e.key}: ${e.value}").join(", ");
  }

  bool get isNotEmpty => items.isNotEmpty;
  bool get isEmpty => items.isEmpty;

  factory TagMap.combine2(TagMap? tags1, TagMap? tags2) {
    return TagMap.from({...?tags1?.items, ...?tags2?.items});
  }
}
