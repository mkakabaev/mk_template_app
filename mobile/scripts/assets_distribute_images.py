#!/usr/bin/env python3
# -*- coding: utf-8 -*-

import mk
import mk.devtools.flutter as flutter

images_path = mk.Script().relative_path("../app/assets/images")
flutter.Assets().distribute_images(images_path)
flutter.Assets().check_images(images_path)
