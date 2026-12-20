import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  server: {
    host: '127.0.0.1',
    port: 5173
  },
  build: {
    rollupOptions: {
      output: {
        manualChunks(id) {
          // Without this, Vite's dynamic-import helper lands in three-vendor and the main
          // bundle statically imports it, so every page would download Three.js.
          if (id.includes('vite/preload-helper') || id.includes('vite/modulepreload-polyfill')) {
            return 'react-vendor';
          }
          if (id.includes('node_modules/three') || id.includes('@react-three')) {
            return 'three-vendor';
          }
          // Map libraries only load on /peta. Checked before the React rule because
          // 'node_modules/react-leaflet' would otherwise match 'node_modules/react'.
          if (id.includes('node_modules/leaflet') || id.includes('react-leaflet')) {
            return 'leaflet-vendor';
          }
          if (id.includes('node_modules/react') || id.includes('react-router')) {
            return 'react-vendor';
          }
          return undefined;
        }
      }
    }
  }
});
