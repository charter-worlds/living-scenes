import type { SiteConfig } from '@mcptoolshop/site-theme'

export const config: SiteConfig = {
  title: 'Living Scenes',
  description: 'Direct wind, props and sound cues in Godot with repeatable, seekable motion and three playable scenes.',
  logoBadge: 'LS',
  brandName: 'Charter Worlds',
  repoUrl: 'https://github.com/charter-worlds/living-scenes',
  handbookUrl: 'handbook/',
  footerText: 'Charter Worlds · MIT code · CC BY 4.0 art',
  hero: {
    badge: 'Godot 4.7',
    headline: 'Living Scenes',
    headlineAccent: 'Last Post',
    description: 'Direct wind, props and sound cues in Godot with repeatable, seekable motion and three playable scenes.',
    primaryCta: { href: '#examples', label: 'See examples' },
    secondaryCta: { href: 'handbook/', label: 'Read the Handbook' },
    previews: [
      { label: 'Godot', code: 'godot --path godot res://last_post/main.tscn' }
    ],
  },
  sections: [],
}
