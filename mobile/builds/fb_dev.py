#!/usr/bin/env python3
# -*- coding: utf-8 -*-

from mk import success, Script

Script.run_subscript("build_dev_android_apk.py")
# Script.run_subscript("build_dev_ios_apk.py")
Script.run_subscript("fb_distribute.py")

success("Done with DEV!")