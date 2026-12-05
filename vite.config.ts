import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
const env = (globalThis as any).process?.env ?? {};
const repoName = env.GITHUB_REPOSITORY?.split('/').pop();
const userSite = repoName?.toLowerCase().endsWith('.github.io');
const base = env.GITHUB_ACTIONS === 'true' && repoName && !userSite ? `/${repoName}/` : '/';
export default defineConfig({ base, plugins: [react()], build: { rollupOptions: { output: { manualChunks: { 'react-vendor': ['react', 'react-dom', 'react-router-dom'], 'motion': ['framer-motion'], 'icons': ['lucide-react'], 'supabase': ['@supabase/supabase-js'] } } } } });
