// Shared helpers for Templater templates. Call as tp.user.note.<fn>(tp, ...).

const clean = s => String(s)
  .replace(/[\\/:*?"<>|]/g, "-")
  .replace(/-+/g, "-")
  .replace(/^[-_.\s]+|[-_.\s]+$/g, "");

const tagify = s => s
  .toLowerCase()
  .trim()
  .replace(/\s+/g, "-")
  .replace(/[^a-z0-9_-]/g, "");

// Current title, or a prompt for one if the note is still "Untitled".
async function name(tp, label) {
  const isUntitled = /^Untitled(?: \d+)?$/i.test(tp.file.title);
  return isUntitled ? await tp.system.prompt(label, "", true) : tp.file.title;
}

// Cleans the title, renames the file to match and returns it.
async function title(tp, raw) {
  const result = clean(raw);
  if (result !== tp.file.title) await tp.file.rename(result);
  return result;
}

// YAML value for `tags:`: one tag per folder in the note's path.
function tags(tp) {
  const list = [...new Set(
    (tp.file.folder(true) || "").split("/").map(tagify).filter(Boolean)
  )];
  return list.length ? "\n" + list.map(t => `  - ${t}`).join("\n") : "[]";
}

// Asks how to choose the project: folder name, typed name or a file in the folder.
async function project(tp) {
  const folder = tp.file.folder(false);
  const source = folder
    ? await tp.system.suggester(
        [`Use folder name — ${folder}`, "Enter a project name", "Pick a file from this folder"],
        ["folder", "manual", "file"],
        true,
        "How should the project be selected?"
      )
    : "manual";

  if (source === "folder") return folder;

  if (source === "file") {
    const files = tp.app.vault
      .getMarkdownFiles()
      .filter(f =>
        f.parent?.path === tp.file.folder(true) &&
        f.path !== tp.config.target_file?.path &&
        f.path !== tp.config.template_file?.path
      )
      .sort((a, b) => a.basename.localeCompare(b.basename));

    if (files.length) {
      const file = await tp.system.suggester(f => f.basename, files, true, "Select the project file");
      return file.basename;
    }
    new tp.obsidian.Notice("No other Markdown files were found in this folder.");
  }

  return await tp.system.prompt("Project name", "", true);
}

module.exports = { name, title, tags, project };
