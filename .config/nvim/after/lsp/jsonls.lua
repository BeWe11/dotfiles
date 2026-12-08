-- Validation and completion from the schemas in SchemaStore's catalog
-- (package.json, tsconfig.json, ...), chosen by file name
return {
  settings = {
    json = {
      schemas = require("schemastore").json.schemas(),
      validate = { enable = true },
    },
  },
}
