#!/bin/bash
# install-missing.sh LOGFILE...
#
# The safety net for the smaller TeX Live of deploy.yml. TeX Live here has
# only the packages listed in .github/tl_packages. For each file that LaTeX
# could not find ("File `tikz-cd.sty' not found") in the given logs, this
# finds the TeX Live package that contains it and installs it, and reports
# each one as a warning on the run.
#
# Exit status: 0 if it installed something (so the build should run
# again), 1 if not.

missing=$(grep -ho "File \`[^']*' not found" "$@" 2>/dev/null | sed "s/^File \`//; s/' not found\$//" | sort -u)
[ -n "$missing" ] || exit 1

added=""
for file in $missing; do
  # Which package has it: tlmgr lists each package ("name:") followed by its
  # matching files, one on each line, indented.
  pkg=$(tlmgr search --global --file "/$file" 2>/dev/null | awk -v want="/$file" '
    /^[^ \t].*:$/ { p = substr($0, 1, length($0) - 1); next }
    /^[ \t]/ { f = $1; if (substr(f, length(f) - length(want) + 1) == want) { print p; exit } }')
  if [ -z "$pkg" ]; then
    echo "::warning::No TeX Live package contains $file."
    continue
  fi
  case " $added " in *" $pkg "*) continue ;; esac
  # Already installed (an old log): nothing to do.
  [ -n "$(tlmgr info --only-installed --data name "$pkg" 2>/dev/null)" ] && continue
  if tlmgr install "$pkg"; then
    echo "::warning::A page needs $file, from the TeX Live package \"$pkg\", which is not in .github/tl_packages. Installed it for this run."
    added="$added $pkg"
  fi
done

[ -n "$added" ] || exit 1
echo "::warning::Installed for this run only:$added. To make it permanent (and the build faster), add each name on a line of its own to .github/tl_packages."
exit 0
