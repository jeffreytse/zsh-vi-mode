<script setup lang="ts">
import { data } from './stars.data'

const stars =
  data.stars === null
    ? null
    : data.stars >= 1000
      ? `${(data.stars / 1000).toFixed(1).replace(/\.0$/, '')}k`
      : String(data.stars)

const packages = [
  { name: 'Homebrew', link: 'https://formulae.brew.sh/formula/zsh-vi-mode' },
  { name: 'AUR', link: 'https://aur.archlinux.org/packages/zsh-vi-mode' },
  { name: 'Nix', link: 'https://search.nixos.org/packages?query=zsh-vi-mode' },
  { name: 'Guix', link: 'https://repology.org/project/zsh-vi-mode/versions' },
]
</script>

<template>
  <section class="showcase">
    <!-- Made by docs/demo/render.py from docs/demo/demo.tape. -->
    <video
      class="demo"
      autoplay
      loop
      muted
      playsinline
      preload="metadata"
      poster="/media/demo-poster.jpg"
      width="1120"
      height="320"
      aria-label="Demo: fixing a typo with ciw and rewriting a quoted message with ci&quot;, changing three lines at once in visual block mode, changing and adding quotes with cs and ys, and substituting with :s"
    >
      <source src="/media/demo.webm" type="video/webm" />
      <source src="/media/demo.mp4" type="video/mp4" />
      <img src="/media/demo.gif" alt="Demo of zsh-vi-mode" width="1120" height="320" />
    </video>
    <p class="proof">
      <a v-if="stars" href="https://github.com/jeffreytse/zsh-vi-mode/stargazers">
        ★ {{ stars }} stars on GitHub
      </a>
      <span v-if="stars" class="sep" aria-hidden="true">·</span>
      <span>Packaged for</span>
      <span v-for="(p, i) in packages" :key="p.name"
        ><a :href="p.link">{{ p.name }}</a>{{ i < packages.length - 1 ? ',' : '' }}</span
      >
      <span class="sep" aria-hidden="true">·</span>
      <span>MIT licensed</span>
    </p>
  </section>
</template>

<style scoped>
.showcase {
  max-width: 1152px;
  margin: 0 auto;
  padding: 8px 24px 48px;
}
@media (min-width: 640px) {
  .showcase { padding: 8px 48px 56px; }
}
@media (min-width: 960px) {
  .showcase { padding: 8px 64px 64px; }
}
.demo {
  display: block;
  width: 100%;
  max-width: 960px;
  height: auto;
  margin: 0 auto;
  border-radius: 12px;
  box-shadow: var(--vp-shadow-3);
}
.proof {
  display: flex;
  flex-wrap: wrap;
  justify-content: center;
  gap: 4px 6px;
  margin-top: 20px;
  font-size: 15px;
  color: var(--vp-c-text-2);
}
.proof a {
  color: var(--vp-c-text-1);
  font-weight: 500;
  text-decoration: none;
}
.proof a:hover {
  color: var(--vp-c-brand-1);
}
.sep {
  margin: 0 4px;
}
</style>
