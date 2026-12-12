// Keep example forms local, including when Enter triggers implicit submission.
document.addEventListener('submit', event => event.preventDefault());

const picker = document.querySelector('#catalogue-components-choice');
if (picker) {
  picker.form.addEventListener('submit', () => {
    if (picker.value) location.assign(picker.value);
  });
  picker.addEventListener('keydown', event => {
    if (event.key === 'Enter') {
      event.preventDefault();
      picker.form.requestSubmit();
    }
  });
}

const width = document.querySelector('#catalogue-preview-width');
if (width) {
  const frames = document.querySelectorAll('iframe.armature-catalogue-preview');
  width.addEventListener('change', () => {
    for (const frame of frames) frame.width = width.value === 'wide' ? '100%' : width.value;
    document.querySelector('#catalogue-preview-status').textContent =
      'Preview width: ' + width.selectedOptions[0].textContent;
  });

  function syncTheme(frame) {
    const theme = document.documentElement.dataset.armatureTheme;
    // A srcdoc navigation can be between documents until the frame fires load.
    const root = frame.contentDocument?.documentElement;
    if (!root) return;
    if (theme) root.dataset.armatureTheme = theme;
    else delete root.dataset.armatureTheme;
  }
  for (const frame of frames) {
    frame.addEventListener('load', () => syncTheme(frame));
    syncTheme(frame);
  }
  new MutationObserver(() => frames.forEach(syncTheme))
    .observe(document.documentElement, { attributes: true, attributeFilter: ['data-armature-theme'] });
}
