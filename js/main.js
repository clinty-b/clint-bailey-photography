(() => {
  'use strict';

  const CATEGORY_LABELS = {
    landscape: 'Landscape',
    'street-architecture': 'Street & Architecture',
    film: 'Film',
    portrait: 'Portrait',
    sports: 'Sports',
  };

  /* ---------- Render gallery from data ---------- */
  const galleryContainer = document.querySelector('.gallery');
  if (galleryContainer && window.PORTFOLIO_PHOTOS) {
    const frag = document.createDocumentFragment();
    window.PORTFOLIO_PHOTOS.forEach((p) => {
      const labels = p.categories.map((c) => CATEGORY_LABELS[c] || c);
      const el = document.createElement('figure');
      el.className = 'gallery-item';
      el.dataset.categories = p.categories.join(',');
      el.dataset.categoryLabel = labels.join(' / ');
      el.dataset.title = p.title;
      el.dataset.full = `images/full/${p.file}`;
      el.innerHTML = `
        <img src="images/thumb/${p.file}" alt="${p.alt}" loading="lazy" decoding="async" width="${p.w}" height="${p.h}">
        <button class="item-trigger" type="button" aria-label="View ${p.title} full size"></button>
        <figcaption class="caption">
          <span class="cat">${labels.join(' / ')}</span>
          <span class="title">${p.title}</span>
        </figcaption>
      `;
      frag.appendChild(el);
    });
    galleryContainer.appendChild(frag);
  }

  /* ---------- Header scroll state ---------- */
  const header = document.querySelector('.site-header');
  const onScroll = () => {
    header.classList.toggle('is-scrolled', window.scrollY > 24);
  };
  onScroll();
  window.addEventListener('scroll', onScroll, { passive: true });

  /* ---------- Mobile menu ---------- */
  const navToggle = document.querySelector('.nav-toggle');
  const mobileMenu = document.querySelector('.mobile-menu');
  if (navToggle && mobileMenu) {
    const closeMenu = () => {
      mobileMenu.classList.remove('is-open');
      navToggle.setAttribute('aria-expanded', 'false');
      document.body.style.overflow = '';
    };
    const openMenu = () => {
      mobileMenu.classList.add('is-open');
      navToggle.setAttribute('aria-expanded', 'true');
      document.body.style.overflow = 'hidden';
    };
    navToggle.addEventListener('click', () => {
      mobileMenu.classList.contains('is-open') ? closeMenu() : openMenu();
    });
    mobileMenu.querySelectorAll('a').forEach((a) => a.addEventListener('click', closeMenu));
    window.addEventListener('keydown', (e) => {
      if (e.key === 'Escape') closeMenu();
    });
  }

  /* ---------- Active nav link on scroll ---------- */
  const sections = document.querySelectorAll('main section[id]');
  const navLinks = document.querySelectorAll('.nav-links a, .mobile-menu a');
  if (sections.length && 'IntersectionObserver' in window) {
    const spy = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            const id = entry.target.getAttribute('id');
            navLinks.forEach((link) => {
              link.classList.toggle('is-active', link.getAttribute('href') === `#${id}`);
            });
          }
        });
      },
      { rootMargin: '-45% 0px -50% 0px' }
    );
    sections.forEach((s) => spy.observe(s));
  }

  /* ---------- Scroll reveal ---------- */
  const revealEls = document.querySelectorAll('.reveal');
  if ('IntersectionObserver' in window) {
    const revealObserver = new IntersectionObserver(
      (entries, obs) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            entry.target.classList.add('is-visible');
            obs.unobserve(entry.target);
          }
        });
      },
      { threshold: 0.15 }
    );
    revealEls.forEach((el) => revealObserver.observe(el));
  } else {
    revealEls.forEach((el) => el.classList.add('is-visible'));
  }

  /* ---------- Gallery filter ---------- */
  const filterBar = document.querySelector('.filter-bar');
  const galleryItems = document.querySelectorAll('.gallery-item');

  const applyFilter = (filter) => {
    galleryItems.forEach((item) => {
      const cats = item.dataset.categories.split(',');
      const match = filter === 'all' || cats.includes(filter);
      item.classList.toggle('is-hidden', !match);
    });
  };

  if (filterBar) {
    filterBar.addEventListener('click', (e) => {
      const btn = e.target.closest('.filter-btn');
      if (!btn) return;
      filterBar.querySelectorAll('.filter-btn').forEach((b) => b.classList.remove('is-active'));
      btn.classList.add('is-active');
      applyFilter(btn.dataset.filter);
    });
  }

  /* ---------- Lightbox ---------- */
  const lightbox = document.querySelector('.lightbox');
  const lightboxImg = lightbox ? lightbox.querySelector('img') : null;
  const lightboxCat = lightbox ? lightbox.querySelector('.lightbox-caption .cat') : null;
  const lightboxTitle = lightbox ? lightbox.querySelector('.lightbox-caption .title') : null;
  const triggers = Array.from(document.querySelectorAll('.gallery-item'));
  let currentIndex = 0;
  let lastFocused = null;

  const visibleTriggers = () => triggers.filter((t) => !t.classList.contains('is-hidden'));

  const showAt = (index) => {
    const list = visibleTriggers();
    if (!list.length) return;
    currentIndex = (index + list.length) % list.length;
    const item = list[currentIndex];
    const full = item.dataset.full;
    const cat = item.dataset.categoryLabel || '';
    const title = item.dataset.title || '';
    lightboxImg.src = full;
    lightboxImg.alt = title;
    lightboxCat.textContent = cat;
    lightboxTitle.textContent = title;
  };

  const openLightbox = (item) => {
    lastFocused = document.activeElement;
    const list = visibleTriggers();
    currentIndex = list.indexOf(item);
    showAt(currentIndex);
    lightbox.classList.add('is-open');
    lightbox.setAttribute('aria-hidden', 'false');
    document.body.style.overflow = 'hidden';
    lightbox.querySelector('.lightbox-close').focus();
  };

  const closeLightbox = () => {
    lightbox.classList.remove('is-open');
    lightbox.setAttribute('aria-hidden', 'true');
    document.body.style.overflow = '';
    if (lastFocused) lastFocused.focus();
  };

  triggers.forEach((item) => {
    const btn = item.querySelector('.item-trigger');
    if (btn) btn.addEventListener('click', () => openLightbox(item));
  });

  if (lightbox) {
    lightbox.querySelector('.lightbox-close').addEventListener('click', closeLightbox);
    lightbox.querySelector('.lightbox-prev').addEventListener('click', () => showAt(currentIndex - 1));
    lightbox.querySelector('.lightbox-next').addEventListener('click', () => showAt(currentIndex + 1));
    lightbox.addEventListener('click', (e) => {
      if (e.target === lightbox) closeLightbox();
    });
    window.addEventListener('keydown', (e) => {
      if (!lightbox.classList.contains('is-open')) return;
      if (e.key === 'Escape') closeLightbox();
      if (e.key === 'ArrowRight') showAt(currentIndex + 1);
      if (e.key === 'ArrowLeft') showAt(currentIndex - 1);
    });
  }

  /* ---------- Footer year ---------- */
  const yearEl = document.querySelector('[data-year]');
  if (yearEl) yearEl.textContent = new Date().getFullYear();
})();
