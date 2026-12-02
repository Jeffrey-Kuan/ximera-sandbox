#!/usr/bin/perl -0pi
# .github/svg-names.pl PAGE.html ...
#
# The web page puts each TikZ picture in the page itself, as an <svg>, and
# every picture brings its own style sheet: fonts named after TeX's fonts
# (cmr10, cmmi10, ...), each holding only the letters that picture uses,
# and classes f0, f1, ... for them. On one page those names collide: the
# browser takes one picture's f2 or cmr10 for all of them, and letters come
# out in the wrong font (italic i and w, or the browser's own serif font).
# This gives the names in the n-th picture the ending -svgn, so each
# picture keeps its own fonts.
#
# A workaround for tex4npm 2.0.0, whose inlineSvgImages (src/postprocess.js)
# copies the pictures into the page without renaming anything. Remove this
# once tex4npm does it.
my $n = 0;
s{(<svg\b.*?</svg>)}{
  my $svg = $1; $n++;
  $svg =~ s/font-family:\s*([\w.-]+)/font-family:$1-svg$n/g;
  $svg =~ s/\btext\.(f\d+)\b/text.$1-svg$n/g;
  $svg =~ s/\bclass=(['"])(f\d+)\1/class=$1$2-svg$n$1/g;
  $svg
}gse;
