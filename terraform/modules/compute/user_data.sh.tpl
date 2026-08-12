#!/bin/bash
# Minimal boot script — real deploys would pull the built app artifact
# (e.g. from S3 or a container registry) instead of echoing a string.
echo "This instance is part of the ${color} fleet" > /var/www/html/index.html
