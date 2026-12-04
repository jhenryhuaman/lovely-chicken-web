import { writeFileSync } from 'node:fs';

const apiUrl = (process.env.API_URL || 'https://lovely-chicken-backend.onrender.com/api').replace(/\/+$/, '');
const content = `export const environment = {\n  production: true,\n  apiUrl: '${apiUrl}'\n};\n`;

writeFileSync(new URL('../src/environments/environment.prod.ts', import.meta.url), content, 'utf8');
console.log(`Configured environment.prod.ts with apiUrl=${apiUrl}`);
