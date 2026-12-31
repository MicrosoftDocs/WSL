#!/bin/bash
# Fails while the "expand the size of your WSL 2 Virtual Hard Disk" steps in disk-space.md can cost
# a reader their distribution (issue #1716): no backup first, wrong or mismatched sizes, a hard-coded
# device that is often the swap disk, a package that does not exist, or no recovery steps.
doc="${1:-WSL/disk-space.md}"
fail=0
problem() { echo "FAIL: $1"; fail=1; }

section=$(awk '/^## /{on=/^## How to expand the size/} on' "$doc")
[ -n "$section" ] || { echo "FAIL: no expand section found in $doc"; exit 1; }
# Prints the "### " subsection whose heading matches $1
subsection() { awk -v re="$1" '/^### /{on=($0 ~ re)} on' <<< "$section"; }
manage=$(subsection 'wsl --manage')
manual=$(subsection 'Manual expansion')

# Fails unless text $2 has a "wsl --export" before the command matching $3
backup_first() {
  awk -v cmd="$3" '/wsl(\.exe)? --export /{saved=1} $0 ~ cmd{exit} END{exit !saved}' <<< "$2" ||
    problem "$1 steps change the disk without a 'wsl --export' backup first"
}
[ -n "$manage" ] || problem "no 'wsl --manage' steps"
backup_first "wsl --manage" "$manage" 'wsl([.]exe)? --manage .*--resize'

# The manual steps may be removed, but if they are there they must be right
if [ -n "$manual" ]; then
  backup_first "manual" "$manual" 'expand vdisk'

  # Each size in MB must be 1024 times a size in GB that the steps mention
  sizes=" $(grep -oE '[0-9]+ ?GB' <<< "$manual" | grep -oE '[0-9]+' | while read -r gb; do echo $((gb * 1024)); done | tr '\n' ' ')"
  for mb in $(grep -oE '\b[0-9]{6,7}M?\b' <<< "$manual" | tr -d M | sort -nu); do
    [[ $sizes == *" $mb "* ]] || problem "$mb MB is not 1024 times any size in GB in the manual steps"
  done

  grep -qE 'resize2fs /dev/sd[a-z]\b' <<< "$manual" &&
    problem "resize2fs example hard-codes a device, which may be the swap disk"
  grep -qE 'install resize2fs' <<< "$manual" &&
    problem "resize2fs is not a package; it is in e2fsprogs"
fi

recovery=$(subsection "(not|n't|n’t) start")
grep -qE 'wsl(\.exe)? --manage .*--resize' <<< "$recovery" ||
  problem "no steps to recover a distribution that does not start after expanding"
exit $fail
