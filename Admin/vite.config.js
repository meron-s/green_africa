import { defineConfig, loadEnv } from 'vite';
import react from '@vitejs/plugin-react';

// https://vitejs.dev/config/
export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '');
  return {
    plugins: [
      react({
        // Enable JSX parsing in .js files
        include: /\.(jsx|js)$/,
      }),
    ],
    server: {
      port: 3000,
      open: false,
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
      'process.env': {
        REACT_APP_API_URL: env.REACT_APP_API_URL || env.VITE_REACT_APP_API_URL || 'http://localhost:4000/api/',
        ...env,
      },
    },
  };
});
