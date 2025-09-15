#!/bin/zsh

# Zsh script with embedded Python
echo "Starting asset distribution..."

# Method 1: Using heredoc (recommended)
python3 << 'EOF'
#!/usr/bin/env python3
# -*- coding: utf-8 -*-

import os
import mk.devtools.flutter as flutter

path = "/Users/murad/Work/PartnerAlly/travel_monkeys/assets/images" 

assets = flutter.Assets()
assets.distribute_images(path)
# assets.check_images(path)
# os.system(f"grep -r Sketch {path}")
EOF

echo "Asset distribution completed!"