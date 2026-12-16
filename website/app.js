/**
 * Daisies & Drills: Bloom LPT — Official Website Interactivity
 * - Custom SVG Cursor: Daisy Flower (default) -> Power Drill (hovering buttons/interactive controls)
 * - 30% Opacity Animated Daisy & Drill Background: Mouse-reactive parallax, proximity tilt & click pop
 * - All navigation links, mini-drill, Bloom Feed, App Tour, PRC 2053(A) Pathway Explorer,
 *   Flashcards, and Download/Beta Access Modal are 100% live and functional.
 */
(function () {
  'use strict';

  const reducedMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  /* =========================================================================
   * 0. BRAND-THEMED OPENING INTRO & BLOOM CURTAIN REVEAL
   * ========================================================================= */
  const introEl = document.getElementById('bloom-intro');
  const introBar = document.getElementById('intro-bar');
  const introPct = document.getElementById('intro-pct');
  const introCaption = document.getElementById('intro-caption');
  const introSkipBtn = document.getElementById('intro-skip');

  if (introEl) {
    let introFinished = false;
    document.body.style.overflow = 'hidden';

    function openIntroCurtain() {
      if (introFinished) return;
      introFinished = true;
      if (introBar) introBar.style.width = '100%';
      if (introPct) introPct.textContent = '100%';
      if (introCaption) introCaption.textContent = 'Ready to bloom!';

      introEl.classList.add('is-opening');
      setTimeout(() => {
        introEl.classList.add('is-done');
        document.body.style.overflow = '';
      }, reducedMotion ? 160 : 800);
    }

    if (introSkipBtn) {
      introSkipBtn.addEventListener('click', openIntroCurtain);
    }

    if (reducedMotion) {
      setTimeout(openIntroCurtain, 220);
    } else {
      const durationMs = 1280;
      const startTime = performance.now();

      function tickIntro(now) {
        if (introFinished) return;
        const t = Math.min(1, (now - startTime) / durationMs);
        // Ease-out curve for crisp progress feel
        const eased = 1 - Math.pow(1 - t, 2.2);
        const pct = Math.round(eased * 100);

        if (introBar) introBar.style.width = `${pct}%`;
        if (introPct) introPct.textContent = `${pct}%`;
        if (introCaption) {
          if (pct < 38) introCaption.textContent = 'Sharpening drills…';
          else if (pct < 76) introCaption.textContent = 'Planting daisies…';
          else if (pct < 100) introCaption.textContent = 'Loading 1,500 LET drills…';
          else introCaption.textContent = 'Ready to bloom!';
        }

        if (t < 1) {
          requestAnimationFrame(tickIntro);
        } else {
          setTimeout(openIntroCurtain, 160);
        }
      }
      requestAnimationFrame(tickIntro);
    }
  }

  /* =========================================================================
   * 1. CUSTOM DAISY -> POWER DRILL CURSOR (Desktop / Fine Pointer)
   * ========================================================================= */
  const cursorEl = document.getElementById('bloom-cursor');
  const finePointer = window.matchMedia && window.matchMedia('(pointer: fine)').matches;

  if (cursorEl && finePointer) {
    document.body.classList.add('bloom-cursor-active');
    const daisySvg = cursorEl.querySelector('.cursor-daisy');

    let targetX = -100;
    let targetY = -100;
    let curX = -100;
    let curY = -100;
    let daisyAngle = 0;
    let visible = false;
    let isDrill = false;

    const INTERACTIVE_SELECTOR =
      'button, a, [role="button"], input, select, textarea, label, .flashcard, .feature-rail-btn, .pathway-chip, .deck-filter-btn, .dl-tab-btn';

    function updateHoverState(target) {
      const overInteractive = Boolean(target && target.closest && target.closest(INTERACTIVE_SELECTOR));
      if (overInteractive !== isDrill) {
        isDrill = overInteractive;
        cursorEl.classList.toggle('is-drill', isDrill);
      }
    }

    window.addEventListener('pointermove', (e) => {
      const dx = e.clientX - targetX;
      targetX = e.clientX;
      targetY = e.clientY;

      if (!visible) {
        curX = targetX;
        curY = targetY;
        visible = true;
        cursorEl.classList.add('is-visible');
      }

      if (!reducedMotion && !isDrill) {
        daisyAngle += Math.max(-10, Math.min(10, dx * 0.45));
      }
      updateHoverState(e.target);
    }, { passive: true });

    window.addEventListener('pointerdown', () => {
      cursorEl.classList.add('is-pressed');
    });

    window.addEventListener('pointerup', () => {
      cursorEl.classList.remove('is-pressed');
    });

    document.addEventListener('pointerleave', () => {
      visible = false;
      cursorEl.classList.remove('is-visible');
    });

    function tickCursor() {
      if (visible) {
        // Snappy interpolation so cursor feels crisp and zero-lag
        curX += (targetX - curX) * 0.42;
        curY += (targetY - curY) * 0.42;
        // Offset slightly so drill bit tip / daisy center aligns intuitively with hotspot
        const offsetX = isDrill ? -4 : -18;
        const offsetY = isDrill ? -14 : -18;
        cursorEl.style.transform = `translate3d(${(curX + offsetX).toFixed(1)}px, ${(curY + offsetY).toFixed(1)}px, 0)`;

        if (daisySvg && !isDrill && !reducedMotion) {
          daisySvg.style.transform = `rotate(${daisyAngle.toFixed(1)}deg)`;
        } else if (daisySvg && isDrill) {
          daisySvg.style.transform = '';
        }
      }
      requestAnimationFrame(tickCursor);
    }
    requestAnimationFrame(tickCursor);
  }

  /* =========================================================================
   * 2. FUN, LIVELY 30% DAISY & DRILL INTERACTIVE BACKGROUND + PETAL BURSTS
   * ========================================================================= */
  const SVG_NS = 'http://www.w3.org/2000/svg';

  function createDaisySvg({ size, top, left, parallax, reverse, darkBg, delay }) {
    const svg = document.createElementNS(SVG_NS, 'svg');
    svg.setAttribute('viewBox', '0 0 24 24');
    svg.setAttribute('fill', 'none');
    svg.setAttribute('data-parallax', String(parallax));
    svg.setAttribute('data-motif-type', 'daisy');
    svg.className.baseVal = `bg-motif ${reverse ? 'animate-daisy-float-delayed' : 'animate-daisy-float'} absolute`;
    svg.style.width = `${size}px`;
    svg.style.height = `${size}px`;
    svg.style.top = top;
    svg.style.left = left;
    if (delay) svg.style.animationDelay = `${delay}s`;

    const stroke = darkBg ? '#FEFCF7' : '#3A1D0C';
    const petalFill = darkBg ? '#FFC815' : '#FEFCF7';
    const centerFill = darkBg ? '#FEFCF7' : '#3A1D0C';
    const spinCls = reverse ? 'animate-daisy-reverse' : 'animate-daisy-slow';
    svg.innerHTML = `
      <g class="${spinCls}" stroke="${stroke}" stroke-width="1.15" fill="${petalFill}">
        <ellipse cx="12" cy="5.2" rx="2.1" ry="3.4"></ellipse><ellipse cx="12" cy="18.8" rx="2.1" ry="3.4"></ellipse>
        <ellipse cx="5.2" cy="12" rx="3.4" ry="2.1"></ellipse><ellipse cx="18.8" cy="12" rx="3.4" ry="2.1"></ellipse>
        <ellipse cx="7.2" cy="7.2" rx="2.1" ry="3.2" transform="rotate(-45 7.2 7.2)"></ellipse><ellipse cx="16.8" cy="16.8" rx="2.1" ry="3.2" transform="rotate(-45 16.8 16.8)"></ellipse>
        <ellipse cx="16.8" cy="7.2" rx="2.1" ry="3.2" transform="rotate(45 16.8 7.2)"></ellipse><ellipse cx="7.2" cy="16.8" rx="2.1" ry="3.2" transform="rotate(45 7.2 16.8)"></ellipse>
      </g>
      <circle cx="12" cy="12" r="3.2" fill="${centerFill}"></circle>
    `;
    return svg;
  }

  function createDrillSvg({ size, top, left, parallax, angle, darkBg, delay }) {
    const svg = document.createElementNS(SVG_NS, 'svg');
    svg.setAttribute('viewBox', '0 0 64 64');
    svg.setAttribute('fill', 'none');
    svg.setAttribute('data-parallax', String(parallax));
    svg.setAttribute('data-motif-type', 'drill');
    svg.className.baseVal = 'bg-motif animate-daisy-float-delayed absolute';
    svg.style.width = `${size}px`;
    svg.style.height = `${size}px`;
    svg.style.top = top;
    svg.style.left = left;
    if (delay) svg.style.animationDelay = `${delay}s`;

    const stroke = darkBg ? '#FEFCF7' : '#3A1D0C';
    const bodyFill = darkBg ? '#FFC815' : '#FEFCF7';
    const gripFill = darkBg ? '#FEFCF7' : '#3A1D0C';
    svg.innerHTML = `
      <g transform="rotate(${angle} 32 32)">
        <path d="M6 26 L18 26 L18 30 L6 30 Z" fill="#FEFCF7" stroke="${stroke}" stroke-width="1.8" stroke-linejoin="round"></path>
        <path d="M9 26 L11 30 M13 26 L15 30" stroke="${stroke}" stroke-width="1.4"></path>
        <rect x="18" y="23" width="9" height="10" rx="2" fill="${gripFill}"></rect>
        <path d="M27 20 H47 C51 20 53 23 53 27 V31 C53 34 50 36 47 36 H27 Z" fill="${bodyFill}" stroke="${stroke}" stroke-width="2" stroke-linejoin="round"></path>
        <path d="M35 36 L32 52 C31.5 54 33 56 35.5 56 H41 C43 56 44 54.5 44.5 52.5 L47 36 Z" fill="${gripFill}"></path>
      </g>
    `;
    return svg;
  }

  function createSparkleSvg({ size, top, left, color, dur, delay }) {
    const svg = document.createElementNS(SVG_NS, 'svg');
    svg.setAttribute('viewBox', '0 0 24 24');
    svg.setAttribute('fill', 'none');
    svg.className.baseVal = 'bg-sparkle absolute';
    svg.style.width = `${size}px`;
    svg.style.height = `${size}px`;
    svg.style.top = top;
    svg.style.left = left;
    svg.style.setProperty('--dur', `${dur}s`);
    svg.style.setProperty('--delay', `${delay}s`);
    svg.innerHTML = `<path d="M12 2 L14.4 9.6 L22 12 L14.4 14.4 L12 22 L9.6 14.4 L2 12 L9.6 9.6 Z" fill="${color}" stroke="#3A1D0C" stroke-width="0.9"></path>`;
    return svg;
  }

  // Enrich each interactive background layer with extra lively mini daisies, drills & sparkles
  const bgLayers = Array.from(document.querySelectorAll('.interactive-bg-layer'));
  bgLayers.forEach((layer, idx) => {
    const section = layer.closest('section');
    const isDark = Boolean(section && section.classList.contains('bg-secondary'));
    const isHero = idx === 0;
    const sparkleColor = isDark ? '#FFC815' : '#FEFCF7';

    const extras = isHero
      ? [
          { type: 'daisy', size: 42, top: '34%', left: '16%', parallax: 26, reverse: true, delay: 0.7 },
          { type: 'daisy', size: 36, top: '26%', left: '80%', parallax: -24, reverse: false, delay: 1.5 },
          { type: 'drill', size: 52, top: '54%', left: '86%', parallax: 22, angle: -18, delay: 1.1 },
          { type: 'daisy', size: 32, top: '14%', left: '34%', parallax: -18, reverse: true, delay: 2.1 },
          { type: 'drill', size: 46, top: '12%', left: '66%', parallax: 18, angle: 24, delay: 0.4 },
          { type: 'sparkle', size: 18, top: '22%', left: '24%', dur: 4.2, delay: 0.3 },
          { type: 'sparkle', size: 22, top: '42%', left: '74%', dur: 5.1, delay: 1.2 },
          { type: 'sparkle', size: 16, top: '62%', left: '28%', dur: 3.9, delay: 2.0 },
          { type: 'sparkle', size: 20, top: '18%', left: '52%', dur: 4.8, delay: 0.9 }
        ]
      : [
          { type: 'daisy', size: 44, top: '24%', left: '6%', parallax: 20, reverse: true, delay: 0.6 },
          { type: 'drill', size: 50, top: '70%', left: '88%', parallax: -22, angle: 16, delay: 1.3 },
          { type: 'daisy', size: 34, top: '14%', left: '72%', parallax: -16, reverse: false, delay: 1.9 },
          { type: 'sparkle', size: 18, top: '32%', left: '46%', dur: 4.6, delay: 0.5 },
          { type: 'sparkle', size: 16, top: '78%', left: '22%', dur: 5.2, delay: 1.4 }
        ];

    extras.forEach((item) => {
      if (item.type === 'daisy') {
        layer.appendChild(createDaisySvg({ ...item, darkBg: isDark }));
      } else if (item.type === 'drill') {
        layer.appendChild(createDrillSvg({ ...item, darkBg: isDark }));
      } else if (item.type === 'sparkle') {
        layer.appendChild(createSparkleSvg({ ...item, color: sparkleColor }));
      }
    });
  });

  // Playful mini daisy/spark petal burst helper
  let activeParticles = 0;
  function spawnPetalBurst(clientX, clientY, count) {
    if (reducedMotion || activeParticles > 28) return;
    for (let i = 0; i < count; i++) {
      activeParticles++;
      const el = document.createElement('span');
      el.className = 'bloom-particle';
      const angle = (Math.PI * 2 * i) / count + (Math.random() - 0.5) * 0.6;
      const dist = 28 + Math.random() * 44;
      const px = Math.cos(angle) * dist;
      const py = Math.sin(angle) * dist - 12;
      const pr = (Math.random() > 0.5 ? 1 : -1) * (90 + Math.random() * 140);
      el.style.left = `${clientX - 7}px`;
      el.style.top = `${clientY - 7}px`;
      el.style.setProperty('--px', `${px.toFixed(1)}px`);
      el.style.setProperty('--py', `${py.toFixed(1)}px`);
      el.style.setProperty('--pr', `${pr.toFixed(0)}deg`);
      const isWhite = i % 2 === 0;
      el.innerHTML = `<svg width="14" height="14" viewBox="0 0 16 16" fill="none"><ellipse cx="8" cy="8" rx="3.4" ry="6" fill="${isWhite ? '#FEFCF7' : '#FFC815'}" stroke="#3A1D0C" stroke-width="1.3"/></svg>`;
      document.body.appendChild(el);
      setTimeout(() => {
        el.remove();
        activeParticles = Math.max(0, activeParticles - 1);
      }, 700);
    }
  }

  const allMotifs = Array.from(document.querySelectorAll('.bg-motif[data-parallax]'));
  let mouseClientX = -9999;
  let mouseClientY = -9999;
  let lastTrailTime = 0;
  const heroSection = document.querySelector('.hero-stage');

  window.addEventListener('mousemove', (e) => {
    const speed = Math.hypot(e.clientX - mouseClientX, e.clientY - mouseClientY);
    mouseClientX = e.clientX;
    mouseClientY = e.clientY;

    // Gentle occasional petal trail when sweeping fast across the Hero background
    if (heroSection && !reducedMotion && speed > 36 && Date.now() - lastTrailTime > 260) {
      const rect = heroSection.getBoundingClientRect();
      if (e.clientY >= rect.top && e.clientY <= rect.bottom) {
        lastTrailTime = Date.now();
        spawnPetalBurst(e.clientX, e.clientY, 1);
      }
    }
  }, { passive: true });

  document.addEventListener('mouseleave', () => {
    mouseClientX = -9999;
    mouseClientY = -9999;
  });

  // Click any background daisy or drill for a playful spin + petal confetti burst!
  allMotifs.forEach((m) => {
    m.addEventListener('click', (e) => {
      m.classList.add('is-popped', 'is-spinning-fast');
      spawnPetalBurst(e.clientX, e.clientY, 7);
      setTimeout(() => {
        m.classList.remove('is-popped', 'is-spinning-fast');
      }, 900);
    });
  });

  // Clicking empty space on the Hero canvas also drops a fun little daisy burst
  if (heroSection) {
    heroSection.addEventListener('click', (e) => {
      if (e.target.closest('button, a, .bg-motif, input, select')) return;
      spawnPetalBurst(e.clientX, e.clientY, 6);
    });
  }

  if (allMotifs.length && !reducedMotion) {
    function tickMotifs() {
      const vw = window.innerWidth || 1280;
      const vh = window.innerHeight || 800;
      const hasMouse = mouseClientX > -9000;
      const nx = hasMouse ? (mouseClientX / vw - 0.5) : 0;
      const ny = hasMouse ? (mouseClientY / vh - 0.5) : 0;

      for (const m of allMotifs) {
        const rect = m.getBoundingClientRect();
        if (rect.bottom < -120 || rect.top > vh + 120) continue;

        const depth = parseFloat(m.getAttribute('data-parallax')) || 18;
        let tx = nx * depth;
        let ty = ny * depth;
        let rot = nx * (depth > 0 ? 12 : -12);
        let scale = 1;

        if (hasMouse) {
          const cx = rect.left + rect.width / 2;
          const cy = rect.top + rect.height / 2;
          const dx = cx - mouseClientX;
          const dy = cy - mouseClientY;
          const dist = Math.hypot(dx, dy);
          const radius = 230;

          if (dist < radius && dist > 0.1) {
            const strength = 1 - dist / radius;
            tx += (dx / dist) * strength * 30;
            ty += (dy / dist) * strength * 30;
            rot += (dx > 0 ? 1 : -1) * strength * 26;
            scale = 1 + strength * 0.2;
            m.classList.add('is-near');
          } else {
            m.classList.remove('is-near');
          }
        } else {
          m.classList.remove('is-near');
        }

        if (m.classList.contains('is-popped')) {
          scale = 1.28;
          rot += 28;
        }

        m.style.transform = `translate3d(${tx.toFixed(1)}px, ${ty.toFixed(1)}px, 0) rotate(${rot.toFixed(1)}deg) scale(${scale.toFixed(3)})`;
      }
      requestAnimationFrame(tickMotifs);
    }
    requestAnimationFrame(tickMotifs);
  }

  /* =========================================================================
   * 3. MOBILE NAVIGATION DRAWER & DESKTOP SCROLL-SPY
   * ========================================================================= */
  const mobileMenuBtn = document.getElementById('mobile-menu-btn');
  const mobileMenuIcon = document.getElementById('mobile-menu-icon');
  const mobileDrawer = document.getElementById('mobile-nav-drawer');

  function setMobileMenu(open) {
    if (!mobileMenuBtn || !mobileDrawer) return;
    mobileDrawer.classList.toggle('hidden', !open);
    mobileMenuBtn.setAttribute('aria-expanded', open ? 'true' : 'false');
    if (mobileMenuIcon) mobileMenuIcon.textContent = open ? 'close' : 'menu';
  }

  if (mobileMenuBtn && mobileDrawer) {
    mobileMenuBtn.addEventListener('click', () => {
      const isOpen = !mobileDrawer.classList.contains('hidden');
      setMobileMenu(!isOpen);
    });
    mobileDrawer.querySelectorAll('.mobile-nav-link').forEach((link) => {
      link.addEventListener('click', () => setMobileMenu(false));
    });
  }

  // Active nav link highlight on scroll
  const navLinks = Array.from(document.querySelectorAll('[data-nav-link]'));
  const observedSections = navLinks
    .map((a) => document.getElementById(a.getAttribute('data-nav-link')))
    .filter(Boolean);

  if ('IntersectionObserver' in window && observedSections.length) {
    const observer = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (!entry.isIntersecting) return;
          const id = entry.target.id;
          navLinks.forEach((link) => {
            link.classList.toggle('nav-link-active', link.getAttribute('data-nav-link') === id);
          });
        });
      },
      { rootMargin: '-35% 0px -50% 0px', threshold: 0.01 }
    );
    observedSections.forEach((sec) => observer.observe(sec));
  }

  /* =========================================================================
   * 4. HERO LIVE DAILY DRILL MINI-QUIZ (5 Real LET 2026-2027 Items)
   * ========================================================================= */
  const heroQuestions = [
    {
      tag: 'ProfEd • Teaching Profession',
      prompt: 'Which Republic Act is known as the Magna Carta for Public School Teachers?',
      options: ['A. R.A. 4670', 'B. R.A. 7836'],
      correctIndex: 0,
      okNote: "Correct! R.A. 4670 protects public school teachers' rights, welfare, and tenure.",
      errNote: 'R.A. 7836 is the Teachers Professionalization Act — try R.A. 4670!'
    },
    {
      tag: 'ProfEd • Assessment',
      prompt: 'An exit ticket used mid-unit to adjust tomorrow’s lesson exemplifies which assessment purpose?',
      options: ['A. Assessment OF Learning', 'B. Assessment FOR Learning'],
      correctIndex: 1,
      okNote: 'Correct! Assessment FOR Learning (formative) guides ongoing instruction.',
      errNote: 'Assessment OF Learning is summative at unit end — try Assessment FOR Learning!'
    },
    {
      tag: 'GenEd • Science',
      prompt: 'Which wind system brings cool, relatively dry northeast winds to the Philippines from Nov–Feb?',
      options: ['A. Amihan (NE Monsoon)', 'B. Habagat (SW Monsoon)'],
      correctIndex: 0,
      okNote: 'Correct! Amihan brings cool, dry NE air, while Habagat brings warm SW rains.',
      errNote: 'Habagat is the warm, wet Southwest Monsoon — try Amihan!'
    },
    {
      tag: 'GenEd • Filipino',
      prompt: 'Piliin ang pangungusap na may wastong gamit ng “nang” at “ng”:',
      options: ['A. Nag-aral siya ng mabuti.', 'B. Nag-aral siya nang mabuti.'],
      correctIndex: 1,
      okNote: 'Tama! Ginagamit ang “nang” bago ang pang-abay na pamaraan (“nang mabuti”).',
      errNote: 'Ginagamit ang “nang” sa pang-abay na pamaraan — subukan ang B!'
    },
    {
      tag: 'ProfEd • EdTech',
      prompt: 'Replacing a paper quiz with an online quiz that gives instant automated explanations is which SAMR level?',
      options: ['A. Substitution', 'B. Augmentation'],
      correctIndex: 1,
      okNote: 'Correct! Augmentation adds a functional improvement (instant feedback) to a direct swap.',
      errNote: 'Substitution adds zero functional change — try Augmentation!'
    }
  ];

  let heroQIdx = 0;
  const heroDrillTag = document.getElementById('hero-drill-tag');
  const heroDrillCounter = document.getElementById('hero-drill-counter');
  const heroDrillPrompt = document.getElementById('hero-drill-prompt');
  const heroDrillOptions = document.getElementById('hero-drill-options');
  const heroMiniNote = document.getElementById('hero-mini-note');
  const heroNextQBtn = document.getElementById('hero-next-q');

  function renderHeroDrill() {
    if (!heroDrillPrompt || !heroDrillOptions) return;
    const q = heroQuestions[heroQIdx];
    heroDrillTag.textContent = q.tag;
    heroDrillCounter.textContent = `Q${heroQIdx + 1} / ${heroQuestions.length}`;
    heroDrillPrompt.textContent = q.prompt;
    heroMiniNote.className = 'font-body text-body-md text-on-surface-variant text-pretty flex-1';
    heroMiniNote.textContent = 'Pick an answer to preview instant rationales.';

    heroDrillOptions.innerHTML = '';
    q.options.forEach((label, idx) => {
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.className =
        'hero-mini-opt text-left px-3 py-2 rounded-md bg-surface-container-low border border-outline-variant font-label text-label-md text-on-surface hover:border-secondary transition-colors';
      btn.textContent = label;
      btn.addEventListener('click', () => {
        const buttons = heroDrillOptions.querySelectorAll('.hero-mini-opt');
        buttons.forEach((b) => {
          b.className =
            'hero-mini-opt text-left px-3 py-2 rounded-md bg-surface-container-low border border-outline-variant font-label text-label-md text-on-surface transition-colors';
        });
        if (idx === q.correctIndex) {
          btn.className =
            'hero-mini-opt text-left px-3 py-2 rounded-md bg-primary-container border border-secondary font-label text-label-md text-secondary transition-colors';
          heroMiniNote.className = 'font-body text-body-md text-success text-pretty flex-1';
          heroMiniNote.textContent = q.okNote;
        } else {
          btn.className =
            'hero-mini-opt text-left px-3 py-2 rounded-md bg-error-container border border-error font-label text-label-md text-on-error-container transition-colors';
          heroMiniNote.className = 'font-body text-body-md text-error text-pretty flex-1';
          heroMiniNote.textContent = q.errNote;
        }
      });
      heroDrillOptions.appendChild(btn);
    });
  }

  if (heroNextQBtn) {
    heroNextQBtn.addEventListener('click', () => {
      heroQIdx = (heroQIdx + 1) % heroQuestions.length;
      renderHeroDrill();
    });
  }
  renderHeroDrill();

  /* =========================================================================
   * 5. HERO BLOOM FEED CARD (Interactive Mnemonics + Yellow Daisy Like)
   * ========================================================================= */
  const feedTips = [
    {
      avatar: 'JR',
      tag: 'ProfEd',
      html: 'Piaget’s 4 stages: <strong class="font-title text-secondary">Some People Can Fly</strong> (Sensorimotor, Preoperational, Concrete, Formal).',
      likes: 42,
      liked: true
    },
    {
      avatar: 'MC',
      tag: 'ProfEd',
      html: 'ADDIE Instructional Design: <strong class="font-title text-secondary">Always Design Dynamic Interactive Experiences</strong> (Analysis, Design, Dev, Impl, Eval).',
      likes: 37,
      liked: false
    },
    {
      avatar: 'AL',
      tag: 'GenEd',
      html: 'Linnaean Taxonomy: <strong class="font-title text-secondary">Dear King Philip Came Over For Good Soup</strong> (Domain → Species).',
      likes: 51,
      liked: true
    },
    {
      avatar: 'KD',
      tag: 'ProfEd',
      html: 'DepEd Core Values (RA 8491): <strong class="font-title text-secondary">Maka-Diyos, Maka-Tao, Makakalikasan, Makabansa</strong>.',
      likes: 64,
      liked: false
    }
  ];

  let feedIdx = 0;
  const heroFeedAvatar = document.getElementById('hero-feed-avatar');
  const heroFeedTag = document.getElementById('hero-feed-tag');
  const heroFeedText = document.getElementById('hero-feed-text');
  const heroDaisyBtn = document.getElementById('hero-daisy-btn');
  const heroPetals = document.getElementById('hero-daisy-petals');
  const heroCount = document.getElementById('hero-daisy-count');
  const heroNextTipBtn = document.getElementById('hero-next-tip');

  function renderHeroFeed() {
    const tip = feedTips[feedIdx];
    if (!heroFeedText || !heroDaisyBtn) return;
    heroFeedAvatar.textContent = tip.avatar;
    heroFeedTag.textContent = tip.tag;
    heroFeedText.innerHTML = tip.html;
    heroCount.textContent = String(tip.likes);
    heroDaisyBtn.setAttribute('aria-pressed', tip.liked ? 'true' : 'false');
    heroPetals.classList.toggle('text-primary', tip.liked);
    heroPetals.setAttribute('stroke', tip.liked ? '#3A1D0C' : 'currentColor');
    heroPetals.querySelectorAll('.hd-petal').forEach((p) => {
      p.setAttribute('fill', tip.liked ? 'currentColor' : 'transparent');
    });
  }

  if (heroDaisyBtn) {
    heroDaisyBtn.addEventListener('click', () => {
      const tip = feedTips[feedIdx];
      tip.liked = !tip.liked;
      tip.likes += tip.liked ? 1 : -1;
      renderHeroFeed();
    });
  }

  if (heroNextTipBtn) {
    heroNextTipBtn.addEventListener('click', () => {
      feedIdx = (feedIdx + 1) % feedTips.length;
      renderHeroFeed();
    });
  }
  renderHeroFeed();

  /* =========================================================================
   * 6. SCROLL-PINNED FEATURES STAGE (Stationary Emulator + In-Place Text Swap)
   * ========================================================================= */
  const featuresRunway = document.getElementById('features');
  const featuresStickyStage = featuresRunway ? featuresRunway.querySelector('.features-sticky-stage') : null;
  const featureSlides = Array.from(document.querySelectorAll('.feature-slide[data-feature-step]'));
  const railBtns = Array.from(document.querySelectorAll('.feature-rail-btn[data-rail-idx]'));
  const railFill = document.getElementById('features-rail-fill');
  const scrollHintEl = document.getElementById('features-scroll-hint');
  const phoneScreens = Array.from(document.querySelectorAll('.phone-screen[data-phone-screen]'));
  const phoneTabs = Array.from(document.querySelectorAll('#phone-bottom-nav .phone-nav-tab'));
  const phoneDotsWrap = document.getElementById('phone-dots');
  const phoneStepLabel = document.getElementById('phone-step-label');
  const phonePrevBtn = document.getElementById('phone-prev-btn');
  const phoneNextBtn = document.getElementById('phone-next-btn');
  const phoneEmulatorEl = document.getElementById('phone-emulator');

  if (featureSlides.length && phoneScreens.length) {
    const stepKeys = featureSlides.map((s) => s.getAttribute('data-feature-step'));
    const totalSteps = stepKeys.length;
    let activeStepIdx = 0;
    let pulseTimer = null;

    // Build 6 interactive dots under the phone emulator
    const dotBtns = [];
    if (phoneDotsWrap) {
      phoneDotsWrap.innerHTML = '';
      stepKeys.forEach((_, idx) => {
        const dot = document.createElement('button');
        dot.type = 'button';
        dot.setAttribute('aria-label', `Show feature ${idx + 1}`);
        dot.className = 'h-2 rounded-full transition-all duration-300';
        dot.addEventListener('click', () => jumpToFeature(idx));
        phoneDotsWrap.appendChild(dot);
        dotBtns.push(dot);
      });
    }

    function isDesktopPinned() {
      return Boolean(
        featuresRunway &&
        featuresStickyStage &&
        window.innerWidth >= 1024 &&
        featuresRunway.offsetHeight - featuresStickyStage.offsetHeight > 120
      );
    }

    function jumpToFeature(idx) {
      const target = Math.max(0, Math.min(totalSteps - 1, idx));
      if (isDesktopPinned()) {
        const scrollable = featuresRunway.offsetHeight - featuresStickyStage.offsetHeight;
        const runwayDocTop = featuresRunway.getBoundingClientRect().top + window.scrollY;
        const headerOffset = 72;
        const targetProgress = (target + 0.5) / totalSteps;
        const targetY = runwayDocTop - headerOffset + targetProgress * scrollable;
        window.scrollTo({ top: targetY, behavior: reducedMotion ? 'auto' : 'smooth' });
      } else {
        setActiveFeature(target, true);
        if (railFill) railFill.style.width = `${(((target + 1) / totalSteps) * 100).toFixed(1)}%`;
      }
    }

    function setActiveFeature(idx, animatePulse) {
      const clamped = Math.max(0, Math.min(totalSteps - 1, idx));
      const changed = clamped !== activeStepIdx;
      activeStepIdx = clamped;

      // 1. Directional in-place slide swap on the left text panel
      featureSlides.forEach((slide, i) => {
        slide.classList.toggle('is-active', i === clamped);
        slide.classList.toggle('is-above', i < clamped);
      });

      // 2. Highlight 01..06 rail pills
      railBtns.forEach((btn, i) => {
        btn.classList.toggle('is-active', i === clamped);
        btn.setAttribute('aria-selected', i === clamped ? 'true' : 'false');
      });

      // 3. Directional screen swap inside the stationary phone emulator
      phoneScreens.forEach((screen) => {
        const screenIdx = stepKeys.indexOf(screen.getAttribute('data-phone-screen'));
        screen.classList.toggle('is-active', screenIdx === clamped);
        screen.classList.toggle('is-above', screenIdx < clamped);
      });

      // 4. Highlight matching 4-tab bottom nav inside phone
      const targetTab = featureSlides[clamped].getAttribute('data-phone-target-tab') || 'home';
      phoneTabs.forEach((tab) => {
        const isCurrent = tab.getAttribute('data-phone-tab') === targetTab;
        tab.classList.toggle('text-secondary', isCurrent);
        tab.classList.toggle('font-bold', isCurrent);
        tab.classList.toggle('text-on-surface-variant', !isCurrent);
      });

      // 5. Update pager dots, step label & scroll hint
      dotBtns.forEach((dot, i) => {
        const active = i === clamped;
        dot.style.width = active ? '22px' : '8px';
        dot.style.backgroundColor = active ? '#3A1D0C' : '#E2C98A';
      });

      if (phoneStepLabel) {
        phoneStepLabel.textContent = `0${clamped + 1} / 0${totalSteps}`;
      }

      if (scrollHintEl) {
        const span = scrollHintEl.querySelector('span:first-child');
        if (span) {
          span.textContent = clamped === totalSteps - 1
            ? 'All 6 previewed — keep scrolling'
            : 'Scroll down to advance';
        }
      }

      // 6. Subtle tactile pulse on the stationary phone when screen transitions
      if (changed && animatePulse && phoneEmulatorEl && !reducedMotion) {
        phoneEmulatorEl.style.transform = 'translateY(-3px) scale(1.012)';
        clearTimeout(pulseTimer);
        pulseTimer = setTimeout(() => {
          phoneEmulatorEl.style.transform = '';
        }, 240);
      }
    }

    // Rail pill click handlers (01..06)
    railBtns.forEach((btn) => {
      btn.addEventListener('click', () => {
        const idx = parseInt(btn.getAttribute('data-rail-idx') || '0', 10);
        jumpToFeature(idx);
      });
    });

    // Prev / Next buttons under the phone
    if (phonePrevBtn) {
      phonePrevBtn.addEventListener('click', () => {
        jumpToFeature((activeStepIdx - 1 + totalSteps) % totalSteps);
      });
    }
    if (phoneNextBtn) {
      phoneNextBtn.addEventListener('click', () => {
        jumpToFeature((activeStepIdx + 1) % totalSteps);
      });
    }

    // 60fps scroll-driven sync through the pinned 460vh runway
    let scrollTicking = false;
    function syncPinnedFeaturesOnScroll() {
      scrollTicking = false;
      if (!isDesktopPinned()) return;

      const rect = featuresRunway.getBoundingClientRect();
      const scrollable = featuresRunway.offsetHeight - featuresStickyStage.offsetHeight;
      const headerOffset = 72;
      const scrolled = headerOffset - rect.top;
      const progress = Math.max(0, Math.min(1, scrolled / scrollable));

      if (railFill) {
        const fillPct = Math.max(100 / totalSteps, progress * 100);
        railFill.style.width = `${fillPct.toFixed(1)}%`;
      }

      const nextIdx = progress >= 0.999 ? totalSteps - 1 : Math.floor(progress * totalSteps);
      if (nextIdx !== activeStepIdx) {
        setActiveFeature(nextIdx, true);
      }
    }

    window.addEventListener('scroll', () => {
      if (!scrollTicking) {
        scrollTicking = true;
        requestAnimationFrame(syncPinnedFeaturesOnScroll);
      }
    }, { passive: true });

    window.addEventListener('resize', () => {
      requestAnimationFrame(syncPinnedFeaturesOnScroll);
    }, { passive: true });

    setActiveFeature(0, false);
    syncPinnedFeaturesOnScroll();
  }

  /* =========================================================================
   * 7. PRC RES. NO. 2053(A) 8-DEGREE & 17-SPECIALIZATION PATHWAY EXPLORER
   * ========================================================================= */
  const pathways = [
    {
      code: 'BEEd',
      level: 'Elementary Level',
      weights: 'GenEd 40% • ProfEd 60%',
      title: 'Bachelor of Elementary Education',
      desc: 'Focused strictly on Elementary Generalist competencies with 40% General Education and 60% Professional Education—no secondary-only specialization clutter.',
      specs: ['Elementary Generalist (Shared Core)', 'Optional ECE / SNED Electives'],
      note: '✓ 300 GenEd + 400 ProfEd Shared Core items authored (in LPT validation)'
    },
    {
      code: 'BECEd',
      level: 'Elementary Level',
      weights: 'PRC Res. No. 2053(A) Dedicated Pathway',
      title: 'Bachelor of Early Childhood Education',
      desc: 'Dedicated Early Childhood Education track covering Froebel, Montessori, Reggio Emilia, RA 10157, RA 10410, 7-domain Philippine ECCD Checklist, and play-based pedagogy.',
      specs: ['Early Childhood Education'],
      note: '✓ 700 Shared Core + 50 dedicated BECEd items authored (in LPT validation)'
    },
    {
      code: 'BSNEd',
      level: 'Elementary Level',
      weights: 'PRC Res. No. 2053(A) Dedicated Pathway',
      title: 'Bachelor of Special Needs Education',
      desc: 'Dedicated inclusive & special needs specialization covering RA 11650, RA 11106 (FSL), IEP/FBA/BIP, VAKT literacy, TEACCH, AAC/PECS, and transition planning.',
      specs: ['Special Needs Education'],
      note: '✓ 700 Shared Core + 50 dedicated BSNEd items authored (in LPT validation)'
    },
    {
      code: 'BSEd',
      level: 'Secondary Level',
      weights: 'GenEd 20% • ProfEd 40% • Major 40%',
      title: 'Bachelor of Secondary Education',
      desc: 'Strictly isolates each BSEd major—including keeping Old-Curriculum MAPEH separate from BPEd and BCAEd—so every practice drill matches your exact PRC exam blueprint.',
      specs: ['English', 'Filipino', 'Mathematics', 'Biological Science', 'Physical Science', 'Social Studies', 'Values Education', 'MAPEH (Old Curriculum)'],
      note: '✓ 700 Shared Core + 400 BSEd Major items (8 × 50) authored (in LPT validation)'
    },
    {
      code: 'BPEd',
      level: 'Secondary Level',
      weights: 'GenEd 20% • ProfEd 40% • Major 40%',
      title: 'Bachelor of Physical Education',
      desc: 'Standalone Physical Education degree pathway isolated from old-curriculum MAPEH—covering Kinesiology, Exercise Physiology, Adapted PE, TGfU, Sport Education, and DepEd PFT.',
      specs: ['Physical Education (Standalone)'],
      note: '✓ 700 Shared Core + 50 dedicated BPEd items authored (in LPT validation)'
    },
    {
      code: 'BCAEd',
      level: 'Secondary Level',
      weights: 'GenEd 20% • ProfEd 40% • Major 40%',
      title: 'Bachelor of Culture and Arts Education',
      desc: 'Standalone Culture & Arts pathway isolated from MAPEH—covering RA 10066, RA 11961 Cultural Mapping, Ethnomusicology, Philippine Theater/Dance, Arts Integration & RA 11904.',
      specs: ['Culture and Arts Education (Standalone)'],
      note: '✓ 700 Shared Core + 50 dedicated BCAEd items authored (in LPT validation)'
    },
    {
      code: 'BTLEd',
      level: 'Secondary Level',
      weights: 'GenEd 20% • ProfEd 40% • Major 40%',
      title: 'Bachelor of Technology and Livelihood Education',
      desc: 'Strictly separates all four BTLEd areas of specialization—never mixing Agriculture, Home Economics, ICT, or Industrial Arts items together.',
      specs: ['Agriculture & Fishery Arts', 'Home Economics', 'Information & Communication Tech', 'Industrial Arts'],
      note: '✓ 700 Shared Core + 160 BTLEd items (4 × 40) authored (in LPT validation)'
    },
    {
      code: 'BTVTEd',
      level: 'Secondary Level',
      weights: 'GenEd 20% • ProfEd 40% • Major 40%',
      title: 'Bachelor of Technical-Vocational Teacher Education',
      desc: 'Dedicated TVET trainer pathway aligned with TESDA TM I, RA 7796, RA 10968 (PQF), RA 12063 (EBET), Competency-Based Training (CBT), VACS Assessment, and RA 11058 OSH.',
      specs: ['TVTEd (Standalone)'],
      note: '✓ 700 Shared Core + 40 dedicated BTVTEd items authored (in LPT validation)'
    }
  ];

  const chipsWrap = document.getElementById('pathway-chips');
  const pwCode = document.getElementById('pw-code');
  const pwLevel = document.getElementById('pw-level');
  const pwWeights = document.getElementById('pw-weights');
  const pwTitle = document.getElementById('pw-title');
  const pwDesc = document.getElementById('pw-desc');
  const pwSpecs = document.getElementById('pw-specs');
  const pwBankNote = document.getElementById('pw-bank-note');

  let activePathwayCode = 'BSEd';

  function renderPathwaySection() {
    if (!chipsWrap) return;
    chipsWrap.innerHTML = '';
    pathways.forEach((p) => {
      const isActive = p.code === activePathwayCode;
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.className = isActive
        ? 'pathway-chip px-4 py-2 rounded-full bg-secondary text-on-secondary border-2 border-secondary font-label text-label-md shadow-sm transition-colors'
        : 'pathway-chip px-4 py-2 rounded-full bg-surface-container-lowest text-secondary border border-outline-variant font-label text-label-md hover:border-secondary hover:bg-primary-container/60 transition-colors';
      btn.textContent = p.code;
      btn.addEventListener('click', () => {
        activePathwayCode = p.code;
        renderPathwaySection();
      });
      chipsWrap.appendChild(btn);
    });

    const cur = pathways.find((p) => p.code === activePathwayCode) || pathways[0];
    pwCode.textContent = cur.code;
    pwLevel.textContent = cur.level;
    pwWeights.textContent = cur.weights;
    pwTitle.textContent = cur.title;
    pwDesc.textContent = cur.desc;
    pwSpecs.innerHTML = cur.specs
      .map((s) => `<span class="px-2.5 py-1 rounded-full bg-primary-container text-on-primary-container font-label text-label-sm">${s}</span>`)
      .join('');
    pwBankNote.textContent = cur.note;
  }
  renderPathwaySection();

  /* =========================================================================
   * 8. DARK ESPRESSO INTERACTIVE FLASHCARD DECK (Filter + Shuffle)
   * ========================================================================= */
  const flashcardBank = [
    {
      cat: 'ProfEd',
      badge: 'ProfEd • Erikson',
      front: 'Which psychosocial crisis occurs during the preschool years (ages 3 to 5)?',
      answer: 'Initiative vs. Guilt.',
      rationale: 'Preschoolers assert purpose and leadership through imaginative play and social initiative.'
    },
    {
      cat: 'ProfEd',
      badge: 'ProfEd • Laws',
      front: 'Which Republic Act is the Philippine Teachers Professionalization Act of 1994?',
      answer: 'R.A. 7836.',
      rationale: 'It institutionalized the Licensure Examination for Teachers (LET) under the PRC.'
    },
    {
      cat: 'ProfEd',
      badge: 'ProfEd • Piaget',
      front: 'At what cognitive stage does a child master conservation and reversible thinking?',
      answer: 'Concrete Operational (ages 7–11).',
      rationale: 'Learners grasp logical operations tied to tangible objects and reversibility.'
    },
    {
      cat: 'ProfEd',
      badge: 'ProfEd • Field Study',
      front: 'Which DepEd School Form tracks learners’ daily attendance and tardiness?',
      answer: 'SF2 (Daily Attendance Report of Learners).',
      rationale: 'Class advisers use SF2 daily to monitor attendance and spot early dropout risk.'
    },
    {
      cat: 'GenEd',
      badge: 'GenEd • Rizal',
      front: 'Which two friends funded the printing of Noli Me Tángere (1887) and El Filibusterismo (1891)?',
      answer: 'Maximo Viola and Valentin Ventura.',
      rationale: 'Viola rescued Noli in Berlin; Ventura funded El Fili in Ghent.'
    },
    {
      cat: 'GenEd',
      badge: 'GenEd • Math',
      front: 'A review book priced at ₱1,000 has a 20% discount followed by an extra 10% off. What is the final price?',
      answer: '₱720 (28% effective discount).',
      rationale: 'Successive discounts multiply: ₱1,000 × 0.80 × 0.90 = ₱720 — not 30% off!'
    },
    {
      cat: 'GenEd',
      badge: 'GenEd • Science',
      front: 'Why does solid ice float on liquid water, protecting aquatic life in winter lakes?',
      answer: 'Ice forms an open hydrogen-bonded crystal lattice.',
      rationale: 'This open lattice makes ice less dense (~0.92 g/cm³) than liquid water (1.0 g/cm³).'
    },
    {
      cat: 'GenEd',
      badge: 'GenEd • Filipino',
      front: 'Paano nagkakaiba sa sukat ng pantig ang Awit (Florante at Laura) at Korido (Ibong Adarna)?',
      answer: '12 pantig ang Awit; 8 pantig ang Korido.',
      rationale: 'Mabagal (andante) ang himig ng Awit, samantalang mabilis (allegro) ang Korido.'
    },
    {
      cat: 'Major',
      badge: 'Major • BSNEd',
      front: 'Which 2022 Philippine law mandates Zero Reject and Inclusive Learning Resource Centers (ILRCs)?',
      answer: 'R.A. 11650 (Inclusive Education Act).',
      rationale: 'Guarantees admission, Child Find, IEPs, and ILRCs for learners with disabilities.'
    },
    {
      cat: 'Major',
      badge: 'Major • BPEd',
      front: 'Which metabolic energy system predominantly powers a maximal 5-second 40-meter sprint?',
      answer: 'ATP-PC (Phosphagen) anaerobic alactic system.',
      rationale: 'Supplies instant peak power for explosive efforts lasting roughly 1–10 seconds.'
    },
    {
      cat: 'Major',
      badge: 'Major • BTVTEd',
      front: 'What four Rules of Evidence (VACS) must TESDA Competency Assessors verify?',
      answer: 'Valid, Authentic, Current, and Sufficient.',
      rationale: 'VACS ensures every National Certificate reflects genuine, up-to-date workplace mastery.'
    },
    {
      cat: 'Major',
      badge: 'Major • BCAEd',
      front: 'Under R.A. 10066, structures and artworks at least how many years old are presumed Important Cultural Property?',
      answer: '50 years old.',
      rationale: 'R.A. 10066 safeguards Philippine heritage structures and artifacts ≥ 50 years old.'
    }
  ];

  let activeDeckFilter = 'all';
  let deckOffset = 0;
  const flashcardGrid = document.getElementById('flashcard-grid');
  const shuffleDeckBtn = document.getElementById('shuffle-deck-btn');
  const deckFilterBtns = document.querySelectorAll('.deck-filter-btn');

  function renderFlashcards() {
    if (!flashcardGrid) return;
    const pool = activeDeckFilter === 'all'
      ? flashcardBank
      : flashcardBank.filter((c) => c.cat === activeDeckFilter);

    const visibleCards = [];
    for (let i = 0; i < Math.min(3, pool.length); i++) {
      visibleCards.push(pool[(deckOffset + i) % pool.length]);
    }

    flashcardGrid.innerHTML = '';
    visibleCards.forEach((cardData) => {
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.className =
        'flashcard text-left h-full bg-surface-container-lowest text-on-surface rounded-xl p-gutter-xl flex flex-col justify-between gap-gutter-lg transition-colors duration-state-change shadow-[0_6px_18px_rgba(0,0,0,0.14)]';
      btn.setAttribute('data-flipped', 'false');
      btn.innerHTML = `
        <div class="flex items-center justify-between gap-gutter-sm w-full">
          <span class="px-2.5 py-0.5 rounded-full bg-primary-container text-on-primary-container font-label text-label-sm">${cardData.badge}</span>
          <span class="material-symbols-outlined text-title-md text-on-surface-variant" aria-hidden="true">flip</span>
        </div>
        <p class="fc-front font-title text-title-md text-secondary text-pretty">${cardData.front}</p>
        <p class="fc-back hidden font-body text-body-md text-on-surface text-pretty">
          <strong class="font-title text-secondary">${cardData.answer}</strong> ${cardData.rationale}
        </p>
        <span class="fc-hint font-label text-label-sm text-on-surface-variant">Tap to reveal answer</span>
      `;
      btn.addEventListener('click', () => {
        const next = btn.getAttribute('data-flipped') !== 'true';
        btn.setAttribute('data-flipped', next ? 'true' : 'false');
        btn.querySelector('.fc-front').classList.toggle('hidden', next);
        btn.querySelector('.fc-back').classList.toggle('hidden', !next);
        btn.querySelector('.fc-hint').textContent = next ? 'Tap to see question' : 'Tap to reveal answer';
        btn.classList.toggle('bg-primary-container', next);
        btn.classList.toggle('bg-surface-container-lowest', !next);
      });
      flashcardGrid.appendChild(btn);
    });
  }

  deckFilterBtns.forEach((btn) => {
    btn.addEventListener('click', () => {
      activeDeckFilter = btn.getAttribute('data-deck-filter') || 'all';
      deckOffset = 0;
      deckFilterBtns.forEach((b) => {
        const active = b === btn;
        b.className = active
          ? 'deck-filter-btn px-3.5 py-1.5 rounded-full bg-primary text-on-primary font-label text-label-md transition-colors'
          : 'deck-filter-btn px-3.5 py-1.5 rounded-full bg-surface-container-lowest/15 text-on-secondary border border-on-secondary/25 font-label text-label-md hover:bg-surface-container-lowest/25 transition-colors';
      });
      renderFlashcards();
    });
  });

  if (shuffleDeckBtn) {
    shuffleDeckBtn.addEventListener('click', () => {
      deckOffset += 3;
      renderFlashcards();
    });
  }
  renderFlashcards();

  /* =========================================================================
   * 8B. LIVE PRC WEIGHTED RATING & 50% FLOOR RULE CALCULATOR
   * ========================================================================= */
  const calcModeBtns = document.querySelectorAll('.calc-mode-btn');
  const calcGenedInput = document.getElementById('calc-gened');
  const calcProfedInput = document.getElementById('calc-profed');
  const calcMajorInput = document.getElementById('calc-major');
  const calcMajorWrap = document.getElementById('calc-major-wrap');
  const calcGenedWeight = document.getElementById('calc-gened-weight');
  const calcProfedWeight = document.getElementById('calc-profed-weight');
  const calcScoreEl = document.getElementById('calc-score');
  const calcStatusPill = document.getElementById('calc-status-pill');
  const calcExplanation = document.getElementById('calc-explanation');

  let calcMode = 'secondary';

  function clampPct(val) {
    const n = parseFloat(val);
    if (Number.isNaN(n)) return 0;
    return Math.min(100, Math.max(0, n));
  }

  function updatePrcCalculator() {
    if (!calcGenedInput || !calcProfedInput || !calcScoreEl) return;
    const g = clampPct(calcGenedInput.value);
    const p = clampPct(calcProfedInput.value);
    const m = calcMajorInput ? clampPct(calcMajorInput.value) : 0;

    let weighted = 0;
    const belowFloor = [];

    if (calcMode === 'elementary') {
      weighted = g * 0.4 + p * 0.6;
      if (g < 50) belowFloor.push(`GenEd (${g}%)`);
      if (p < 50) belowFloor.push(`ProfEd (${p}%)`);
    } else {
      weighted = g * 0.2 + p * 0.4 + m * 0.4;
      if (g < 50) belowFloor.push(`GenEd (${g}%)`);
      if (p < 50) belowFloor.push(`ProfEd (${p}%)`);
      if (m < 50) belowFloor.push(`Major (${m}%)`);
    }

    calcScoreEl.textContent = `${weighted.toFixed(1)}%`;

    if (weighted >= 75 && belowFloor.length === 0) {
      calcStatusPill.className = 'px-2.5 py-0.5 rounded-full bg-success-container text-on-success-container font-label text-label-sm';
      calcStatusPill.textContent = 'Passed (≥ 75% & Floor OK)';
      calcExplanation.textContent = 'All subjects are at or above the 50% PRC Floor Rule and your weighted average meets the 75% benchmark.';
    } else if (weighted >= 75 && belowFloor.length > 0) {
      calcStatusPill.className = 'px-2.5 py-0.5 rounded-full bg-primary-container text-on-primary-container font-label text-label-sm';
      calcStatusPill.textContent = '50% Floor Rule Alert';
      calcExplanation.textContent = `Your weighted average is ≥ 75%, but ${belowFloor.join(', ')} is below the 50% PRC subject floor. Bloom LPT flags this automatically so you can drill that area!`;
    } else {
      calcStatusPill.className = 'px-2.5 py-0.5 rounded-full bg-error-container text-on-error-container font-label text-label-sm';
      calcStatusPill.textContent = 'Needs Review (< 75%)';
      const floorNote = belowFloor.length > 0 ? ` Also lift ${belowFloor.join(', ')} above the 50% floor.` : '';
      calcExplanation.textContent = `You need ${(75 - weighted).toFixed(1)}% more weighted rating to reach the 75% PRC passing benchmark.${floorNote}`;
    }
  }

  calcModeBtns.forEach((btn) => {
    btn.addEventListener('click', () => {
      calcMode = btn.getAttribute('data-calc-mode') || 'secondary';
      calcModeBtns.forEach((b) => {
        const active = b === btn;
        b.className = active
          ? 'calc-mode-btn px-3 py-1 rounded-full bg-primary text-on-primary border border-secondary font-label text-label-sm'
          : 'calc-mode-btn px-3 py-1 rounded-full text-secondary font-label text-label-sm hover:bg-primary-container/60';
      });
      const isElem = calcMode === 'elementary';
      if (calcMajorWrap) calcMajorWrap.classList.toggle('hidden', isElem);
      if (calcGenedWeight) calcGenedWeight.textContent = isElem ? '40%' : '20%';
      if (calcProfedWeight) calcProfedWeight.textContent = isElem ? '60%' : '40%';
      updatePrcCalculator();
    });
  });

  [calcGenedInput, calcProfedInput, calcMajorInput].forEach((input) => {
    if (input) input.addEventListener('input', updatePrcCalculator);
  });
  updatePrcCalculator();

  /* =========================================================================
   * 8C. INTERACTIVE FAQ ACCORDION (Real LET 2026-2027 & App Questions)
   * ========================================================================= */
  const faqItems = [
    {
      q: 'Are the 1,500 questions actual leaked PRC LET exam items?',
      a: 'No. Every single question in Daisies & Drills: Bloom LPT is 100% original and written from public-domain Philippine Education Laws, DepEd MATATAG, PPST, and PRC Res. No. 2053(A) blueprints. All 1,500 authored items go through licensed LPT expert validation in our Admin Portal before publishing.'
    },
    {
      q: 'How does Bloom LPT support PRC Resolution No. 2053(A), s. 2025?',
      a: 'We strictly isolate all 8 Philippine Teacher Education degrees (BEEd, BECEd, BSNEd, BSEd, BPEd, BCAEd, BTLEd, BTVTEd) and 17 specialization pathways—so BPEd and BCAEd are never mixed with old-curriculum MAPEH, and BTLEd majors stay cleanly separated.'
    },
    {
      q: 'Can I review offline without mobile data or Wi-Fi?',
      a: 'Yes! Bloom LPT is built offline-first. Cached questions, your in-progress quiz drafts, streaks, and mistake history work offline and sync automatically with Supabase as soon as your connection returns (with automatic 15-second reconnect checks).'
    },
    {
      q: 'What happens if I close the app or get a call in the middle of a mock exam?',
      a: 'Nothing is lost. Every tap and timer update auto-saves to an InProgressQuizDraft locally. When you reopen Bloom LPT, a clean resume dialog lets you tap Continue, Later, or Discard right where you left off.'
    },
    {
      q: 'How does the PRC Weighted Rating & 50% Floor Rule work in the app?',
      a: 'Instead of a flat raw score, Bloom LPT grades BEEd at 40% GenEd / 60% ProfEd and Secondary degrees at 20% GenEd / 40% ProfEd / 40% Major, while flagging any subject below 50%. You can review full explanations and retake quizzes anytime—with First, Latest, and Best attempt scores tracked separately.'
    },
    {
      q: 'Why does Bloom LPT allow only one active device login at a time?',
      a: 'Our Single Active Device session guard protects your account and prevents conflicting offline quiz drafts or streak overwrites across multiple phones. Logging in on a new device safely signs out the previous one.'
    },
    {
      q: 'Is Daisies & Drills: Bloom LPT safe and free of viruses? Why does Android show an "Unknown App" notice on beta APKs?',
      a: 'Yes — Bloom LPT is 100% clean, with zero ad trackers, zero spyware, and only minimal permissions (internet for syncing and optional 7 PM study reminders; never contacts, SMS, location, or microphone). Your password is never stored in plain text, all traffic is HTTPS-encrypted, and your data is protected by Postgres Row-Level Security in line with the Philippine Data Privacy Act (RA 10173). Android shows an "Unknown App" prompt for any APK installed outside Google Play during beta testing; once published on Google Play, that prompt disappears.'
    },
    {
      q: 'How can I install Daisies & Drills: Bloom LPT right now?',
      a: 'We are currently in Android APK & iOS IPA Beta while our 1,500-item question bank completes LPT expert review. Tap "Download App" in the header for the latest Android APK and iOS IPA Sideloadly guide, or leave your email for Play Store & App Store launch alerts.'
    }
  ];

  const faqListEl = document.getElementById('faq-list');
  if (faqListEl) {
    faqListEl.innerHTML = '';
    faqItems.forEach((item, index) => {
      const card = document.createElement('div');
      card.className = 'reveal bg-surface-container-lowest border border-outline-variant rounded-xl overflow-hidden transition-colors';
      card.setAttribute('data-delay', String(Math.min(index * 55, 280)));

      const isFirst = index === 0;
      card.innerHTML = `
        <button type="button" class="faq-btn w-full text-left px-5 py-4 flex items-center justify-between gap-4 hover:bg-primary-container/30 transition-colors" aria-expanded="${isFirst ? 'true' : 'false'}">
          <span class="font-title text-title-md text-secondary text-pretty">${item.q}</span>
          <span class="faq-chevron material-symbols-outlined text-title-lg text-secondary shrink-0 transition-transform duration-200" style="transform: rotate(${isFirst ? '180deg' : '0deg'});" aria-hidden="true">expand_more</span>
        </button>
        <div class="faq-panel px-5 pb-4 ${isFirst ? '' : 'hidden'}">
          <p class="font-body text-body-md text-on-surface-variant text-pretty pt-1 border-t border-outline-variant/60">${item.a}</p>
        </div>
      `;

      const btn = card.querySelector('.faq-btn');
      const panel = card.querySelector('.faq-panel');
      const chevron = card.querySelector('.faq-chevron');

      btn.addEventListener('click', () => {
        const willOpen = panel.classList.contains('hidden');
        panel.classList.toggle('hidden', !willOpen);
        btn.setAttribute('aria-expanded', willOpen ? 'true' : 'false');
        chevron.style.transform = `rotate(${willOpen ? '180deg' : '0deg'})`;
        card.classList.toggle('border-secondary', willOpen);
        card.classList.toggle('border-outline-variant', !willOpen);
      });

      if (isFirst) {
        card.classList.remove('border-outline-variant');
        card.classList.add('border-secondary');
      }

      faqListEl.appendChild(card);
    });
  }

  /* =========================================================================
   * 9. FUNCTIONAL DOWNLOAD & BETA ACCESS MODAL
   * ========================================================================= */
  const dlModal = document.getElementById('download-modal');
  const closeDlModalBtn = document.getElementById('close-download-modal');
  const dlTabs = document.querySelectorAll('.dl-tab-btn');
  const dlPanels = document.querySelectorAll('[data-dl-panel]');
  const notifyForm = document.getElementById('notify-form');
  const notifyEmail = document.getElementById('notify-email');
  const notifyDegree = document.getElementById('notify-degree');
  const notifyStatus = document.getElementById('notify-status');

  function openDownloadModal() {
    if (!dlModal) return;
    dlModal.classList.remove('hidden');
    document.body.style.overflow = 'hidden';
  }

  function closeDownloadModal() {
    if (!dlModal) return;
    dlModal.classList.add('hidden');
    document.body.style.overflow = '';
  }

  document.querySelectorAll('[data-download-trigger]').forEach((btn) => {
    btn.addEventListener('click', openDownloadModal);
  });

  if (closeDlModalBtn) {
    closeDlModalBtn.addEventListener('click', closeDownloadModal);
  }

  if (dlModal) {
    dlModal.addEventListener('click', (e) => {
      if (e.target === dlModal) closeDownloadModal();
    });
  }

  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && dlModal && !dlModal.classList.contains('hidden')) {
      closeDownloadModal();
    }
  });

  dlTabs.forEach((tab) => {
    tab.addEventListener('click', () => {
      const target = tab.getAttribute('data-dl-tab');
      dlTabs.forEach((t) => {
        const active = t === tab;
        t.className = active
          ? 'dl-tab-btn py-2 rounded-full bg-primary text-on-primary border border-secondary font-label text-label-md transition-colors'
          : 'dl-tab-btn py-2 rounded-full text-secondary font-label text-label-md hover:bg-primary-container/60 transition-colors';
      });
      dlPanels.forEach((panel) => {
        panel.classList.toggle('hidden', panel.getAttribute('data-dl-panel') !== target);
      });
    });
  });

  if (notifyForm && notifyEmail && notifyStatus) {
    notifyForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const email = notifyEmail.value.trim();
      const degree = notifyDegree ? notifyDegree.value : 'BSEd';
      if (!email || !email.includes('@')) return;
      try {
        localStorage.setItem('bloom_lpt_early_access', JSON.stringify({ email, degree, savedAt: new Date().toISOString() }));
      } catch (_) {
        // Ignore storage restrictions in private mode
      }
      notifyStatus.textContent = `Saved! We've noted ${email} (${degree}) for the Play Store & App Store launch.`;
      notifyStatus.classList.remove('hidden');
      notifyEmail.value = '';
    });
  }

  /* =========================================================================
   * 10. SMOOTH SCROLL-REVEAL TRANSITIONS & TOP READING PROGRESS BAR
   * ========================================================================= */
  const revealEls = Array.from(document.querySelectorAll('.reveal'));
  if (revealEls.length) {
    if (reducedMotion || !('IntersectionObserver' in window)) {
      revealEls.forEach((el) => el.classList.add('is-revealed'));
    } else {
      const revealObserver = new IntersectionObserver(
        (entries, obs) => {
          entries.forEach((entry) => {
            if (!entry.isIntersecting) return;
            const el = entry.target;
            const delay = parseInt(el.getAttribute('data-delay') || '0', 10);
            if (delay > 0) {
              el.style.transitionDelay = `${delay}ms`;
            }
            el.classList.add('is-revealed');
            obs.unobserve(el);
          });
        },
        { threshold: 0.08, rootMargin: '0px 0px -30px 0px' }
      );
      revealEls.forEach((el) => revealObserver.observe(el));
    }
  }

  const scrollProgress = document.getElementById('scroll-progress');
  if (scrollProgress) {
    function updateScrollProgress() {
      const doc = document.documentElement;
      const maxScroll = doc.scrollHeight - window.innerHeight;
      const pct = maxScroll > 0 ? Math.min(100, Math.max(0, (window.scrollY / maxScroll) * 100)) : 0;
      scrollProgress.style.width = `${pct.toFixed(1)}%`;
    }
    window.addEventListener('scroll', updateScrollProgress, { passive: true });
    window.addEventListener('resize', updateScrollProgress, { passive: true });
    updateScrollProgress();
  }

  /* =========================================================================
   * 11. MINI DAISY BACK-TO-TOP BUTTON (Lower Right)
   * ========================================================================= */
  const backToTopBtn = document.getElementById('back-to-top-btn');
  if (backToTopBtn) {
    function syncBackToTop() {
      backToTopBtn.classList.toggle('is-visible', window.scrollY > 320);
    }
    backToTopBtn.addEventListener('click', (e) => {
      spawnPetalBurst(e.clientX, e.clientY, 6);
      window.scrollTo({ top: 0, behavior: reducedMotion ? 'auto' : 'smooth' });
    });
    window.addEventListener('scroll', syncBackToTop, { passive: true });
    syncBackToTop();
  }
})();
