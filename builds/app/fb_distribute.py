#!/usr/bin/env python3
# -*- coding: utf-8 -*-

from lib import *

"""
Upload builds for firebase. The build info is get from the Script.clipboard.
Run build functions first, then run this script.
"""

Builder().upload_all_to_firebase(DistributionDestination.TESTERS)
