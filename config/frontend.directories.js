const path = require("path");
const fs = require("fs");

// The directories that customize the frontend of the repository, the highest
// priority first: the directory of the node (CUSTOMIZATION_PATH), then the
// frontend of the variant (customization/<variant>). Rails uses the same order
// (lib/frontend/directories.rb).
function isDirectory(directory) {
  return fs.existsSync(directory) && fs.statSync(directory).isDirectory();
}

// The subdirectories with this name, for a lookup that takes the first match.
function frontendDirectories(name) {
  const node = process.env.CUSTOMIZATION_PATH;
  const variant = process.env.MARKETPLACE_VARIANT || "marketplace";
  if (node && !isDirectory(node)) {
    throw new Error(`CUSTOMIZATION_PATH is not a directory: ${node}`);
  }
  const directories = [...(node ? [path.resolve(node)] : []), path.join(process.cwd(), "customization", variant)];
  return [...new Set(directories)].map((directory) => path.join(directory, name)).filter(isDirectory);
}

module.exports = { frontendDirectories };
