#!/usr/bin/env python3
# -*- coding: utf-8 -*-

from lib import *

Builder().build_ios_adhoc(get_ios_config(Flavor.DEV))
