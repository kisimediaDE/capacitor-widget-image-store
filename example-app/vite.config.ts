import { defineConfig } from 'vite';

export default defineConfig({
  root: './src',
  build: {
    outDir: '../dist',
    target: ['chrome89', 'safari16'],
    emptyOutDir: true,
  },
});
