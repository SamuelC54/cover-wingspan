import { defineConfig } from 'vite';

export default defineConfig({
  // The STL files are imported from ../models in src/main.ts, so no public folder is needed
  publicDir: false,
  // Never inline a model into the JavaScript, however small
  build: { assetsInlineLimit: 0 },
  server: {
    port: 5190, // 5173 (Vite's default) is taken on this machine
    strictPort: false, // if 5190 is busy too, fall through to the next free port
    open: true,
    fs: { allow: ['..'] }, // let the dev server read ../models
  },
});
