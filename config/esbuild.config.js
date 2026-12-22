const path = require('path');
const fs = require('fs');
const { frontendDirectories } = require("./frontend.directories");

const sourceDir = path.join(process.cwd(), "app/javascript");

// Same-named files under javascript/ of a frontend directory override the
// repository's app/javascript files (like views under views/), including the
// application.js entry point. Files that are not customized keep coming from
// the repository, also when imported from a customized file.
const roots = [...frontendDirectories("javascript"), sourceDir];

function existingFile(base) {
  for (const candidate of [base, `${base}.js`, path.join(base, "index.js")]) {
    if (fs.existsSync(candidate) && fs.statSync(candidate).isFile()) {
      return candidate;
    }
  }
  return null;
}

function firstFile(relative) {
  for (const root of roots) {
    const file = existingFile(path.join(root, relative));
    if (file) {
      return file;
    }
  }
  return null;
}

function isInside(directory, file) {
  const relative = path.relative(directory, file);
  return relative.split(path.sep)[0] !== ".." && !path.isAbsolute(relative);
}

const customizationPlugin = {
  name: "frontend-directories",
  setup(build) {
    build.onResolve({ filter: /^\.\.?\// }, (args) => {
      const root = roots.find((directory) => isInside(directory, args.resolveDir)) || sourceDir;
      const imported = path.resolve(args.resolveDir, args.path);
      if (!isInside(root, imported)) {
        return undefined;
      }
      const resolved = firstFile(path.relative(root, imported));
      return resolved ? { path: resolved } : undefined;
    });
  },
};

async function result() {
  const options = {
    entryPoints: [firstFile("application")],
    bundle: true,
    outdir: path.join(process.cwd(), "app/assets/builds"),
    absWorkingDir: sourceDir,
    nodePaths: [path.join(process.cwd(), "node_modules")],
    plugins: roots.length > 1 ? [customizationPlugin] : [],
    loader: {
      '.eot': 'dataurl',
      '.gif': 'dataurl',
      '.jpg': 'dataurl',
      '.jpeg': 'dataurl',
      '.png': 'dataurl',
      '.svg': 'dataurl',
      '.ttf': 'dataurl',
      '.webp': 'dataurl',
      '.webm': 'dataurl',
      '.woff': 'dataurl',
      '.woff2': 'dataurl',
    }
  }
  try {
    if (process.argv.slice(2).includes('--watch')) {
      let ctx = await require("esbuild").context(options)
      await ctx.watch();
    } else {
      await require("esbuild").build(options);
    }
  } catch(error) { console.log(error); }
}

result();
