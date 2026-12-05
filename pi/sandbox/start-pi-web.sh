#!/bin/sh
set -e

pi-web-sessiond &
exec pi-web-server
