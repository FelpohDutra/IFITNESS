document.addEventListener('DOMContentLoaded', () => {
  const toggleBtn = document.querySelector('[data-nav-toggle]');
  const navGroup = document.querySelector('[data-nav-menu]');

  if (!toggleBtn || !navGroup) {
    return;
  }

  const iconOpen = toggleBtn.querySelector('[data-icon-open]');
  const iconClose = toggleBtn.querySelector('[data-icon-close]');

  const setMenuState = (open) => {
    navGroup.classList.toggle('is-open', open);
    toggleBtn.setAttribute('aria-expanded', String(open));
    toggleBtn.setAttribute('aria-label', open ? 'Fechar menu' : 'Abrir menu');

    if (iconOpen && iconClose) {
      iconOpen.hidden = open;
      iconClose.hidden = !open;
    }
  };

  toggleBtn.addEventListener('click', () => {
    const isExpanded = toggleBtn.getAttribute('aria-expanded') === 'true';
    setMenuState(!isExpanded);
  });

  navGroup.querySelectorAll('a').forEach((link) => {
    link.addEventListener('click', () => {
      if (navGroup.classList.contains('is-open')) {
        setMenuState(false);
      }
    });
  });

  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape' && navGroup.classList.contains('is-open')) {
      setMenuState(false);
      toggleBtn.focus();
    }
  });
});
