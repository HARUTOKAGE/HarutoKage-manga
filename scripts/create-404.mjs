import { copyFile } from 'node:fs/promises';

// GitHub Pages serves 404.html for unknown paths. Reusing the SPA entry lets
// BrowserRouter render direct links such as /manga and /admin after refresh.
await copyFile(new URL('../dist/index.html', import.meta.url), new URL('../dist/404.html', import.meta.url));
