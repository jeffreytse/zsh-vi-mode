import { h } from 'vue'
import DefaultTheme from 'vitepress/theme'
import HomeShowcase from './HomeShowcase.vue'
import './style.css'

export default {
  extends: DefaultTheme,
  // Demo and proof line between the hero and the feature cards.
  Layout: () => h(DefaultTheme.Layout, null, { 'home-features-before': () => h(HomeShowcase) }),
}
