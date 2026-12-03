(() => {
    const THEME_LABELS = {
        light: 'Light',
        dark: 'Dark',
        ocean: 'Ocean',
        forest: 'Forest',
        sunset: 'Sunset',
        system: 'System'
    };

    function syncThemeControls() {
        const pref = typeof window.getGsmTheme === 'function'
            ? window.getGsmTheme()
            : (localStorage.getItem('gsm-school-theme') || 'light');

        document.querySelectorAll('[data-theme-current-label]').forEach(el => {
            el.textContent = THEME_LABELS[pref] || 'Light';
        });

        document.querySelectorAll('[data-theme-choice]').forEach(btn => {
            const isActive = btn.getAttribute('data-theme-choice') === pref;
            btn.classList.toggle('is-active', isActive);
            btn.setAttribute('aria-pressed', isActive ? 'true' : 'false');
        });

        const select = document.getElementById('theme-preference');
        if (select && select.value !== pref) {
            select.value = pref;
        }
    }

    document.addEventListener('click', event => {
        const trigger = event.target.closest('[data-theme-choice]');
        if (!trigger) return;
        const choice = trigger.getAttribute('data-theme-choice');
        if (choice && typeof window.setGsmTheme === 'function') {
            window.setGsmTheme(choice);
        }
    });

    window.addEventListener('gsm-theme-changed', syncThemeControls);

    const mediaQuery = window.matchMedia('(prefers-color-scheme: dark)');
    if (typeof mediaQuery.addEventListener === 'function') {
        mediaQuery.addEventListener('change', () => {
            if ((localStorage.getItem('gsm-school-theme') || 'light') === 'system' && typeof window.setGsmTheme === 'function') {
                window.setGsmTheme('system');
            }
        });
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', syncThemeControls);
    } else {
        syncThemeControls();
    }
})();
