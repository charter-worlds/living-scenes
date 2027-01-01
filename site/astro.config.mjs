// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';
import tailwindcss from '@tailwindcss/vite';

// https://astro.build/config
export default defineConfig({
  site: 'https://charter-worlds.github.io',
  base: '/living-scenes',
  integrations: [
    starlight({
      title: 'Living Scenes',
      logo: { src: './src/assets/logo.png', replacesTitle: false },
      description: 'Direct wind, props and sound cues in Godot with repeatable, seekable motion and three playable scenes.',
      favicon: '/favicon.svg',
      disable404Route: true,
      components: {
        Search: './src/components/Search.astro',
        MarkdownContent: './src/components/MarkdownContent.astro',
      },
      social: [
        { icon: 'github', label: 'GitHub', href: 'https://github.com/charter-worlds/living-scenes' },
      ],
      sidebar: [
        {
          label: 'Handbook',
          items: [{ autogenerate: { directory: 'handbook' } }],
        },
      ],
      customCss: ['./src/styles/starlight-custom.css'],
    }),
  ],
  vite: {
    plugins: [tailwindcss()],
  },
});
