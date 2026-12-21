const assert = require('node:assert/strict');
const fs = require('node:fs');
const test = require('node:test');
const vm = require('node:vm');

const script = fs.readFileSync('static/js/color-mode.js', 'utf8');

test('restores a saved theme before rendering and persists selection changes', () => {
  const rootAttributes = {};
  const documentListeners = {};
  const controlListeners = {};
  const stored = { theme: 'dark' };
  const controlAttributes = {
    'data-label': 'Color theme',
    'data-label-light': 'Light',
    'data-label-dark': 'Dark',
  };
  const themeControl = {
    hidden: true,
    setAttribute: (name, value) => { controlAttributes[name] = value; },
    getAttribute: name => controlAttributes[name],
    addEventListener: (name, callback) => { controlListeners[name] = callback; },
  };
  const themeCurrent = { textContent: '' };

  vm.runInNewContext(script, {
    console,
    document: {
      documentElement: {
        setAttribute: (name, value) => { rootAttributes[name] = value; },
        removeAttribute: name => { delete rootAttributes[name]; },
      },
      addEventListener: (name, callback) => { documentListeners[name] = callback; },
      getElementById: id => id === 'site-theme-control' ? themeControl : themeCurrent,
    },
    window: {
      matchMedia: () => ({ matches: false, addEventListener: () => {} }),
      localStorage: {
        getItem: () => stored.theme,
        setItem: (key, value) => { stored.theme = value; },
      },
    },
  });

  assert.equal(rootAttributes['data-bs-theme'], 'dark');
  documentListeners.DOMContentLoaded();
  assert.equal(themeControl.hidden, false);
  assert.equal(controlAttributes['data-theme'], 'dark');
  assert.equal(themeCurrent.textContent, 'Dark');
  assert.equal(themeControl.title, 'Color theme: Dark');

  controlListeners.click();
  assert.equal(rootAttributes['data-bs-theme'], 'light');
  assert.equal(stored.theme, 'light');
  assert.equal(controlAttributes['data-theme'], 'light');
  assert.equal(themeCurrent.textContent, 'Light');

  controlListeners.click();
  assert.equal(rootAttributes['data-bs-theme'], 'dark');
  assert.equal(stored.theme, 'dark');
  assert.equal(controlAttributes['data-theme'], 'dark');
});

test('follows system changes until the first toggle', () => {
  const rootAttributes = {};
  const documentListeners = {};
  const controlListeners = {};
  const mediaListeners = {};
  const media = { matches: false, addEventListener: (name, callback) => { mediaListeners[name] = callback; } };
  const controlAttributes = {
    'data-label': 'Color theme',
    'data-label-light': 'Light',
    'data-label-dark': 'Dark',
  };
  const control = {
    hidden: true,
    setAttribute: (name, value) => { controlAttributes[name] = value; },
    getAttribute: name => controlAttributes[name],
    addEventListener: (name, callback) => { controlListeners[name] = callback; },
  };
  const current = { textContent: '' };
  let saved;

  vm.runInNewContext(script, {
    console,
    document: {
      documentElement: {
        setAttribute: (name, value) => { rootAttributes[name] = value; },
        removeAttribute: name => { delete rootAttributes[name]; },
      },
      addEventListener: (name, callback) => { documentListeners[name] = callback; },
      getElementById: id => id === 'site-theme-control' ? control : current,
    },
    window: {
      matchMedia: () => media,
      localStorage: { getItem: () => 'auto', setItem: (key, value) => { saved = value; } },
    },
  });

  documentListeners.DOMContentLoaded();
  assert.equal(controlAttributes['data-theme'], 'light');
  media.matches = true;
  mediaListeners.change();
  assert.equal(controlAttributes['data-theme'], 'dark');
  assert.equal(rootAttributes['data-bs-theme'], undefined);

  controlListeners.click();
  assert.equal(saved, 'light');
  assert.equal(rootAttributes['data-bs-theme'], 'light');
  assert.equal(controlAttributes['data-theme'], 'light');
  media.matches = false;
  mediaListeners.change();
  media.matches = true;
  mediaListeners.change();
  assert.equal(controlAttributes['data-theme'], 'light');
});

test('defaults to system mode when no valid theme is saved', () => {
  const rootAttributes = {};
  const documentListeners = {};

  vm.runInNewContext(script, {
    console,
    document: {
      documentElement: {
        setAttribute: (name, value) => { rootAttributes[name] = value; },
        removeAttribute: name => { delete rootAttributes[name]; },
      },
      addEventListener: (name, callback) => { documentListeners[name] = callback; },
      getElementById: () => null,
    },
    window: {
      localStorage: { getItem: () => 'invalid' },
    },
  });

  assert.equal(rootAttributes['data-bs-theme'], undefined);
  documentListeners.DOMContentLoaded();
});
