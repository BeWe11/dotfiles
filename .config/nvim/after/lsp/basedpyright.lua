-- Type checking at pyright's "standard" level, basedpyright's own default
-- ("recommended") reports a lot more. A [tool.basedpyright] or [tool.pyright]
-- section in the project's pyproject.toml takes precedence.
return {
  settings = {
    basedpyright = {
      analysis = {
        autoSearchPaths = false,
        autoImportCompletions = false,
        typeCheckingMode = "standard",
      },
      -- ruff organizes the imports (conform's ruff_organize_imports)
      disableOrganizeImports = true,
    },
  },
}
