-- Validation and completion from the schemas in SchemaStore's catalog (GitHub
-- Actions, docker-compose, dbt_project.yml and the YAML files under models/
-- of a dbt project, ...), chosen by file name. SchemaStore.nvim brings the
-- catalog, the server's own download of it is turned off.
return {
  settings = {
    yaml = {
      schemaStore = { enable = false, url = "" },
      schemas = require("schemastore").yaml.schemas(),
    },
  },
}
