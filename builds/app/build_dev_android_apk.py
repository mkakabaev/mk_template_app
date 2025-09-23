#!/usr/bin/env python3
# -*- coding: utf-8 -*-

from lib import *

Builder().build_android_apk(get_android_config(Flavor.DEV))
