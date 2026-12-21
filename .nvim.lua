require("luau-lsp").config {
  platform = {
    type = "standard",
  },
  fflags = {
    enable_new_solver = true,
  },
  types = {
    definition_files = {
      zune = "/nix/store/c93qi597rjjm40f8fmspdxp3p5lxgd80-zune-0.6.2/bin/types/zune.d.luau",
    },
    documentation_files = {
      "/nix/store/c93qi597rjjm40f8fmspdxp3p5lxgd80-zune-0.6.2/bin/types/zune.d.json",
    },
  },
}
