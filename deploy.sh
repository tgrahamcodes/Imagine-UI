#!/bin/bash
set -e

cd "$(dirname "$0")"

rsync -av --exclude='.git' --exclude='deploy.sh' ./ \
  "/Applications/World of Warcraft/_forever_/Interface/AddOns/ImagineUI/"

echo "ImagineUI deployed successfully."
