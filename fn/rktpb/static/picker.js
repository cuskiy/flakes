const file = document.querySelector('#attachment');
const text = document.querySelector('#content');
const extension = document.querySelector('#ext');
const clear = document.querySelector('#clear-file');

function updateForm() {
  const selected = file.files.length > 0;
  text.disabled = selected;
  text.required = !selected;
  extension.disabled = selected;
  clear.hidden = !selected;
}

file.addEventListener('change', updateForm);
clear.addEventListener('click', () => {
  file.value = '';
  updateForm();
  text.focus();
});
window.addEventListener('pageshow', updateForm);
updateForm();
