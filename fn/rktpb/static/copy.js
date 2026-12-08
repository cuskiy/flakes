const copy = document.querySelector('#copy');
const source = document.querySelector('#source');
if (copy && source && navigator.clipboard?.writeText) {
  const label = copy.textContent;
  const status = document.querySelector('#copy-status');
  copy.hidden = false;
  copy.addEventListener('click', async () => {
    copy.disabled = true;
    status.textContent = '';
    try {
      const text = source instanceof HTMLTemplateElement ? source.content.textContent : source.textContent;
      await navigator.clipboard.writeText(text);
      copy.textContent = 'Copied';
      setTimeout(() => {
        copy.textContent = label;
        copy.disabled = false;
      }, 1500);
    } catch {
      copy.disabled = false;
      status.textContent = 'Copy unavailable. Use Raw to select and copy the text.';
    }
  });
}
