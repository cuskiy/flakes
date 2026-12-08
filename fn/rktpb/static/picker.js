const file = document.querySelector('#attachment');
const text = document.querySelector('#content');
const extension = document.querySelector('#ext');
const fileForm = file.form;
const fileName = document.querySelector('#file-name');
const share = document.querySelector('#share');

const formats = [
  ['default', 'Plain text', 'txt'], ['config', 'Nix', 'nix'], ['markdown', 'Markdown', 'md markdown mdown markdn'],
  ['rust', 'Rust', 'rs'], ['python', 'Python', 'py py3 pyi pyw pyx pxd pxi pyx.in pxd.in pxi.in sconstruct sconscript snakefile'],
  ['ruby', 'Ruby', 'rb rbx rake gemspec gemfile rakefile appfile appraisals berksfile brewfile cheffile deliverfile fastfile guardfile podspec thor thorfile scanfile snapfile vagrantfile simplecov irbrc'],
  ['rails', 'Rails', 'rails rabl rhtml rjs rxml ruby.rail jbuilder'], ['javascript', 'JavaScript', 'js js.erb'],
  ['json', 'JSON', 'json'], ['html', 'HTML', 'html htm xhtml shtml html.erb'], ['haml', 'Haml', 'haml'],
  ['css', 'CSS', 'css css.erb css.liquid'], ['sass', 'Sass', 'sass'], ['shell', 'Bash/sh', 'sh bash'], ['shell', 'Shell', 'bsh zsh fish'],
  ['db', 'SQL', 'sql ddl dml erbsql sql.erb'], ['yml', 'YAML', 'yaml yml'], ['java', 'Java', 'java jsp'],
  ['go', 'Go', 'go'], ['c-sharp', 'C#', 'cs csx'], ['cpp', 'C++', 'cc cp cpp cxx c++ hh hpp hxx h++ ipp inl'], ['c', 'C', 'c h'],
  ['xml', 'XML', 'xml xsd xslt rss opml tld'], ['git', 'Diff', 'diff patch'], ['haskell', 'Haskell', 'hs lhs'],
  ['clojure', 'Clojure', 'clj'], ['makefile', 'Make', 'mk mak make makefile gnumakefile ocamlmakefile'],
  ['tex', 'TeX', 'tex ltx sty bib cls'], ['scala', 'Scala', 'scala'], ['sbt', 'sbt', 'sbt'], ['svg', 'SVG', 'svg'],
  ['lua', 'Lua', 'lua'], ['php', 'PHP', 'php php3 php4 php5 php7 phps phpt phtml'], ['perl', 'Perl', 'pl pm pod'],
  ['d', 'D', 'd di'], ['R', 'R', 'r rd rprofile'], ['ocaml', 'OCaml', 'ml mli mll mly'], ['gradle', 'Gradle', 'gradle'],
  ['apple', 'AppleScript', 'applescript'], ['windows', 'Batch', 'bat cmd'], ['config', 'Properties', 'properties'],
];
const labels = new Map();
for (const [icon, language, extensions] of formats) {
  for (const ext of extensions.split(' ')) labels.set(ext, [icon, language]);
}

// Keep the native select as the submitted field and the no-script fallback.
const picker = document.createElement('span');
picker.className = 'format-picker';
const trigger = document.createElement('button');
trigger.id = 'format-trigger';
trigger.type = 'button';
trigger.setAttribute('aria-haspopup', 'listbox');
trigger.setAttribute('aria-expanded', 'false');
const list = document.createElement('span');
list.id = 'format-list';
list.className = 'format-list';
list.hidden = true;
list.setAttribute('role', 'listbox');
const label = extension.labels[0];
label.id = 'format-label';
list.setAttribute('aria-labelledby', label.id);
trigger.setAttribute('aria-labelledby', `${label.id} ${trigger.id}`);
trigger.setAttribute('aria-controls', list.id);
for (const option of extension.options) {
  const ext = option.value;
  const [icon, language] = ext === 'C' ? ['cpp', 'C++'] : labels.get(ext.toLowerCase()) || ['default', ''];
  const row = document.createElement('span');
  row.setAttribute('role', 'option');
  row.tabIndex = -1;
  const image = document.createElement('img');
  image.src = `/seti/${icon}.svg`;
  image.alt = '';
  image.width = image.height = 24;
  row.append(image, language ? `${language} · ${ext}` : ext);
  list.append(row);
}
function syncSelection() {
  const selected = list.children[extension.selectedIndex];
  trigger.replaceChildren(...Array.from(selected.childNodes, node => node.cloneNode(true)));
  for (const row of list.children) row.setAttribute('aria-selected', String(row === selected));
}
function toggleList(open) {
  list.hidden = !open;
  trigger.setAttribute('aria-expanded', String(open));
  if (open) list.children[extension.selectedIndex].focus();
}
function choose(row) {
  extension.selectedIndex = Array.prototype.indexOf.call(list.children, row);
  syncSelection();
  toggleList(false);
  trigger.focus();
}
trigger.addEventListener('click', () => toggleList(list.hidden));
trigger.addEventListener('keydown', e => {
  if (['ArrowDown', 'ArrowUp'].includes(e.key)) { e.preventDefault(); toggleList(true); }
});
list.addEventListener('click', e => {
  const row = e.target.closest('[role=option]');
  if (row) choose(row);
});
let prefix = '', lastTyped = 0;
list.addEventListener('keydown', e => {
  const row = e.target;
  switch (e.key) {
    case 'ArrowDown': (row.nextElementSibling || row).focus(); break;
    case 'ArrowUp': (row.previousElementSibling || row).focus(); break;
    case 'Home': list.firstElementChild.focus(); break;
    case 'End': list.lastElementChild.focus(); break;
    case 'Enter': case ' ': choose(row); break;
    case 'Escape': toggleList(false); trigger.focus(); break;
    default:
      if (e.key.length !== 1 || e.ctrlKey || e.metaKey || e.altKey) return;
      prefix = (Date.now() - lastTyped < 700 ? prefix : '') + e.key.toLowerCase();
      lastTyped = Date.now();
      Array.from(list.children).find((item, i) => item.textContent.toLowerCase().startsWith(prefix) || extension.options[i].value.toLowerCase().startsWith(prefix))?.focus();
  }
  e.preventDefault();
});
picker.append(trigger, list);
extension.after(picker);
extension.hidden = true;
label.htmlFor = trigger.id;
picker.addEventListener('focusout', e => { if (!picker.contains(e.relatedTarget)) toggleList(false); });
document.addEventListener('pointerdown', e => { if (!picker.contains(e.target)) toggleList(false); });
function updateForm() {
  const selected = file.files.length > 0;
  text.disabled = selected;
  text.required = !selected;
  trigger.disabled = extension.disabled = selected;
  fileName.textContent = selected ? file.files[0].name : '';
  share.setAttribute('form', selected ? fileForm.id : 'text-form');
  toggleList(false);
  syncSelection();
}
file.addEventListener('change', updateForm);
fileForm.addEventListener('reset', () => {
  // Native reset clears only the attachment, after the reset event returns.
  requestAnimationFrame(() => { updateForm(); text.focus({ preventScroll: true }); });
});
fileForm.classList.add('enhanced');
document.querySelector('#share-file').hidden = true;
window.addEventListener('pageshow', updateForm);
updateForm();
