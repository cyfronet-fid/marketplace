const path = require("path");
const fs = require("fs");

// The directories that customize the frontend of the repository, the highest
// priority first: the directory of the node (CUSTOMIZATION_PATH), then the
// frontend of the variant (customization/<variant>). Rails uses the same order
// and the same rules (lib/frontend/directories.rb, docs/customization.md).
function isDirectory(directory) {
  return fs.existsSync(directory) && fs.statSync(directory).isDirectory();
}

// The variants that accept a directory of a node: the list
// customizable_by_nodes of config/variants.yml. Rails reads the same list. The
// repository has no YAML parser for Node, thus this function reads only the
// items of this list.
function variantsCustomizableByNodes() {
  const lines = fs.readFileSync(path.join(process.cwd(), "config/variants.yml"), "utf8").split("\n");
  const start = lines.findIndex((line) => /^\s*customizable_by_nodes:\s*$/.test(line));
  if (start < 0) {
    throw new Error("config/variants.yml has no list customizable_by_nodes");
  }
  const variants = [];
  for (const line of lines.slice(start + 1)) {
    const item = line.match(/^\s*-\s*(\S+)\s*$/);
    if (!item) {
      break;
    }
    variants.push(item[1]);
  }
  return variants;
}

// The directory of the node, or null. CUSTOMIZATION_PATH can be the frontend
// of the variant itself: then the node has no directory.
function directoryOfNode(variant, variantDirectory) {
  const node = process.env.CUSTOMIZATION_PATH;
  if (!node) {
    return null;
  }
  if (!isDirectory(node)) {
    throw new Error(`CUSTOMIZATION_PATH is not a directory: ${node}`);
  }
  const directory = path.resolve(node);
  if (directory === variantDirectory) {
    return null;
  }
  if (!variantsCustomizableByNodes().includes(variant)) {
    throw new Error(`CUSTOMIZATION_PATH is not available for the variant ${variant}: ${directory}`);
  }
  return directory;
}

// The subdirectories with this name, for a lookup that takes the first match.
function frontendDirectories(name) {
  const variant = process.env.MARKETPLACE_VARIANT || "marketplace";
  const variantDirectory = path.join(process.cwd(), "customization", variant);
  const node = directoryOfNode(variant, variantDirectory);
  return [...(node ? [node] : []), variantDirectory].map((directory) => path.join(directory, name)).filter(isDirectory);
}

module.exports = { frontendDirectories };
