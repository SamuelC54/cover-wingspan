import { defineConfig } from 'vite';

export default defineConfig({
  // Serve the STL files straight from the repo's models/ folder (no copies inside the viewer)
  publicDir: '../models',
  server: {
    port: 5190, // 5173 (Vite's default) is taken on this machine
    strictPort: false, // if 5190 is busy too, fall through to the next free port
    open: true,
  },
});
