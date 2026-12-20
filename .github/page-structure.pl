# Page structure for screen readers.  Run on the built pages:
#     perl -0777 -pi .github/page-structure.pl <page.html> ...
# For each page of the site it
#   * gives the <html> element the language of the site (LANGUAGE below),
#     if it has none;
#   * turns the title, which Ximera writes hidden, into the page's <h1>,
#     and puts it above the abstract;
#   * on an activity page (any page with no <h2>; the course page has
#     them) moves the other headings up one level: tex4ht writes \section
#     as <h3>, so with the title as <h1> the page would go from level 1 to
#     level 3.
# A page that already has an <h1> (a hand-written page) keeps its headings.
BEGIN { $LANGUAGE = $ENV{PAGE_LANGUAGE} || 'en'; }

s/<html(?![^>]*\slang=)/<html lang="$LANGUAGE"/;

if (!/<h1[\s>]/ && /<div class="ximera-title" style="display:none">/) {
  my $hidden = qr{<div class="maketitle">\s*<div class="ximera-title" style="display:none">\s*(.*?)\s*</div>\s*</div>}s;
  my $nodiv  = qr{(?:(?!<div).)*?}s;
  my $upto   = qr{(?:(?!<div class="(?:abstract|maketitle)").)*?}s;
  # title above the (empty) preamble block and the abstract ...
  s{(<div class="preamble">$upto<div class="abstract">$nodiv</div>\s*)$hidden}
   {<div class="maketitle"><h1 class="titleHead ximera-title">$2</h1></div>\n$1}s
  # ... or, on a page built differently, where it stands
  or s{$hidden}{<div class="maketitle"><h1 class="titleHead ximera-title">$1</h1></div>}s;

  if (/<h1[\s>]/ && !/<h2[\s>]/) {
    s{<(/?)h([3-6])(?=[\s>])}{"<$1h" . ($2 - 1)}ge;
  }
}
