const copy = document.querySelector('#copy');
const source = document.querySelector('#source');
if (copy && source && navigator.clipboard?.writeText) {
  copy.hidden = false;
  copy.addEventListener('click', async () => {
    const status = document.querySelector('#copy-status');
    try {
      const text = source instanceof HTMLTemplateElement ? source.content.textContent : source.textContent;
      await navigator.clipboard.writeText(text);
      status.textContent = 'Copied.';
    } catch {
      status.textContent = 'Copy unavailable. Use Raw to select and copy the text.';
    }
  });
}
