return {
  cmd = { 'pyright-langserver', '--stdio' },
  filetypes = { 'python' },
  root_markers = { 'pyproject.toml', 'setup.py', 'setup.cfg', 'requirements.txt', '.git' },
  settings = {
    pyright = {
      disableOrganizeImports = true,
    },
    python = {
      analysis = {
        diagnosticSeverityOverrides = {
          reportTypedDictNotRequiredAccess = "none",
          reportPossiblyUnboundVariable = "warning"
        },
        exclude = {
          "**/bazel-*/**",
          "**/.bazel/**",
          "**/bazel-bin/**",
          "**/bazel-out/**",
          "**/bazel-testlogs/**",
          "**/node_modules/**",
          "**/.venv/**",
          "**/__pycache__/**",
        },
        autoSearchPaths = true,
        useLibraryCodeForTypes = false,
        stubPath = "",
      },
    },
  },
  on_attach = function(client, bufnr)
    local ok_navbuddy, navbuddy = pcall(require, "nvim-navbuddy")

    if ok_navbuddy then
      navbuddy.attach(client, bufnr)
    end

  end,
}
