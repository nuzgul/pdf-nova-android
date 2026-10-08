#!/bin/bash
# Puts AdMob's app-ads.txt at https://mwt-services.fr/app-ads.txt (VPS docroot), then checks it is served.
# Run only with the owner's OK (every VPS command needs it). Uses the existing key ~/.ssh/kachouri_vps.
set -e
LINE='google.com, pub-3889070640803851, DIRECT, f08c47fec0942fa0'
ssh -i ~/.ssh/kachouri_vps debian@vps-f0163614.vps.ovh.net \
  "echo '$LINE' | sudo tee /var/www/html/app-ads.txt >/dev/null && sudo chown www-data:www-data /var/www/html/app-ads.txt"
curl -s https://mwt-services.fr/app-ads.txt
