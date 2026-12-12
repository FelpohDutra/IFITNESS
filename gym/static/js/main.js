document.addEventListener('DOMContentLoaded', () => {
  const toggleBtn = document.querySelector('[data-nav-toggle]');
  const navGroup = document.querySelector('[data-nav-menu]');

  if (toggleBtn && navGroup) {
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
  }

  const themeBtn = document.querySelector('[data-theme-toggle]');
  const root = document.documentElement;
  const themeMeta = document.querySelector('meta[name="theme-color"]');

  const syncThemeUI = (theme) => {
    const isDark = theme === 'dark';
    root.setAttribute('data-theme', theme);

    if (themeMeta) {
      themeMeta.setAttribute('content', isDark ? '#09150E' : '#0F2E1C');
    }

    if (themeBtn) {
      const sunIcon = themeBtn.querySelector('[data-theme-sun]');
      const moonIcon = themeBtn.querySelector('[data-theme-moon]');
      themeBtn.setAttribute('aria-pressed', String(isDark));
      themeBtn.setAttribute('aria-label', isDark ? 'Ativar modo diurno' : 'Ativar modo noturno');
      if (sunIcon && moonIcon) {
        sunIcon.hidden = !isDark;
        moonIcon.hidden = isDark;
      }
    }
  };

  syncThemeUI(root.getAttribute('data-theme') === 'dark' ? 'dark' : 'light');

  if (themeBtn) {
    themeBtn.addEventListener('click', () => {
      const nextTheme = root.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
      localStorage.setItem('ifitness-theme', nextTheme);
      syncThemeUI(nextTheme);
    });
  }
});
