const assert = require('node:assert/strict');
const fs = require('node:fs');
const test = require('node:test');
const vm = require('node:vm');

const script = fs.readFileSync('static/js/color-mode.js', 'utf8');

test('restores a saved theme before rendering and persists selection changes', () => {
  const rootAttributes = {};
  const documentListeners = {};
  const selectListeners = {};
  const stored = { theme: 'dark' };
  const controlAttributes = {};
  const themeControl = {
    hidden: true,
    setAttribute: (name, value) => { controlAttributes[name] = value; },
  };
  const themeSelect = {
    value: '',
    addEventListener: (name, callback) => { selectListeners[name] = callback; },
  };

  vm.runInNewContext(script, {
    console,
    document: {
      documentElement: {
        setAttribute: (name, value) => { rootAttributes[name] = value; },
        removeAttribute: name => { delete rootAttributes[name]; },
      },
      addEventListener: (name, callback) => { documentListeners[name] = callback; },
      getElementById: id => id === 'site-theme-control' ? themeControl : themeSelect,
    },
    window: {
      localStorage: {
        getItem: () => stored.theme,
        setItem: (key, value) => { stored.theme = value; },
      },
    },
  });

  assert.equal(rootAttributes['data-bs-theme'], 'dark');
  documentListeners.DOMContentLoaded();
  assert.equal(themeControl.hidden, false);
  assert.equal(themeSelect.value, 'dark');
  assert.equal(controlAttributes['data-theme'], 'dark');

  themeSelect.value = 'auto';
  selectListeners.change();
  assert.equal(rootAttributes['data-bs-theme'], undefined);
  assert.equal(stored.theme, 'auto');
  assert.equal(controlAttributes['data-theme'], 'auto');

  themeSelect.value = 'light';
  selectListeners.change();
  assert.equal(rootAttributes['data-bs-theme'], 'light');
  assert.equal(stored.theme, 'light');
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
