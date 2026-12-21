const assert = require('node:assert/strict');
const fs = require('node:fs');
const test = require('node:test');
const vm = require('node:vm');

const script = fs.readFileSync('static/js/navigation.js', 'utf8');

test('navigation toggles on mobile and resets when the viewport changes', () => {
  const listeners = {};
  const attributes = {};
  const toggle = {
    hidden: true,
    setAttribute: (name, value) => { attributes[name] = value; },
    getAttribute: name => attributes[name],
    addEventListener: (name, callback) => { listeners[name] = callback; },
  };
  const navigation = { hidden: false };
  const media = {
    matches: true,
    addEventListener: (name, callback) => { listeners[name] = callback; },
  };
  vm.runInNewContext(script, {
    document: {
      querySelector: () => toggle,
      getElementById: () => navigation,
    },
    window: { matchMedia: () => media },
  });

  assert.equal(toggle.hidden, false);
  assert.equal(navigation.hidden, true);
  assert.equal(attributes['aria-expanded'], 'false');
  listeners.click();
  assert.equal(navigation.hidden, false);
  assert.equal(attributes['aria-expanded'], 'true');
  listeners.click();
  assert.equal(navigation.hidden, true);
  media.matches = false;
  listeners.change();
  assert.equal(toggle.hidden, true);
  assert.equal(navigation.hidden, false);
  media.matches = true;
  listeners.change();
  assert.equal(toggle.hidden, false);
  assert.equal(navigation.hidden, true);
  assert.equal(attributes['aria-expanded'], 'false');
});

test('script tolerates pages without navigation links', () => {
  vm.runInNewContext(script, {
    document: { querySelector: () => null, getElementById: () => null },
  });
});
