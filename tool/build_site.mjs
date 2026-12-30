// Assemble le site public dans build/site : les pages de site/ à la racine et
// l'app web (PWA pour iPhone) dans app/, avec sa copie hors ligne.
//
//   node tool/build_site.mjs            compile l'app puis assemble
//   node tool/build_site.mjs --no-app   réutilise build/web (textes seuls)
import { execSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

// Adresse GitHub Pages du dépôt Khouratoul-Ayni-presentation. À changer ici
// si le site passe sur son propre nom de domaine ('/app/').
const BASE_HREF = '/Khouratoul-Ayni-presentation/app/';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const web = path.join(root, 'build', 'web');
const out = path.join(root, 'build', 'site');
const app = path.join(out, 'app');

if (!process.argv.includes('--no-app')) {
  fs.rmSync(web, { recursive: true, force: true });
  execSync(
    `flutter build web --release --no-web-resources-cdn --no-wasm-dry-run --base-href ${BASE_HREF}`,
    { cwd: root, stdio: 'inherit' },
  );
}

// Fichiers compilés mais jamais chargés par l'app web.
const unused = [
  /^\.last_build_id$/,
  /^flutter_service_worker\.js$/,
  /^flutter\.js$/,
  /^canvaskit\/(?!canvaskit\.(js|wasm)$)/,
  /^assets\/assets\/audio\//,
  /^assets\/assets\/nafila_cards\/old/,
  /\.gitkeep$/,
];

const listFiles = (dir) =>
  fs
    .readdirSync(dir, { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile())
    .map((entry) =>
      path
        .relative(dir, path.join(entry.parentPath ?? entry.path, entry.name))
        .replaceAll('\\', '/'),
    )
    .sort();

fs.rmSync(out, { recursive: true, force: true });
fs.cpSync(path.join(root, 'site'), out, { recursive: true });
// Sans ce fichier, GitHub Pages passe le site dans Jekyll et ignore certains
// fichiers.
fs.writeFileSync(path.join(out, '.nojekyll'), '');

const files = listFiles(web).filter((f) => !unused.some((re) => re.test(f)));
for (const file of files) {
  fs.mkdirSync(path.dirname(path.join(app, file)), { recursive: true });
  fs.copyFileSync(path.join(web, file), path.join(app, file));
}

// La version change dès qu'un fichier change : les téléphones reçoivent alors
// la mise à jour, au lancement suivant.
const hash = createHash('sha256');
for (const file of files) hash.update(file).update(fs.readFileSync(path.join(app, file)));
const template = fs.readFileSync(path.join(root, 'tool', 'sw.template.js'), 'utf8');
// Les noms de fichiers Flutter sont déjà encodés dans les URL demandées.
const urls = files.filter((f) => f !== 'index.html').map((f) => encodeURI(f));
fs.writeFileSync(
  path.join(app, 'sw.js'),
  template
    .replace('__VERSION__', hash.digest('hex').slice(0, 12))
    .replace('__FILES__', JSON.stringify(['./', ...urls], null, 2)),
);

const size = files.reduce((sum, f) => sum + fs.statSync(path.join(app, f)).size, 0);
console.log(`build/site prêt : ${files.length} fichiers d'app, ${(size / 1e6).toFixed(1)} Mo.`);
