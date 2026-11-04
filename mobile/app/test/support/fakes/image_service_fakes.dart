import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'package:app/services/image_service/image_service.dart';

class FakeImageService implements ImageService {
  FakeImageService([BaseCacheManager? cacheManager])
    : cacheManager = cacheManager ?? CacheManager(Config('test_images'));

  @override
  final BaseCacheManager cacheManager;
}
