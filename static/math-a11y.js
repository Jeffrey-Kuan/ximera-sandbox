// math-a11y.js -- numbered equations for screen readers.
//
// Loaded by answer-a11y.js.
//
// MathJax keeps a hidden copy of each formula as MathML, which a screen
// reader reads (NVDA hands it to MathCAT). In that copy a numbered equation
// is a table of one row, and the row is an <mlabeledtr>: a row whose first
// cell is the equation's number. MathCAT does not read such a row: NVDA
// said "error speaking math" for every numbered equation. With an ordinary
// row, <mtr>, it reads the number and then the formula.
//
// So each <mlabeledtr> in the hidden copy becomes an <mtr>; its cells, the
// number first, stay as they are. What is shown on the screen is not
// touched. MathJax writes the copy again when it lays a formula out again
// (a window made narrower, for one), so the page is watched for new copies.

const MATHML = 'http://www.w3.org/1998/Math/MathML';

function ordinaryRows(root) {
  for (const row of root.querySelectorAll('mjx-assistive-mml mlabeledtr')) {
    // A bare <mtr>: the row's own attributes (MathJax's data-semantic-...)
    // are not carried over.
    const mtr = document.createElementNS(MATHML, 'mtr');
    while (row.firstChild) mtr.appendChild(row.firstChild);
    row.replaceWith(mtr);
  }
}

function start() {
  ordinaryRows(document);
  new MutationObserver(() => ordinaryRows(document))
    .observe(document.body, { childList: true, subtree: true });
}

if (document.body) start();
else document.addEventListener('DOMContentLoaded', start);
