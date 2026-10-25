#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.11"
# dependencies = [
#     "pillow",
#     "pync",
#     "python-dateutil",
#     "rich",
# ]
# ///

import mk
import mk.devtools.flutter as flutter

images_path = mk.Script().relative_path("../app/assets/images")
flutter.Assets().distribute_images(images_path)
flutter.Assets().check_images(images_path)
