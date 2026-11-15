import { defineConfig, loadEnv } from 'vite';
import react from '@vitejs/plugin-react';

// https://vitejs.dev/config/
export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '');
  return {
    plugins: [
      react({
        // Only run JSX Babel transform on src files (prevents processing node_modules)
        include: /src\/.*\.[jt]sx?$/,
      }),
    ],
    server: {
      port: 3000,
      open: false,
    },
    build: {
      outDir: 'dist',
      chunkSizeWarningLimit: 2000,
    },
    esbuild: {
      loader: 'jsx',
      include: /src\/.*\.jsx?$/,
      exclude: [],
    },
    optimizeDeps: {
      esbuildOptions: {
        loader: {
          '.js': 'jsx',
        },
      },
    },
    define: {
      'process.env.REACT_APP_API_URL': JSON.stringify(env.REACT_APP_API_URL || env.VITE_REACT_APP_API_URL || 'http://localhost:4000/api/'),
      'process.env.REACT_APP_MARKETPLACE_URL': JSON.stringify(env.REACT_APP_MARKETPLACE_URL || env.VITE_MARKETPLACE_URL || 'https://green-africa-farm.vercel.app'),
      'process.env.NODE_ENV': JSON.stringify(mode),
    },
  };
});
