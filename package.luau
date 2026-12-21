local pkg = require("@zune/package")

return {
    name = "compli-tools",
    version = "0.1.0",
    build = function(b: pkg.Build)
        b.bind({
            luau = {
                aliases = {
                    zune = b.std(),
                },
            },
        })

        local app = b.bundle({
            name = "cmpt",
            exe = b.runtime(),
            entry = b.self():path("src/main.luau"),
        })
        app.addScript(b.self():glob("src/**/*.luau"))
        app.addScript(b.std():glob("**/*.luau"))
        app.addScript(b.self():path(".config.luau"))
    end,
}
