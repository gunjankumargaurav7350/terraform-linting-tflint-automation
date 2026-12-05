#!/usr/bin/env bash
set -euo pipefail
ABS_CFG="$(pwd)/.tflint.hcl"
tflint --init --config "$ABS_CFG"
tflint --recursive --config "$ABS_CFG"
