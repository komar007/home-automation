#!/bin/bash

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

cd "$DIR"

verbose_config() {
	echo "configuration error in $1"
	esphome config "$1"
	exit -1
}

files=$(find . -maxdepth 1 -mindepth 1 -name '*.yaml' -not -name '_*')

echo "configuration files:"
echo "$files"

echo "verifying all configuration files..."
for f in $files; do
	esphome config "$f" > /dev/null || verbose_config "$f"
done
echo "configuration files ok"
echo "compiling all in parallel..."
echo -n > .status
for f in $files; do
	esphome compile "$f" > /dev/null || (echo error > .status) &
done
wait
if [ -s .status ]; then
	echo "compilation failed, repeating one by one"
	esphome compile $files
	exit -2
else
	echo "all compiled ok"
fi

echo "uploading all in parallel..."
for dev in $files; do
	esphome upload "$dev" &
done
wait
echo "uploaded ok"
