import { readFileSync, readdirSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { defineConfig } from 'vitepress'

// Fail fast when a page includes a README region that no longer exists:
// VitePress 1.x would silently include the whole README instead.
function checkReadmeRegions() {
  const docs = resolve(__dirname, '..')
  const readme = readFileSync(resolve(docs, '../README.md'), 'utf8')
  const missing: string[] = []
  for (const file of readdirSync(docs, { recursive: true }) as string[]) {
    if (!file.endsWith('.md') || file.includes('node_modules')) continue
    const page = readFileSync(join(docs, file), 'utf8')
    for (const [, name] of page.matchAll(/<!--@include: [./]*README\.md#([\w-]+)-->/g)) {
      if (!readme.includes(`<!-- #region ${name} -->`) || !readme.includes(`<!-- #endregion ${name} -->`))
        missing.push(`${file}: README.md has no region "${name}"`)
    }
  }
  if (missing.length) throw new Error(`Missing README regions:\n  ${missing.join('\n  ')}`)
}
checkReadmeRegions()

const repo = 'https://github.com/jeffreytse/zsh-vi-mode'
const hostname = 'https://zsh-vi-mode.jeffreytse.net'

// The plugin's version, read from its source so it never needs updating here.
const version = (() => {
  const source = readFileSync(resolve(__dirname, '../../zsh-vi-mode.zsh'), 'utf8')
  const match = source.match(/^typeset -gr ZVM_VERSION='([^']+)'/m)
  if (!match) throw new Error('ZVM_VERSION not found in zsh-vi-mode.zsh')
  return match[1]
})()

// Most pages include sections of README.md (between `<!-- #region name -->`
// markers), so the README stays the single source of truth. Its links point
// at README anchors and repo files; map them to the site pages and GitHub.
const readmeLinks: Record<string, string> = {
  '#-comparison': '/guide/why-zvm#comparison',
  '#custom-escape-key': '/how-to/custom-escape-key',
  '#man-page': '/how-to/man-page',
  '#readkey-engine': '/reference/configuration#readkey-engine',
  '#lazy-keybindings': '/reference/configuration#lazy-keybindings',
  '#configuration-function': '/reference/configuration',
  'CONTRIBUTING.md': '/contributing',
  'CODE_OF_CONDUCT.md': `${repo}/blob/master/CODE_OF_CONDUCT.md`,
  'SECURITY.md': `${repo}/blob/master/SECURITY.md`,
  'tests/README.md': `${repo}/blob/master/tests/README.md`,
}

export default defineConfig({
  lang: 'en-US',
  title: 'Zsh Vi Mode',
  description: 'A better and friendly vi(vim) mode plugin for Zsh.',
  cleanUrls: true,
  lastUpdated: true,
  sitemap: { hostname },

  head: [
    ['link', { rel: 'icon', type: 'image/svg+xml', href: '/favicon.svg' }],
    ['link', { rel: 'apple-touch-icon', href: '/apple-touch-icon.png' }],
    ['meta', { name: 'theme-color', content: '#cf1717' }],
    ['meta', { property: 'og:type', content: 'website' }],
    ['meta', { property: 'og:site_name', content: 'Zsh Vi Mode' }],
    ['meta', { property: 'og:image', content: `${hostname}/og-image.png` }],
    ['meta', { property: 'og:image:width', content: '1200' }],
    ['meta', { property: 'og:image:height', content: '630' }],
    ['meta', { property: 'og:image:alt', content: "ZVM: edit your Zsh command line like it's Vim" }],
    ['meta', { name: 'twitter:card', content: 'summary_large_image' }],
  ],

  // Per-page link previews and canonical URL (the site-wide og:image and
  // twitter:card are in head above).
  transformHead({ pageData, title, description }) {
    const path = pageData.relativePath.replace(/(^|\/)index\.md$/, '$1').replace(/\.md$/, '')
    const url = `${hostname}/${path}`
    return [
      ['link', { rel: 'canonical', href: url }],
      ['meta', { property: 'og:url', content: url }],
      ['meta', { property: 'og:title', content: title }],
      ['meta', { property: 'og:description', content: description }],
    ]
  },

  markdown: {
    config(md) {
      md.core.ruler.after('inline', 'zvm-readme-links', (state) => {
        for (const token of state.tokens) {
          for (const child of token.children ?? []) {
            if (child.type !== 'link_open') continue
            const href = child.attrGet('href')
            if (href && href in readmeLinks) child.attrSet('href', readmeLinks[href])
          }
        }
      })
    },
  },

  themeConfig: {
    logo: { src: '/icon.svg', alt: 'ZVM' },
    siteTitle: 'Zsh Vi Mode',

    nav: [
      { text: 'Guide', link: '/guide/getting-started', activeMatch: '/guide/' },
      { text: 'How-to', link: '/how-to/custom-escape-key', activeMatch: '/how-to/' },
      { text: 'Reference', link: '/reference/keybindings', activeMatch: '/reference/' },
      { text: 'Extensions', link: '/extensions' },
      { text: 'Contributing', link: '/contributing' },
      {
        text: `v${version}`,
        items: [
          { text: 'Release notes', link: `${repo}/releases/tag/v${version}` },
          { text: 'All releases', link: `${repo}/releases` },
        ],
      },
    ],

    sidebar: [
      {
        text: 'Guide',
        items: [
          { text: 'Getting Started', link: '/guide/getting-started' },
          { text: 'Installation', link: '/guide/installation' },
          { text: 'Why ZVM?', link: '/guide/why-zvm' },
          { text: 'Extending zsh-vi-mode', link: '/guide/extending' },
          { text: 'Packs', link: '/guide/packs' },
          { text: 'Example Extensions', link: '/guide/example-extensions' },
          { text: 'Testing Your Extension', link: '/guide/testing-extensions' },
          { text: 'Extensions', link: '/extensions' },
        ],
      },
      {
        text: 'How-to',
        items: [
          { text: 'Change the escape key', link: '/how-to/custom-escape-key' },
          { text: 'Use the system clipboard', link: '/how-to/system-clipboard' },
          { text: 'Open URLs and files (gx)', link: '/how-to/open-under-cursor' },
          { text: 'Look up man pages (K)', link: '/how-to/man-page' },
          { text: 'Show a mode indicator', link: '/how-to/vi-mode-indicator' },
          { text: 'Customize the cursor', link: '/how-to/custom-cursor-style' },
          { text: 'Customize highlighting', link: '/how-to/highlight-behavior' },
          { text: 'Run commands after init', link: '/how-to/execute-extra-commands' },
          { text: 'Add widgets, keys and commands', link: '/how-to/custom-widgets' },
          { text: 'Use and write extensions', link: '/how-to/extensions' },
          { text: 'Troubleshooting', link: '/how-to/troubleshooting' },
        ],
      },
      {
        text: 'Reference',
        items: [
          { text: 'Keybindings', link: '/reference/keybindings' },
          { text: 'Surround', link: '/reference/surround' },
          { text: 'Increment and Decrement', link: '/reference/increment-decrement' },
          { text: 'Command Line (:)', link: '/reference/command-line' },
          { text: 'Configuration', link: '/reference/configuration' },
          { text: 'Public API', link: '/reference/api' },
        ],
      },
    ],

    socialLinks: [{ icon: 'github', link: repo }],

    editLink: {
      // Most pages only show README.md sections: send edits to their source.
      // This function runs in the browser, so it can't use outer variables.
      pattern: ({ filePath }) => {
        const edit = 'https://github.com/jeffreytse/zsh-vi-mode/edit/master/'
        if (filePath === 'contributing.md') return edit + 'CONTRIBUTING.md'
        if (filePath === 'index.md' || filePath === 'guide/getting-started.md' ||
          filePath === 'how-to/troubleshooting.md')
          return edit + 'docs/' + filePath
        return edit + 'README.md'
      },
      text: 'Edit this page on GitHub',
    },

    search: { provider: 'local' },
    outline: [2, 3],

    footer: {
      message: `©2020 Project <a href="${repo}">Zsh Vi Mode</a>. Released under the <a href="${repo}/blob/master/LICENSE">MIT License</a>.`,
      copyright: `Built with ❤︎ by <a href="https://github.com/jeffreytse">jeffreytse</a> and <a href="${repo}/graphs/contributors">contributors</a>`,
    },
  },
})
