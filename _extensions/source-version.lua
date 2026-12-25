-- Name the git version a PDF was built from, for its copyright page
-- (_copyright-page.tex), so no version string has to be edited by hand.
-- Defines \SourceVersion ("version 1.1.0", or "commit 1a2b3c4" between
-- releases), \SourceDate (month and year of that commit) and \SourceChangesURL
-- (a GitHub comparison from that version to the current text).

-- Printed without "https://" so the comparison link fits on one line of the
-- 7in page.
local REPO = "github.com/alecloudenback/ModernFinancialModeling"

local function git(args)
  local cmd = { "-C", quarto.project.directory or "." }
  for _, a in ipairs(args) do table.insert(cmd, a) end
  local ok, out = pcall(pandoc.pipe, "git", cmd, "")
  if ok then return (out:gsub("%s+$", "")) end
  return nil
end

function Meta(meta)
  if not quarto.doc.is_format("latex") then return nil end

  local commit = git({ "rev-parse", "--short", "HEAD" })
  if not commit then
    error("source-version.lua: could not read the git commit; build from a git checkout")
  end
  local tag = git({ "describe", "--tags", "--exact-match", "HEAD" })
  local dirty = (git({ "status", "--porcelain", "--untracked-files=no" }) or "") ~= ""
  local date = git({ "log", "-1", "--format=%cd", "--date=format:%B %Y" }) or ""

  local version, ref
  if tag and not dirty then
    version, ref = "version " .. tag:gsub("^v", ""), tag
  elseif dirty then
    version, ref = "commit " .. commit .. " plus uncommitted changes", commit
  else
    version, ref = "commit " .. commit, commit
  end

  -- \mbox keeps the link whole: it moves to its own line instead of breaking.
  local compare = REPO .. "/compare/" .. ref .. "...main"
  quarto.doc.include_text("in-header", table.concat({
    "\\newcommand{\\SourceVersion}{" .. version .. "}",
    "\\newcommand{\\SourceDate}{" .. date .. "}",
    "\\newcommand{\\SourceChangesURL}{\\mbox{\\href{https://" .. compare .. "}{\\nolinkurl{" .. compare .. "}}}}",
  }, "\n"))
  return nil
end
