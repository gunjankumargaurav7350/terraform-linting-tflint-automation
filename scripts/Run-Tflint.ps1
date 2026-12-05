[CmdletBinding()]
param([string]$Config = "./.tflint.hcl")
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$absConfig = (Resolve-Path $Config).Path
tflint --init --config $absConfig
tflint --recursive --config $absConfig
