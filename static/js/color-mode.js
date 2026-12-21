(() => {
  const storageKey = 'tibiadata-color-mode';
  const validThemes = ['auto', 'light', 'dark'];
  const root = document.documentElement;
  let selectedTheme = 'auto';

  try {
    const savedTheme = window.localStorage.getItem(storageKey);
    if (validThemes.includes(savedTheme)) {
      selectedTheme = savedTheme;
    }
  } catch (error) {
    console.error('Unable to read the saved color theme.', error);
  }

  const applyTheme = theme => {
    if (theme === 'auto') {
      root.removeAttribute('data-bs-theme');
      return;
    }

    root.setAttribute('data-bs-theme', theme);
  };

  applyTheme(selectedTheme);

  document.addEventListener('DOMContentLoaded', () => {
    const themeControl = document.getElementById('site-theme-control');
    const themeSelect = document.getElementById('site-theme');
    if (!themeControl || !themeSelect) {
      return;
    }

    const updateControl = () => {
      themeSelect.value = selectedTheme;
      themeControl.setAttribute('data-theme', selectedTheme);
    };

    updateControl();
    themeSelect.addEventListener('change', () => {
      selectedTheme = themeSelect.value;
      applyTheme(selectedTheme);
      updateControl();

      try {
        window.localStorage.setItem(storageKey, selectedTheme);
      } catch (error) {
        console.error('Unable to save the selected color theme.', error);
      }
    });
    themeControl.hidden = false;
  }, { once: true });
})();
