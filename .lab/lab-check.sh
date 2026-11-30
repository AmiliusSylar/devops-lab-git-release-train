#!/usr/bin/env bash
rc=0
if [ -f verify.txt ] && grep -qE '^ALL CHECKS PASSED \(' verify.txt; then echo "- ✅ verify.txt shows ALL CHECKS PASSED"
else echo "- ❌ save the green result with: ./verify.sh | tee verify.txt   (then add, commit and push verify.txt)"; rc=1; fi
exit $rc
