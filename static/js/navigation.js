const toggle = document.querySelector('.site-nav-toggle');
const navigation = document.getElementById('site-navigation');

if (toggle && navigation) {
  const mobile = window.matchMedia('(max-width: 991.98px)');
  const updateLayout = () => {
    toggle.hidden = !mobile.matches;
    toggle.setAttribute('aria-expanded', 'false');
    navigation.hidden = mobile.matches;
  };

  updateLayout();
  mobile.addEventListener('change', updateLayout);
  toggle.addEventListener('click', () => {
    const expanded = toggle.getAttribute('aria-expanded') === 'true';
    toggle.setAttribute('aria-expanded', String(!expanded));
    navigation.hidden = expanded;
  });
}
