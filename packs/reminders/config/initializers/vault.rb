# The synced copy of the Obsidian vault that reminders are read from.
Rails.application.config.x.vault_path = ENV.fetch("VAULT_PATH", Rails.root.join("tmp/vault").to_s)
# The vault's name in Obsidian, for links that open a reminder's note.
Rails.application.config.x.vault_name = ENV.fetch("VAULT_NAME", "Vault")
