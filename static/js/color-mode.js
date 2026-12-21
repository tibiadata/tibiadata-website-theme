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
    const themeCurrent = document.getElementById('site-theme-current');
    if (!themeControl || !themeCurrent) {
      return;
    }

    const systemTheme = window.matchMedia('(prefers-color-scheme: dark)');
    const effectiveTheme = () => selectedTheme === 'auto'
      ? (systemTheme.matches ? 'dark' : 'light')
      : selectedTheme;

    const updateControl = () => {
      const theme = effectiveTheme();
      themeControl.setAttribute('data-theme', theme);
      themeCurrent.textContent = themeControl.getAttribute(`data-label-${theme}`);
      themeControl.title = `${themeControl.getAttribute('data-label')}: ${themeCurrent.textContent}`;
    };

    updateControl();
    systemTheme.addEventListener('change', () => {
      if (selectedTheme === 'auto') {
        updateControl();
      }
    });
    themeControl.addEventListener('click', () => {
      selectedTheme = effectiveTheme() === 'dark' ? 'light' : 'dark';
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
